extends Node3D
# Winter room kit. Distances in metres. X east, -Z forward. Batch static objects by region.
const SURF=["matte","wood","metal","gloss","glass","paper","snow","glow","tile","wall","asphalt","cloth","brick"]
const BOLD=preload("res://art/type/bold.otf")
const NOISE=preload("res://art/cloud.png")
const SHADER=preload("res://winter/scene.gdshader")
var night=false
var site=7
var day=false
var is_bridge=false
var flash=0.
var winter=true
var is_stadium=false
var effects=false
var spawn=Vector2.ZERO
var env:Environment
var buckets={}
var marks={}
var angles={}
var indoor_rects=[]
var solids=[]
var cells={}
var astar
var sector=0
var surface_set={}
var focus=Vector3.ZERO
var sign_font:Font=BOLD
var touch=0.278
var use_cull=false
var lights=[]
var primary:ShaderMaterial
var footprinted={}
func mark(key:String,at:Vector3,yaw=0.):
 marks[key]=at
 angles[key]=yaw
func indoor(x,z,w,d):
 indoor_rects.append(Rect2(x-w*.5,z-d*.5,w,d))
func inside(pt:Vector3)->bool:
 var p=Vector2(pt.x,pt.z)
 for rect in indoor_rects:
  if rect.has_point(p):return true
 return false
func _register(x,z,w,d,yaw,lo,hi):
 var u=Vector2(cos(yaw),-sin(yaw))
 var v=Vector2(-u.y,u.x)
 var halfsize=Vector2(absf(w)*.5,absf(d)*.5)
 var record=[Vector2(x,z),halfsize,u,v,lo,hi]
 var spread=halfsize.x*u.abs()+halfsize.y*v.abs()+Vector2.ONE*.5
 var r0=Vector2i(((record[0]-spread)/3.).floor())
 var r1=Vector2i(((record[0]+spread)/3.).floor())
 for i in range(r0.x,r1.x+1):
  for j in range(r0.y,r1.y+1):
   var key=Vector2i(i,j)
   if not cells.has(key):cells[key]=[]
   cells[key].append(record)
 solids.append(record)
func block(x,z,w,d,yaw=0.):
 _register(x,z,w,d,yaw,-.1,4.8)
func _stamp(k:int,tr:Transform3D,hex:String,surface:String):
 var c=Color.from_string(hex,Color.WHITE)
 var s=SURF.find(surface)
 var p=tr.origin
 var trans=c.a<.985
 var bucket=Vector4i(k,1 if trans else 0,floori((p.x+15.)/30.) if use_cull else 0,floori((p.z+15.)/30.) if use_cull else 0)
 if not buckets.has(bucket):buckets[bucket]=[]
 buckets[bucket].append([tr,c.srgb_to_linear(),Color(maxi(0,s)/16.,0.,0.,1.)])
func box(pos:Vector3,size:Vector3,color:String,solid=false,yaw=0.,surface="matte"):
 var b=Basis(Vector3.UP,yaw)*Basis.from_scale(size.abs().max(Vector3.ONE*.0001))
 _stamp(0,Transform3D(b,pos),color,surface)
 if solid:_register(pos.x,pos.z,size.x,size.z,yaw,pos.y-size.y*.5,pos.y+size.y*.5)
func ball(pos:Vector3,size:Vector3,color:String,surface="matte"):
 _stamp(1,Transform3D(Basis.from_scale(size.abs().max(Vector3.ONE*.0001)),pos),color,surface)
func cyl(pos:Vector3,r:float,h:float,color:String,solid=false,surface="matte",sides=16):
 _stamp(maxi(3,sides),Transform3D(Basis.from_scale(Vector3(2*r,h,2*r)),pos),color,surface)
 if solid:_register(pos.x,pos.z,2*r,2*r,0.,pos.y-h*.5,pos.y+h*.5)
func rod(a:Vector3,z:Vector3,r:float,color:String,surface="matte",sides=8):
 var dir=z-a
 if dir.length()<.00005:return
 var b=Basis(Quaternion(Vector3.UP,dir.normalized()))*Basis.from_scale(Vector3(2*r,dir.length(),2*r))
 _stamp(maxi(3,sides),Transform3D(b,(a+z)*.5),color,surface)
func text(pos:Vector3,words:String,height_m:float,color:String,yaw=0.):
 var n=Label3D.new()
 n.font=sign_font;n.font_size=56 if height_m>.11 else 42
 n.text=words;n.position=pos;n.rotation.y=yaw
 n.pixel_size=height_m/n.font_size
 n.modulate=Color.from_string(color,Color.WHITE)
 n.double_sided=false;n.outline_size=0;n.shaded=false
 n.render_priority=2
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.visibility_range_end=clampf(height_m*210.,9.,115.)
 n.visibility_range_end_margin=1.
 add_child(n)
 return n
func light(pos:Vector3,color:String,energy:float,radius:float):
 var lamp=OmniLight3D.new()
 lamp.position=pos;lamp.omni_range=radius
 lamp.light_color=Color.from_string(color,Color.WHITE)
 lamp.light_energy=energy;lamp.omni_attenuation=1.22
 lamp.shadow_enabled=false
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=maxf(15.,radius*3.)
 lamp.distance_fade_length=6.
 add_child(lamp);lights.append(lamp)
 return lamp
func _material(transparent:bool):
 var mat=ShaderMaterial.new()
 if transparent:
  mat.shader=preload("res://winter/clear.gdshader")
 else:
  mat.shader=SHADER;mat.set_shader_parameter("grain",NOISE)
 mat.set_shader_parameter("night",night)
 return mat
func finish():
 var shaders=[_material(false),_material(true)]
 primary=shaders[0]
 var forms={}
 for k in buckets:
  if not forms.has(k.x):
   var geom
   if k.x==0:geom=BoxMesh.new()
   elif k.x==1:
    geom=SphereMesh.new();geom.radial_segments=12;geom.rings=7
   else:
    geom=CylinderMesh.new();geom.height=1.;geom.radial_segments=k.x;geom.rings=0
   forms[k.x]=geom
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.use_colors=true;m.use_custom_data=true
  m.mesh=forms[k.x]
  var entries=buckets[k]
  m.instance_count=entries.size()
  for i in entries.size():
   var row=entries[i]
   m.set_instance_transform(i,row[0])
   m.set_instance_color(i,row[1])
   m.set_instance_custom_data(i,row[2])
  var inst=MultiMeshInstance3D.new()
  inst.multimesh=m
  inst.material_override=shaders[k.y]
  if use_cull:inst.visibility_range_end=175.
  if k.y==1:inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(inst)
 buckets.clear()
 if marks.has("start"):spawn=xz(marks.start)
func xz(p:Vector3)->Vector2:return Vector2(p.x,p.z)
func height(_p,_z=0.):return 0.
func lightning(_x,_dt):pass
func world_point(p:Vector2,extra=0.)->Vector3:return Vector3(p.x,extra,p.y)
func can(p:Vector2,r:float)->bool:
 for b in cells.get(Vector2i((p/3.).floor()),[]):
  var off=p-b[0]
  var x=absf(off.dot(b[2]))-b[1].x
  if x>=r:continue
  var z=absf(off.dot(b[3]))-b[1].y
  if z>=r:continue
  if x<=0. or z<=0. or x*x+z*z<r*r:return false
 return true
func available(q:Vector2)->bool:return can(q,touch)
func safe_pos(q:Vector2,radius:int=24)->Vector2:
 if available(q):return q
 for ring in range(1,radius+1):
  for k in 20:
   var p=q+Vector2.from_angle(k*TAU/20.)*(.115*ring)
   if available(p):return p
 return q
func slide(p:Vector3,d:Vector3)->Vector3:
 var at=xz(p)
 var delta=xz(d)
 var count=maxi(1,ceili(delta.length()/.145))
 delta/=count
 for j in count:
  var test=at+delta
  if available(test):at=test;continue
  var projected=false
  for b in cells.get(Vector2i((test/3.).floor()),[]):
   var off=test-b[0]
   var u=off.dot(b[2]);var v=off.dot(b[3])
   var dx=absf(u)-b[1].x;var dz=absf(v)-b[1].y
   if dx>=touch or dz>=touch:continue
   var normal=b[2]*signf(u) if dx>dz else b[3]*signf(v)
   if dx>0. and dz>0.:normal=(b[2]*signf(u)*dx+b[3]*signf(v)*dz).normalized()
   var alt=at+delta.slide(normal)
   if available(alt):
    at=alt;projected=true;break
  if projected:continue
  if available(at+Vector2(delta.x,0)):at.x+=delta.x
  if available(at+Vector2(0,delta.y)):at.y+=delta.y
 return world_point(at)
func traversable(a:Vector2,b:Vector2)->bool:
 var n=maxi(1,ceili(a.distance_to(b)/.17))
 for k in range(1,n+1):
  if not available(a.lerp(b,float(k)/n)):return false
 return true
func ray_depth(p:Vector3,dir:Vector3,limit:float,_spacing=.11)->float:
 var result=limit
 if dir.y<-.002:result=minf(result,-p.y/dir.y)
 var src=xz(p);var vel=xz(dir)
 for b in solids:
  var diff=src-b[0]
  var dx=diff.dot(b[2]);var dz=diff.dot(b[3])
  var vx=vel.dot(b[2]);var vz=vel.dot(b[3])
  if absf(dx)>b[1].x+absf(vx)*result or absf(dz)>b[1].y+absf(vz)*result:continue
  var local=Vector3(dx,p.y,dz)
  var bb=AABB(Vector3(-b[1].x,b[4],-b[1].y),Vector3(b[1].x*2,b[5]-b[4],b[1].y*2))
  var q=bb.intersects_ray(local,Vector3(vx,dir.y,vz))
  if q!=null:result=minf(result,local.distance_to(q))
 return result
func clear_view(a:Vector3,b:Vector3)->bool:
 var l=a.distance_to(b)
 return l<.04 or ray_depth(a,a.direction_to(b),l)>=l-.035
const CELL=.25
func build_nav():
 astar=AStarGrid2D.new()
 var bounds=Rect2(spawn,Vector2.ZERO)
 for p in marks.values():bounds=bounds.expand(xz(p))
 bounds=bounds.grow(4.)
 astar.region=Rect2i(Vector2i((bounds.position/CELL).floor()),Vector2i((bounds.size/CELL).ceil())+Vector2i.ONE)
 astar.cell_size=Vector2.ONE*CELL
 astar.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 astar.update()
 for x in range(astar.region.position.x,astar.region.end.x):
  for z in range(astar.region.position.y,astar.region.end.y):
   var v=Vector2i(x,z)
   if not available(Vector2(v)*CELL):astar.set_point_solid(v)
func cell(p:Vector2):
 var idx=Vector2i((p/CELL).round())
 for k in range(0,12):
  for x in range(-k,k+1):
   for z in range(-k,k+1):
    if maxi(absi(x),absi(z))<k:continue
    var v=idx+Vector2i(x,z)
    if astar.is_in_boundsv(v) and not astar.is_point_solid(v):return v
 return null
func route(a:Vector2,b:Vector2)->PackedVector2Array:
 if use_cull:return PackedVector2Array([b])
 if not astar:build_nav()
 var x=cell(a);var y=cell(b)
 if x==null or y==null:return PackedVector2Array()
 return astar.get_point_path(x,y)
