"""Blender 4.1+: --background --disable-autoexec --python tools/export_retro_weapons.py

Bake the authored hand IK, finger poses, weapon bones AND armature-object motion.
Reset to the authored base pose before each sample: sparse actions must not inherit
unkeyed transforms or constraint influence from the previously sampled action.
"""
import argparse
import json
import math
import re
import struct
import sys
from pathlib import Path

import bpy
from mathutils import Matrix


def key(name):
    name = name.split('_', 1)[-1] if name.lower().startswith(('arms_', 'rifle_', 'pistol_', 'smg_', 'movement_', 'shotgun01_')) else name
    value = re.sub('[^a-z0-9]', '', name.lower())
    return {'basepose': 'idle', 'idlepose': 'idle', 'drawweapon': 'draw',
            'hideweapon': 'hide', 'walking': 'walk', 'running': 'run',
            'walkingaiming': 'walkaiming', 'aimfire': 'fireaiming',
            'aimfireaiming': 'fireaiming', 'interact': 'interaction'}.get(value, value)


def apply_action(obj, action, frame):
    # Apply channels directly so separate movement and mechanism actions can be
    # layered on the shotgun rig, as in the supplied animation files.
    for fc in action.fcurves:
        path = fc.data_path
        if '.' in path:
            owner, attr = path.rsplit('.', 1)
            owner = obj.path_resolve(owner)
        else:
            owner, attr = obj, path
        value = getattr(owner, attr)
        if hasattr(value, '__len__'):
            value[fc.array_index] = fc.evaluate(frame)
        else:
            setattr(owner, attr, fc.evaluate(frame))


def curves(action, path, values):
    for index in range(len(values[0])):
        fc = action.fcurves.new(path, index=index)
        fc.keyframe_points.add(len(values))
        fc.keyframe_points.foreach_set('co', [v for i, value in enumerate(values) for v in (i + 1, value[index])])
        for point in fc.keyframe_points:
            point.interpolation = 'LINEAR'
        fc.update()


def add_transforms(action, prefix, transforms):
    decomposed = [m.decompose() for m in transforms]
    quaternions = [d[1] for d in decomposed]
    for i in range(1, len(quaternions)):
        if quaternions[i - 1].dot(quaternions[i]) < 0:
            quaternions[i].negate()
    curves(action, prefix + 'location', [d[0] for d in decomposed])
    curves(action, prefix + 'rotation_quaternion', quaternions)
    curves(action, prefix + 'scale', [d[2] for d in decomposed])


def export(kind, out):
    bpy.ops.wm.open_mainfile(filepath=str(out / f'assets/source/retro/{kind.lower()}_viewmodel.blend'))
    scene = bpy.context.scene
    arms = bpy.data.objects['Arms_Armature']
    gun = bpy.data.objects[f'{kind}_01_Armature']
    rigs = [arms, gun]
    meshes = [o for o in scene.objects if o.type == 'MESH' and o.visible_get() and not o.hide_render and any(m.type == 'ARMATURE' and m.object in rigs for m in o.modifiers)]
    for obj in rigs:
        obj.animation_data_clear()
    arm_actions = {key(a.name): a for a in bpy.data.actions if a.name.lower().startswith('arms_')}
    gun_actions = {}
    for action in bpy.data.actions:
        name = action.name.lower()
        if name.startswith((kind.lower() + '_', 'shotgun01_', 'movement_')) or (kind == 'SMG' and name in ['aimstart', 'aimend', 'aimpose']):
            gun_actions.setdefault(key(action.name), []).append(action)
    base_arm = arm_actions['idle']
    base_gun = gun_actions['idle']
    original_objects = [o.matrix_basis.copy() for o in rigs]
    original_bones = [[p.matrix_basis.copy() for p in o.pose.bones] for o in rigs]
    constraints = [(c, c.influence) for o in rigs for p in o.pose.bones for c in p.constraints]

    def evaluate(clip, frame):
        scene.frame_set(frame)
        for obj, basis, poses in zip(rigs, original_objects, original_bones):
            obj.matrix_basis = basis
            for bone, matrix in zip(obj.pose.bones, poses):
                bone.matrix_basis = matrix
        for constraint, influence in constraints:
            constraint.influence = influence
        apply_action(arms, base_arm, 1)
        for action in base_gun:
            apply_action(gun, action, 1)
        # Exact authored arm actions take precedence; aiming cycles use aim pose.
        arm_action = arm_actions.get(clip, arm_actions.get('aimpose', base_arm) if 'aim' in clip else base_arm)
        apply_action(arms, arm_action, frame)
        for action in gun_actions[clip]:
            apply_action(gun, action, frame)
        bpy.context.view_layer.update()

    evaluate('idle', 1)
    rig_rest_world = [o.matrix_world.copy() for o in rigs]
    root_matrix = Matrix.Rotation(math.pi / 2, 4, 'X') @ Matrix.Scale(.01, 4) @ bpy.data.objects['Camera'].matrix_world.inverted()
    samples, references, manifest = {}, {}, {}
    for clip, actions in gun_actions.items():
        arm_action = arm_actions.get(clip, base_arm)
        end = max(2, int(max([a.frame_range[1] for a in actions] + [arm_action.frame_range[1]])))
        frames = []
        for frame in range(1, end + 1):
            evaluate(clip, frame)
            frames.append([(o.matrix_world.copy(), [p.matrix.copy() for p in o.pose.bones]) for o in rigs])
        samples[clip] = frames
        # Numerical source/export comparison at start, middle and end of every clip.
        references[clip] = {str(f): {o.name: {p.name: [list(row) for row in root_matrix @ frames[f - 1][ri][0] @ frames[f - 1][ri][1][bi]] for bi, p in enumerate(o.pose.bones)} for ri, o in enumerate(rigs)} for f in sorted({1, (end + 1) // 2, end})}
        manifest[clip] = {'frames': end, 'fps': scene.render.fps, 'weapon_actions': [a.name for a in actions], 'arms_action': arm_actions.get(clip, arm_actions.get('aimpose', base_arm) if 'aim' in clip else base_arm).name}
    for obj in rigs:
        obj.rotation_mode = 'QUATERNION'
        for bone in obj.pose.bones:
            bone.rotation_mode = 'QUATERNION'
            for constraint in list(bone.constraints):
                bone.constraints.remove(constraint)
    for clip, frames in samples.items():
        for ri, obj in enumerate(rigs):
            action = bpy.data.actions.new(f'Baked_{clip}_{ri}')
            # glTF's NLA armature export omits armature-object channels. Fold
            # that world motion into every sampled pose, keeping rig objects static.
            poses = [[rig_rest_world[ri].inverted() @ pair[ri][0] @ pose for pose in pair[ri][1]] for pair in frames]
            bones = list(obj.pose.bones)
            for bi, bone in enumerate(bones):
                local = []
                for pose in poses:
                    kwargs = {} if not bone.parent else {'parent_matrix': pose[bones.index(bone.parent)], 'parent_matrix_local': bone.parent.bone.matrix_local}
                    local.append(bone.bone.convert_local_to_pose(pose[bi], bone.bone.matrix_local, invert=True, **kwargs))
                add_transforms(action, bone.path_from_id() + '.', local)
            obj.animation_data_create()
            track = obj.animation_data.nla_tracks.new()
            track.name = clip
            track.strips.new(clip, 1, action)
    root = bpy.data.objects.new('Viewmodel', None)
    scene.collection.objects.link(root)
    root.matrix_world = root_matrix
    for ri, obj in enumerate(rigs):
        obj.parent = root
        obj.matrix_parent_inverse = Matrix.Identity(4)
        obj.matrix_basis = rig_rest_world[ri]
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [root] + rigs + meshes:
        obj.hide_select = False
        obj.hide_set(False)
        obj.hide_viewport = obj.hide_render = False
        obj.select_set(True)
    scene.frame_start, scene.frame_end = 1, max(len(frames) for frames in samples.values())
    scene.frame_set(1)
    dest = out / 'assets/game/retro'
    dest.mkdir(parents=True, exist_ok=True)
    path = dest / f'{kind.lower()}.glb'
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True, export_animations=True,
        export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_optimize_animation_size=True,
        export_all_influences=True, export_yup=True, export_cameras=False, export_lights=False)
    data = path.read_bytes()
    gltf = json.loads(data[20:20 + struct.unpack_from('<I', data, 12)[0]])
    assert len(gltf.get('meshes', [])) >= 2 and gltf.get('images'), 'Missing geometry or textures'
    (dest / f'{kind.lower()}_clips.json').write_text(json.dumps(manifest, indent=2) + '\n')
    # Validation data is reproducible and temporary, not a shipped runtime asset.
    (out / f'{kind.lower()}_reference.json').write_text(json.dumps(references))
    print('EXPORTED', kind, len(samples), 'clips', path.stat().st_size, flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--project', type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument('--weapons', nargs='+', default=['Rifle', 'Pistol', 'SMG', 'Shotgun'])
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [])
    for kind in args.weapons:
        export(kind, args.project.resolve())
