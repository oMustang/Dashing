"""Run with Blender after export_retro_weapons.py; compares baked bones with source.
The exporter writes temporary *_reference.json files at the project root.
"""
import argparse
import json
import sys
from pathlib import Path
import bpy
from mathutils import Matrix

parser = argparse.ArgumentParser()
parser.add_argument('--project', type=Path, default=Path(__file__).resolve().parents[1])
parser.add_argument('--weapons', nargs='+', default=['Rifle', 'Pistol', 'SMG', 'Shotgun'])
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [])
for kind in args.weapons:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(args.project / f'assets/game/retro/{kind.lower()}.glb'))
    references = json.loads((args.project / f'{kind.lower()}_reference.json').read_text())
    rigs = [bpy.data.objects['Arms_Armature'], bpy.data.objects[f'{kind}_01_Armature']]
    for obj in rigs:
        for track in obj.animation_data.nla_tracks:
            track.mute = True
    worst, count = 0.0, 0
    for clip, frames in references.items():
        for obj in rigs:
            obj.animation_data.action = bpy.data.actions[clip + '_' + obj.name]
        for frame, objects in frames.items():
            bpy.context.scene.frame_set(int(frame))
            bpy.context.view_layer.update()
            for obj in rigs:
                for bone in obj.pose.bones:
                    if bone.name not in objects[obj.name]:
                        continue
                    expected = Matrix(objects[obj.name][bone.name])
                    actual = obj.matrix_world @ bone.matrix
                    distance = (actual.translation - expected.translation).length
                    worst = max(worst, distance)
                    count += 1
                    assert distance < .0005, (kind, clip, frame, bone.name, distance)
    print('PASS', kind, count, 'source/export bone positions; max error', worst, 'meters', flush=True)
