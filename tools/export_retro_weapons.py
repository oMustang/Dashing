# Run: blender --background --disable-autoexec --python tools/export_retro_weapons.py
import bpy, math, os
from mathutils import Matrix
from pathlib import Path
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('--project',type=Path,default=Path(__file__).resolve().parents[1])
args=parser.parse_args(__import__('sys').argv[__import__('sys').argv.index('--')+1:] if '--' in __import__('sys').argv else [])
out=args.project.resolve()
for kind in ['Rifle','Pistol']:
 bpy.ops.wm.open_mainfile(filepath=str(out/f'assets/source/retro/{kind.lower()}_viewmodel.blend'))
 scene=bpy.context.scene
 arms=bpy.data.objects['Arms_Armature']; gun=bpy.data.objects[f'{kind}_01_Armature']
 rigs=[arms,gun]
 meshes=[o for o in scene.objects if o.type=='MESH' and any(m.type=='ARMATURE' and m.object in rigs for m in o.modifiers)]
 print('EXPORT_MESHES',kind,[(m.name,len(m.data.vertices)) for m in meshes],flush=True)
 for o in rigs:
  for t in o.animation_data.nla_tracks: t.mute=True
  o.animation_data.action=None
 clips={'idle':('Arms_BasePose',f'{kind}_BasePose' if kind=='Rifle' else 'Pistol_IdlePose',2), 'draw':('Arms_Draw',f'{kind}_Draw',20 if kind=='Rifle' else 12), 'fire':('Arms_Fire',f'{kind}_Fire',12 if kind=='Rifle' else 14), 'reload':('Arms_Reload',f'{kind}_Reload',83 if kind=='Rifle' else 37), 'walk':('Arms_BasePose',f'{kind}_Walk',30), 'run':('Arms_BasePose',f'{kind}_Run',20)}
 samples={}
 for name,(aa,ga,end) in clips.items():
  arms.animation_data.action=bpy.data.actions[aa];gun.animation_data.action=bpy.data.actions[ga]
  frames=[]
  for frame in range(1,end+1):
   scene.frame_set(frame); bpy.context.view_layer.update()
   frames.append([[p.matrix.copy() for p in o.pose.bones] for o in rigs])
  samples[name]=frames
  if name=='idle':
   scene.frame_set(1);bpy.context.view_layer.update(); eye=bpy.data.objects['Camera'].matrix_world.copy()
 for o in rigs:
  o.animation_data_clear()
  for p in o.pose.bones:
   for c in list(p.constraints): p.constraints.remove(c)
 for name,frames in samples.items():
  for ri,o in enumerate(rigs):
   act=bpy.data.actions.new(f'Baked_{name}_{ri}');o.animation_data_create();o.animation_data.action=act
   for fi,pair in enumerate(frames):
    for bi,p in enumerate(o.pose.bones):
     p.rotation_mode='QUATERNION'
     kwargs={}
     if p.parent:
      kwargs={'parent_matrix':pair[ri][list(o.pose.bones).index(p.parent)],'parent_matrix_local':p.parent.bone.matrix_local}
     p.matrix_basis=p.bone.convert_local_to_pose(pair[ri][bi],p.bone.matrix_local,invert=True,**kwargs)
     p.keyframe_insert('location',frame=fi+1);p.keyframe_insert('rotation_quaternion',frame=fi+1);p.keyframe_insert('scale',frame=fi+1)
   o.animation_data.action=None
   track=o.animation_data.nla_tracks.new();track.name=name;strip=track.strips.new(name,1,act)
 root=bpy.data.objects.new('Viewmodel',None);scene.collection.objects.link(root)
 root.matrix_world=Matrix.Rotation(math.pi/2,4,'X') @ Matrix.Scale(.01,4) @ eye.inverted()
 for o in rigs:
  world=o.matrix_world.copy();o.parent=root;o.matrix_parent_inverse=Matrix.Identity(4);o.matrix_basis=world
 bpy.ops.object.select_all(action='DESELECT')
 for o in [root]+rigs+meshes: o.hide_select=False;o.hide_set(False);o.hide_viewport=False;o.hide_render=False;o.select_set(True)
 print('SELECTED_EXPORT',[(o.name,o.type) for o in bpy.context.selected_objects],flush=True)
 scene.frame_start=1;scene.frame_end=83;scene.frame_set(1)
 dest=out/'assets/game/retro';dest.mkdir(parents=True,exist_ok=True)
 bpy.ops.export_scene.gltf(filepath=str(dest/f'{kind.lower()}.glb'),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_optimize_animation_size=True,export_yup=True,export_cameras=False,export_lights=False)
 import json, struct
 data=(dest/f'{kind.lower()}.glb').read_bytes()
 gltf=json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
 assert len(gltf.get('meshes',[])) >= 2, 'Export omitted arms or weapon geometry'
 assert gltf.get('images'), 'Export omitted the supplied textures'
 print('DONE',kind,flush=True)
