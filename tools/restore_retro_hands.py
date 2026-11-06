"""Restore exported arm geometry with the source Mirror modifier and original animation skins."""
import bpy, json, struct, tempfile
from mathutils import Matrix, Vector
from pathlib import Path
base=Path(__file__).resolve().parents[1]
def read(path):
 d=path.read_bytes(); n=struct.unpack_from('<I',d,12)[0]
 return json.loads(d[20:20+n]), bytearray(d[28+n:])
def write(path,g,b):
 g['buffers'][0]['byteLength']=len(b)
 j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*((-len(j))%4); b+=b'\0'*((-len(b))%4)
 path.write_bytes(struct.pack('<III',0x46546c67,2,28+len(j)+len(b))+struct.pack('<II',len(j),0x4e4f534a)+j+struct.pack('<II',len(b),0x004e4942)+b)
for kind in ['rifle','pistol','shotgun','smg']:
 bpy.ops.wm.open_mainfile(filepath=str(base/f'assets/source/retro/{kind}_viewmodel.blend'))
 arms=bpy.data.objects['FPS_Arms_Mesh']
 # Bake only the missing geometry operation, retaining skin weights and the rig.
 bpy.ops.object.select_all(action='DESELECT'); arms.hide_select=False; arms.hide_set(False); arms.hide_viewport=False; arms.hide_render=False; arms.select_set(True); bpy.context.view_layer.objects.active=arms
 for m in list(arms.modifiers):
  if m.type=='MIRROR': bpy.ops.object.modifier_apply(modifier=m.name)
 rig=next(m.object for m in arms.modifiers if m.type=='ARMATURE')
 rig.hide_set(False); rig.hide_viewport=False; rig.hide_render=False; rig.select_set(True)
 with tempfile.TemporaryDirectory() as tmp:
  p=Path(tmp)/'arms.glb'
  bpy.ops.export_scene.gltf(filepath=str(p),export_format='GLB',use_selection=True,export_animations=False,export_all_influences=True)
  new,nb=read(p)
 path=base/f'assets/game/retro/{kind}.glb'; old,ob=read(path)
 on=next(n for n in old['nodes'] if n.get('name')=='FPS_Arms_Mesh'); nn=next(n for n in new['nodes'] if n.get('name')=='FPS_Arms_Mesh')
 oldnames=[old['nodes'][i]['name'] for i in old['skins'][on['skin']]['joints']]
 newnames=[new['nodes'][i]['name'] for i in new['skins'][nn['skin']]['joints']]
 remap=[oldnames.index(n) for n in newnames]
 def matrix(g,b,skin,joint):
  a=g['accessors'][g['skins'][skin]['inverseBindMatrices']]; v=g['bufferViews'][a['bufferView']]
  values=struct.unpack_from('<16f',b,v.get('byteOffset',0)+a.get('byteOffset',0)+joint*64)
  return Matrix([values[i:i+4] for i in range(0,16,4)]).transposed()
 transform=matrix(old,ob,on['skin'],remap[0]).inverted() @ matrix(new,nb,nn['skin'],0)
 mesh=new['meshes'][nn['mesh']]
 for prim in mesh['primitives']:
  for attr in ['POSITION','NORMAL','TANGENT']:
   if attr not in prim['attributes']: continue
   a=new['accessors'][prim['attributes'][attr]]; v=new['bufferViews'][a['bufferView']]; width=4 if attr=='TANGENT' else 3
   coords=[]
   for i in range(a['count']):
    off=v.get('byteOffset',0)+a.get('byteOffset',0)+i*v.get('byteStride',width*4)
    value=Vector(struct.unpack_from('<3f',nb,off))
    value=transform @ value if attr=='POSITION' else (transform.to_3x3().inverted().transposed() @ value).normalized()
    struct.pack_into('<3f',nb,off,*value); coords.append(value)
   if attr=='POSITION':
    a['min']=[min(v[i] for v in coords) for i in range(3)]; a['max']=[max(v[i] for v in coords) for i in range(3)]
 for prim in mesh['primitives']:
  for attr,ai in prim['attributes'].items():
   if not attr.startswith('JOINTS_'): continue
   a=new['accessors'][ai]; v=new['bufferViews'][a['bufferView']]; fmt={5121:'B',5123:'H'}[a['componentType']]; size=struct.calcsize(fmt)
   for i in range(a['count']):
    for c in range(4):
     off=v.get('byteOffset',0)+a.get('byteOffset',0)+i*v.get('byteStride',size*4)+c*size
     val=struct.unpack_from('<'+fmt,nb,off)[0]; struct.pack_into('<'+fmt,nb,off,remap[val])
 ob+=b'\0'*((-len(ob))%4); offset=len(ob); bv=len(old['bufferViews']); ac=len(old['accessors'])
 for v in new['bufferViews']: v['byteOffset']=v.get('byteOffset',0)+offset
 for a in new['accessors']:
  if 'bufferView' in a: a['bufferView']+=bv
 for i,prim in enumerate(mesh['primitives']):
  prim['attributes']={k:v+ac for k,v in prim['attributes'].items()}; prim['indices']+=ac
  prim['material']=old['meshes'][on['mesh']]['primitives'][min(i,len(old['meshes'][on['mesh']]['primitives'])-1)]['material']
 old['bufferViews']+=new['bufferViews']; old['accessors']+=new['accessors']; old['meshes'][on['mesh']]=mesh
 write(path,old,ob+nb)
 print('RESTORED BOTH HANDS',kind,len(arms.data.vertices),flush=True)
