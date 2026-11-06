import bpy, shutil
from pathlib import Path
import argparse, sys
parser=argparse.ArgumentParser()
parser.add_argument('--source',type=Path,required=True,help='Extracted Assets/RetroWeaponsPack directory')
parser.add_argument('--project',type=Path,default=Path(__file__).resolve().parents[1])
args=parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
src=args.source.resolve();out=args.project.resolve()
# Keep every supplied texture accessible, including silhouettes and FX textures.
for p in src.rglob('*.png'):
 target=out/'assets/game/retro/pack'/p.relative_to(src);target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,target)
for p in src.rglob('*.fbx'):
 target=out/'assets/source/retro/pack'/p.relative_to(src);target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,target)
for p in src.rglob('*.blend'):
 bpy.ops.wm.open_mainfile(filepath=str(p))
 kind=next((k for k in ['Rifle','Pistol','SMG','Shotgun']if k.lower() in p.name.lower()),None)
 for o in bpy.context.scene.objects:
  if o.type!='MESH':continue
  for mat in o.data.materials:
   if not mat or not mat.use_nodes:continue
   if 'Arms' in o.name:tex=src/'FP_Arms/Texture/FPS_Arms_Albedo.png'
   elif 'Projectiles' in mat.name or p.stem=='Projectiles':tex=src/'Guns/AdditionalMeshes/Projectiles/Texture/Projectiles_Albedo.png'
   elif kind:tex=src/f'Guns/{kind}_01/Textures/{kind}_01_Albedo.png'
   else:continue
   bs=next((n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
   if bs:
    bs.inputs['Roughness'].default_value=1;bs.inputs['Specular IOR Level'].default_value=0
    node=mat.node_tree.nodes.new('ShaderNodeTexImage');node.image=bpy.data.images.load(str(tex),check_existing=True);node.interpolation='Closest';mat.node_tree.links.new(node.outputs['Color'],bs.inputs['Base Color'])
 for im in list(bpy.data.images):
  if im.source=='FILE' and im.has_data:im.pack()
 for a in bpy.data.actions:a.use_fake_user=True
 if '_Anims' in p.stem:
  target=out/f'assets/source/retro/{kind.lower()}_viewmodel.blend'
 else:target=out/'assets/source/retro/pack'/p.relative_to(src)
 target.parent.mkdir(parents=True,exist_ok=True);bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
 print('PREPARED',target,flush=True)
