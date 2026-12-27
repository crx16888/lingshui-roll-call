extends RefCounted
# Presentation-only except where the shared field marks low obstacles.
var campus
var wheel
var wheel_source=Vector3.ZERO
var ring_pending=false
var paper_count=0
var leaf_material
func build(c):
 campus=c
 if c.is_bridge:
  for t in [[4.7,-5.6,-.52],[-4.73,21.6,.41],[2.3,-36.,1.97],[-3.3,34.,-1.7]]:
   papers(t[0],t[1],t[2])
  cycle(Vector2(4.61,-4.7),1.83,true)
  satchel(Vector2(-3.71,10.73),.52)
  umbrella(Vector2(-4.,-28.),.36)
  cycle(Vector2(-3.72,34.52),.23,true)
 else:
  for t in [[2.25,-27.46,.44],[-4.8,-37.15,.93],[7.8,-41.51,3.81],[-18.4,-6.9,4.1],[21.,28.,.09],[26.34,16.7,2.31],[13.09,59.21,.05],[-14.31,61.75,.2],[-23.6,10.3,4.31],[-8.1,-35.1,-.09],[-23.25,42.,2.73],[8.76,-57.,2.77]]:
   papers(t[0],t[1],t[2])
  cycle(Vector2(2.57,-27.41),-.54,true,true)
  cycle(Vector2(-6.91,-33.73),.82,true)
  cycle(Vector2(-23.8,10.3),1.2,true)
  cycle(Vector2(20.7,26.31),.18,true)
  cycle(Vector2(11.3,60.2),.54,true)
  for item in [[-24.31,-27.8,.1],[28.14,25.31,.4],[-28.71,4.76,.27]]:
   var q=Vector2(item[0],item[1])
   c.make_prop("rack",q,Vector2(1.19,.18),.46,item[2])
   for j in [-1,0,1]:
    var pos=q+Vector2(.71*j,.62).rotated(-item[2])
    cycle(pos,1.51+item[2]+.064*j,false)
  satchel(Vector2(2.64,-26.48),-.48)
  satchel(Vector2(7.46,-42.1),.13)
  satchel(Vector2(25.5,14.89),-1.84)
  satchel(Vector2(-22.5,46.78),-1.56)
  satchel(Vector2(2.07,64.3),1.51)
  umbrella(Vector2(-3.47,-33.36),-.47)
  umbrella(Vector2(9.72,-55.4),1.13)
  umbrella(Vector2(21.77,29.),.97)
  umbrella(Vector2(-23.34,40.75),1.13)
  umbrella(Vector2(-5.57,60.5),2.34)
 leaves()
func papers(x,z,angle):
 var pt=Vector2(x,z)
 if not campus.available(pt):return
 var n=campus.make_prop("papers",pt,Vector2.ZERO,0.,angle)
 n.position.y+=.006
 paper_count+=1
func umbrella(p,angle):
 if not campus.available(p):return
 var g=campus.make_prop("umbrella",p,Vector2(.37,.35),.76,angle)
 g.position.y+=.01
func satchel(p,angle):
 if not campus.available(p):return
 campus.make_prop("bookbag",p,Vector2(.16,.12),.417,angle)
func cycle(pt,orient,fallen,spinning=false):
 var b=campus.make_prop("campus_cycle",pt,Vector2.ZERO,0.,orient)
 var w=b.get_child(1)
 w.position=Vector3(.562,.336,0)
 if spinning:wheel=w
 var contact=Node3D.new()
 contact.position=b.position
 contact.rotation.y=orient
 campus.props.add_child(contact)
 if fallen:
  b.position.y+=.04
  b.rotate_object_local(Vector3.RIGHT,-1.19)
  campus.art.contact(contact,Vector3(0.,.015,-.36),Vector2(2.43,1.36),.76)
 else:
  b.position.y+=.012
  campus.art.contact(contact,Vector3(0.,.016,0.),Vector2(2.43,.47),.71)
 if spinning:wheel_source=w.global_position
func leaves():
 var rng=RandomNumberGenerator.new()
 rng.seed=9987 if campus.is_bridge else 13144
 var positions=[]
 var scales=[]
 var amount=800 if campus.is_bridge else 2347
 for i in amount:
  var x=0.
  var z=rng.randf_range(-55.,49. if campus.is_bridge else 68.)
  if campus.is_bridge:
   x=rng.randfn(5.91,.78) if i%2 else rng.randf_range(.0,6.7)
  else:
   x=rng.randfn(18.,4.1) if z>-.5 else rng.randfn(12.,3.12)
   if i%4==0:x=rng.randf_range(.0,32.)
  x*=1. if rng.randf()>.5 else -1.
  var p=Vector2(x,z)
  if not campus.available(p):continue
  var size=rng.randf_range(.62,1.59)
  var q=campus.world_point(p,.009)
  positions.append(Transform3D(Basis(Vector3.UP,rng.randf_range(.0,TAU)).scaled_local(Vector3.ONE*size),q))
  scales.append(rng.randf_range(.41,1.18))
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.use_colors=true
 batch.mesh=campus.art.bank("ginkgo").leaf
 batch.instance_count=positions.size()
 for i in positions.size():
  batch.set_instance_transform(i,positions[i])
  var t=scales[i]
  batch.set_instance_color(i,Color(t,t*.82,t*.41))
 var inst=MultiMeshInstance3D.new()
 inst.multimesh=batch
 leaf_material=campus.prop_material.duplicate()
 leaf_material.set_shader_parameter("leaves",true)
 inst.material_override=leaf_material
 inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 campus.add_child(inst)
func start(sound):
 if wheel:
  ring_pending=true
  sound.at("wheel",wheel_source,-18.)
func tick(time,sound,where,dt):
 if wheel and time<9.:
  wheel.rotation.z-=dt*6.72*pow(maxf(0.,1.-time/9.),1.4)
  if ring_pending and time>1.5 and where.distance_to(wheel_source)<3.68:
   sound.at("bell",wheel_source,-24.,.96)
   ring_pending=false
