extends Node3D
var parts={}
var peer=0
var seated=false
var posing=false
var wave=false
var relaxed=false
var height=.0
var elapsed=.0
var step=.0
var frozen=false
var physiognomy:ShaderMaterial
var hair:ShaderMaterial
var wind=.0
var lips=.0
func joint(k,parent,at):
 var mesh=parts[k]
 if parent!="":mesh.reparent(parts[parent],false)
 mesh.position=at
func setup(models,id:int,sitting=false):
 peer=id;seated=sitting
 var cloth=models.base_mat.duplicate()
 parts=models.instantiate("winter"+str(id),self,cloth)
 height=.531 if seated else .925
 joint("coat","",Vector3.UP*height)
 joint("face","coat",Vector3(0,.65,-.018))
 physiognomy=ShaderMaterial.new()
 physiognomy.shader=preload("res://winter/portrait.gdshader")
 physiognomy.set_shader_parameter("faces",preload("res://winter/portraits.png"))
 physiognomy.set_shader_parameter("complexion",Color(["efc0a8","d9a382","d99b7d","e4af91","e6ad90"][id]))
 parts.face.material_override=physiognomy
 hair=ShaderMaterial.new()
 hair.shader=preload("res://winter/strand.gdshader")
 joint("trim","face",Vector3.ZERO)
 parts.face.scale=Vector3(1.088 if id==0 else 1.034,.957 if id==0 else .976,1.)
 joint("hair","face",Vector3.ZERO)
 parts.hair.material_override=hair
 if parts.has("locks"):
  joint("locks","coat",Vector3(0,.65,-.018))
  parts.locks.material_override=hair
 for j in [-1,1]:
  var s=str(j)
  joint("arm"+s,"coat",Vector3(j*[.179,.205,.198,.210,.185][peer],.439,0))
  joint("hand"+s,"arm"+s,Vector3.DOWN*.295)
  joint("leg"+s,"",Vector3([.086,.093,.09,.094,.089][peer]*j,height,0))
  joint("shin"+s,"leg"+s,Vector3.DOWN*.44)
  if seated:
   parts["leg"+s].rotation.x=1.49
   parts["shin"+s].rotation.x=-1.54
 scale=Vector3.ONE*([.972,1.042,.998,1.026,.954][peer] if not sitting else 1.)
 models.contact(self,Vector3(0,.015,-.146 if seated else -.04),Vector2(.82,.79),.58)
 elapsed=1.5*peer
 tick(.1,position+Vector3(0,1.4,-1.))
 return self
func tick(dt:float,at:Vector3,speaking=false,speed=0.):
 if frozen:return
 elapsed+=dt
 step+=speed*dt*2.6
 var t=elapsed
 var breath=sin(t*2.78)
 var nod=sin(9.2*t)*.033 if speaking else .0
 var q=to_local(at)-Vector3.UP*(height+.65)
 var glance=-atan2(q.x,-q.z)
 if absf(glance)>2.1 or q.length()>10.:glance=sin(t*.6)*.26
 var yaw=clampf(glance,-.81,.81)
 var tilt=clampf(atan2(q.y,Vector2(q.x,q.z).length()),-.165,.17)
 var smile=clampf(sin(t*1.23)*.64+.45,0.,1.)
 var sway=sin(t*1.26)*.025
 parts.coat.position.y=height+breath*.0035
 parts.coat.rotation=Vector3(-.062 if seated else -.028+sway*.6,yaw*.22,sway+(.061 if posing and peer==0 else -.044 if posing else 0.))
 var f=parts.face
 f.rotation=f.rotation.lerp(Vector3(tilt+nod+breath*.012+.012,yaw*.78,.056*smile-.027),1.-exp(-dt*8.1))
 var blink=1.-smoothstep(.006,.092,absf(fmod(t,3.77+.21*peer)-1.277))
 lips=lerpf(lips,absf(sin(t*17.2)*cos(t*7.84)) if speaking else 0.,1.-exp(-dt*24.))
 physiognomy.set_shader_parameter("blink",0. if posing else blink)
 physiognomy.set_shader_parameter("breath",lips)
 physiognomy.set_shader_parameter("smile",1. if posing else smile*.48)
 hair.set_shader_parameter("drape",f.basis.inverse()*Basis.from_scale(f.scale))
 hair.set_shader_parameter("sway",-.012*yaw+.005*sin(t*1.36))
 hair.set_shader_parameter("air",wind)
 if parts.has("locks"):
  parts.locks.rotation.y=f.rotation.y*.72
  parts.locks.rotation.z=f.rotation.z*.72
 for j in [-1,1]:
  var s=str(j)
  var arm=parts["arm"+s]
  var fore=parts["hand"+s]
  var lift=(wave or (posing and not relaxed and peer in [0,2])) and j==(-1 if peer==0 or posing else 1)
  arm.rotation=Vector3(.77 if seated else .87 if lift else -.073+breath*.031,0.,j*(.18 if seated else .96 if lift else .135))
  fore.rotation=Vector3(.92 if seated else 1.74 if lift else .37+.059*sin(t*2.),j*.47 if seated else .0,-j*.137)
  if lift:
   arm.rotation=Vector3(.902,-.29*j,.222*j)
   fore.rotation=Vector3(3.014,-1.374*j,(-1.126+.14*sin(t*6.7))*j)
  if seated:
   arm.rotation=Vector3(1.2,.528*j,.717*j) if peer==0 else Vector3(1.162,.575*j,.725*j)
   fore.rotation=Vector3(.585,1.739*j,.441*j) if peer==0 else Vector3(.566,1.803*j,.464*j)
  if not seated:
   var walk=clampf(speed*.37,0.,1.)*sin(step)*j
   parts["leg"+s].rotation.x=walk*.51
   parts["shin"+s].rotation.x=minf(.0,walk*.47)
   arm.rotation.x-=walk*.42
