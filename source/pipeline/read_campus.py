"""Run in Blender 4.5.18 on v1.0. No external modules required."""
import bpy,numpy as np,os,sys,json,math,pathlib,collections
from mathutils import Vector
out=pathlib.Path(sys.argv[sys.argv.index('--')+1])
out.mkdir(exist_ok=True,parents=True)
def fetch(collection,field,size,dtype):
 v=np.empty(len(collection)*size,dtype)
 collection.foreach_get(field,v)
 return v.reshape((-1,size))
records=[]; meshes={}
aerial="--overview" in sys.argv
ox,oy,oz=(0,0,0) if aerial else (262,-320,3.756)
for o in bpy.context.scene.objects:
 if o.type!='MESH' or o.hide_render: continue
 corners=[o.matrix_world@Vector(c) for c in o.bound_box]
 (x,y,z),(X,Y,Z)=[[op(sub) for sub in zip(*corners)] for op in [min,max]]
 x-=ox;X-=ox;y-=oy;Y-=oy
 distance=math.hypot(max(x,-X,0),max(y,-Y,0))
 if not aerial and (distance>196 or Z<-1):continue
 if aerial and (distance>1620 or Z<-17):continue
 mesh=o.data
 name=o.name
 if any(t in name for t in ('书架','阅览桌','双列阅览','天花细木','书脊','书刊','阅览席','阅览椅','开架阅览','书库 · ','书桌','阅读桌')):continue
 ident=mesh.name
 if ident not in meshes:
  mid=len(meshes)
  if len(mesh.polygons)==0:continue
  meshes[ident]=mid
  positions=fetch(mesh.vertices,'co',3,'f')
  triangles=fetch(mesh.loop_triangles,'vertices',3,'i')
  mats=fetch(mesh.loop_triangles,'material_index',1,'i').ravel()
  np.savez(out/(str(mid)+'.npz'),pos=positions,tri=triangles,mat=mats)
 m=np.array(o.matrix_world)
 m[0,3]-=ox;m[1,3]-=oy;m[2,3]-=oz
 m=m[[0,2,1,3],:];m[2]*=-1
 records.append([meshes[ident],name,o.users_collection[0].name,m.tolist(),[mm.name for mm in o.material_slots],round(distance,2),[x,z-oz,-Y,X,Z-oz,-y]])
json.dump(records,open(out/'index.json','w'),ensure_ascii=False)
mats={}
for m in bpy.data.materials:
 c=list(m.diffuse_color[:3]);extra={}
 if m.use_nodes:
  for n in m.node_tree.nodes:
   if n.type=='BSDF_PRINCIPLED':
    for k in ('Roughness','Metallic','Emission Strength','Emission Color','Base Color'):
     inp=n.inputs.get(k)
     if inp is not None:
      v=inp.default_value;extra[k]=list(v) if hasattr(v,'__len__') else v
 mats[m.name]=[c,extra]
json.dump(mats,open(out/'mat.json','w'),ensure_ascii=False)
print('EXTRACTED',len(records),len(meshes))
