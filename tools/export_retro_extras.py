import bpy
from pathlib import Path
from mathutils import Matrix
import argparse, sys
parser=argparse.ArgumentParser()
parser.add_argument('--project',type=Path,default=Path(__file__).resolve().parents[1])
args=parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
base=args.project.resolve();src=base/'assets/source/retro/pack';dest=base/'assets/game/retro/extras';dest.mkdir(parents=True,exist_ok=True)
files=list(src.rglob('*.fbx'))+[src/'Guns/AdditionalMeshes/Projectiles/BlendFile/Projectiles.blend']
for path in files:
 if path.suffix=='.fbx':
  bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.fbx(filepath=str(path))
 else:bpy.ops.wm.open_mainfile(filepath=str(path))
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and len(o.data.vertices)>0 and not o.name.lower().startswith(('ctrl','cube.'))]
 if not meshes:continue
 # FBX importer already converts authored centimeters to meters. .blend uses cm.
 if path.suffix=='.blend':
  root=bpy.data.objects.new('CentimetersToMeters',None);bpy.context.scene.collection.objects.link(root);root.scale=(.01,)*3
  for o in list(bpy.context.scene.objects):
   if o!=root and not o.parent:o.parent=root
 # Assign original albedos where FBX references obsolete filenames.
 kind=next((k for k in ['Rifle','Pistol','SMG','Shotgun'] if k.lower() in str(path).lower()),None)
 for o in meshes:
  for mat in o.data.materials:
   if not mat or not mat.use_nodes:continue
   tex=base/'assets/game/retro/pack/Guns/AdditionalMeshes/Projectiles/Texture/Projectiles_Albedo.png'
   if kind and 'projectile' not in mat.name.lower():tex=base/f'assets/game/retro/pack/Guns/{kind}_01/Textures/{kind}_01_Albedo.png'
   if path.stem in ['ParticleBasePlane','Smoke_Mesh']:
    tex=base/'assets/game/retro/pack/FX/Textures'/('MuzzleFlash.png' if path.stem=='ParticleBasePlane' else 'LowRes_Noise.png')
   if 'Wallhit' in path.stem:continue
   bs=next((n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
   if not bs:continue
   node=mat.node_tree.nodes.new('ShaderNodeTexImage');node.image=bpy.data.images.load(str(tex),check_existing=True);node.interpolation='Closest'
   mat.node_tree.links.new(node.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=1
   if path.stem in ['ParticleBasePlane','Smoke_Mesh']:
    mat.blend_method='BLEND';mat.node_tree.links.new(node.outputs['Alpha'],bs.inputs['Alpha'])
 bpy.ops.object.select_all(action='DESELECT')
 selected=set(meshes)
 for o in meshes:
  p=o.parent
  while p:selected.add(p);p=p.parent
 for o in selected:
  o.hide_select=False;o.hide_viewport=False;o.hide_render=False;o.hide_set(False);o.select_set(True)
 name=path.stem.lower()
 if name=='projectiles' and path.suffix=='.fbx':continue
 bpy.ops.export_scene.gltf(filepath=str(dest/f'{name}.glb'),export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False)
 print('EXTRA',name,[(o.name,len(o.data.vertices))for o in meshes],flush=True)
