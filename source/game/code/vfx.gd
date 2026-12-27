extends Node3D
# Short-lived visuals use a fixed pool. One multi-mesh draw covers all ember particles.
const CAP=560
var mm:MultiMesh
var count:=0
var order:=0
var nodes=[]
var shine=[]
var spark
var casing
var pool=[]
var radius:float=0.
var ground_marks:MultiMesh
var marks=[]
var cases=[]
var casing_mat
var sound
func setup(models,sfx):
 sound=sfx
 make_beacon()
 var box=BoxMesh.new()
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color=Color.WHITE
 box.material=m
 mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.use_colors=true
 mm.mesh=box
 mm.instance_count=CAP
 mm.visible_instance_count=0
 var ins=MultiMeshInstance3D.new()
 ins.multimesh=mm
 ins.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(ins)
 cases=[models.bank("case").shell,models.bank("hull").shell]
 casing_mat=models.base_mat.duplicate()
 casing_mat.set_shader_parameter("lamp",1.05)
 for i in 16:
  var h=MeshInstance3D.new()
  h.mesh=cases[0];h.visible=false
  h.material_override=casing_mat
  h.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(h)
  pool.append(h)
 ground_marks=MultiMesh.new()
 ground_marks.transform_format=MultiMesh.TRANSFORM_3D
 ground_marks.use_colors=true
 var qm=QuadMesh.new()
 qm.size=Vector2(.171,.171)
 qm.orientation=PlaneMesh.FACE_Y
 var gm=ShaderMaterial.new()
 gm.shader=preload("res://shaders/chip.gdshader")
 qm.material=gm
 ground_marks.mesh=qm
 ground_marks.instance_count=40;ground_marks.visible_instance_count=0
 var stamps=MultiMeshInstance3D.new()
 stamps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 stamps.multimesh=ground_marks
 add_child(stamps)
func chip(pt:Vector3,world):
 var y=world.height(pt.x,pt.z)
 if absf(y-pt.y)>.12:return
 if absf(y-world.height(pt.x-.09,pt.z+.09))>.044:return
 if marks.size()>=40:marks.remove_at(0)
 marks.append([Transform3D(Basis(Vector3.UP,fmod(pt.z+pt.x,TAU)),Vector3(pt.x,y+.013,pt.z)),18.])
func fleck(pt:Vector3,vel:Vector3,col:Color,width:float,ttl:float,fall=6.,stretch=1.):
 if nodes.size()>=CAP:return
 nodes.append([pt,vel,width,ttl,ttl,fall,col,stretch])
func burst(p:Vector3,enemy:bool,head:bool,dir:Vector3,kind=0):
 var tint=[Color("fd6432"),Color("deff69"),Color("f278ed")][kind]
 for j in (31 if head else 15) if enemy else 10:
  var n=Vector3(randf_range(-1.,1.),randf_range(-.63,1.25),randf_range(-1.,1.)).normalized()
  var v=n*randf_range(.29,4.33)+dir*(1.56 if enemy else -.86)
  var color=tint if enemy else Color("ffd795")
  if enemy and j%3!=0:color=Color("522334") if j%2 else Color("171925")
  fleck(p,v,color,randf_range(.012,.064) if enemy else randf_range(.006,.024),randf_range(.18,.48),7.,randf_range(.93,2.68))
func trail(a:Vector3,b:Vector3,thick=.004):
 var d=(b-a)
 if d.length()>.2:
  var k=minf(d.length(),8.)
  fleck(a+d.normalized()*(k*.5),d.normalized()*.076,Color("ffda9d"),thick,.055,0.,k/thick)
func eject(t:Transform3D,long:bool,ground:float,aim:float):
 var h=pool[order%pool.size()]
 order+=1
 h.visible=true
 h.mesh=cases[int(long)]
 h.transform=t
 h.position+=t.basis*Vector3(lerpf(.14,.031,aim),lerpf(-.111,-.044,aim),-.331)
 h.rotate_object_local(Vector3.RIGHT,-1.42)
 var vel=Vector3(1.73+sin(order*.61)*.47,.81+cos(order*.41)*.37,.16)
 shine.append([h,t.basis*vel,2.85,ground,0,long])
func tick(dt):
 var k=0
 for i in range(marks.size()-1,-1,-1):
  var mark=marks[i]
  mark[1]-=dt
  if mark[1]<=.0:marks.remove_at(i);continue
  ground_marks.set_instance_transform(k,mark[0])
  ground_marks.set_instance_color(k,Color(1.,1.,1.,minf(1.,mark[1]*.73)))
  k+=1
 ground_marks.visible_instance_count=k
 var j=0
 for i in range(nodes.size()-1,-1,-1):
  var a=nodes[i]
  a[3]-=dt
  if a[3]<=0.:
   nodes[i]=nodes.back()
   nodes.pop_back()
   continue
  var v:Vector3=a[1]
  v.y-=a[5]*dt
  a[1]=v;a[0]+=v*dt
  var size:float=a[2]*clampf(a[3]/a[4]*1.65,.05,1.)
  var basis=Basis.IDENTITY
  if v.length_squared()>.001 and absf(v.normalized().y)<.999:
   basis=Basis.looking_at(v.normalized(),Vector3.UP)
  basis=basis.scaled_local(Vector3(size,size,size*a[7]))
  mm.set_instance_transform(j,Transform3D(basis,a[0]))
  mm.set_instance_color(j,a[6])
  j+=1
 mm.visible_instance_count=j
 for i in range(shine.size()-1,-1,-1):
  var a=shine[i]
  a[2]-=dt
  var h=a[0]
  if a[2]<=0.:
   h.visible=false
   shine.remove_at(i)
   continue
  if a[4]>=3:continue
  a[1].y-=dt*9.8
  h.position+=a[1]*dt
  h.rotate_object_local(Vector3.RIGHT,dt*22.)
  var floor_y=a[3]+(.014 if a[5] else .007)
  if h.position.y<floor_y:
   h.position.y=floor_y
   if a[4]==0:
    sound.at("hulldrop" if a[5] else "shell"+str(order%3),h.position,-18. if a[5] else -21.,1.+sin(order*3.)*.09)
   a[4]+=1
   a[1]*=.37;a[1].y*=-1.
   if a[4]>=3:h.rotation=Vector3(PI*.5,h.rotation.y,0.)
func clear():
 beacon_mesh.visible=false
 for s in shine:s[0].visible=false
 nodes.clear();shine.clear();marks.clear()
 ground_marks.visible_instance_count=0
 mm.visible_instance_count=0
var beacon_mesh:Node3D
func make_beacon():
 beacon_mesh=Node3D.new()
 add_child(beacon_mesh)
 for i in 5:
  var n=MeshInstance3D.new()
  var geo=CylinderMesh.new()
  geo.height=.03
  geo.radial_segments=12;geo.rings=1
  geo.top_radius=.045 if i%2 else .049
  geo.bottom_radius=geo.top_radius
  var m=StandardMaterial3D.new()
  m.albedo_color=Color("193447") if i%2==0 else Color("92ffda")
  if i%2!=0:
   m.emission_enabled=true;m.emission=Color("75ffce");m.emission_energy_multiplier=2.15
  m.metallic=.55
  geo.material=m;n.mesh=geo
  n.position.y=(i-2)*.031
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  beacon_mesh.add_child(n)
 beacon_mesh.visible=false
func beacon(p,t,air):
 beacon_mesh.visible=true
 beacon_mesh.position=p
 if air:beacon_mesh.rotation=Vector3(t*10.,t*14.,t*6.)
 else:beacon_mesh.rotation=Vector3(0.,t*4.,0.)
