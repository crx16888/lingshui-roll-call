extends Node3D
var parts={}
var peer=0
var seated=false
var posing=false
var wave=false
var height=.0
var elapsed=.0
var step=.0
var frozen=false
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
 joint("eyes","face",Vector3(0,.007,0))
 joint("lips","face",Vector3(0,-.056,0))
 for j in [-1,1]:
  var s=str(j)
  joint("arm"+s,"coat",Vector3(j*.217,.439,0))
  joint("hand"+s,"arm"+s,Vector3.DOWN*.295)
  joint("leg"+s,"",Vector3(.099*j,height,0))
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
 var yaw=clampf(glance,-.935,.935)
 var tilt=clampf(atan2(q.y,Vector2(q.x,q.z).length()),-.24,.3)
 var smile=clampf(sin(t*1.23)*.64+.45,0.,1.)
 var sway=sin(t*1.26)*.025
 parts.coat.position.y=height+breath*.0035
 parts.coat.rotation=Vector3(-.062 if seated else -.028+sway*.6,yaw*.22,sway+(.061 if posing and peer==0 else -.044 if posing else 0.))
 var f=parts.face
 f.rotation=f.rotation.lerp(Vector3(tilt+nod+breath*.022+.038,yaw*.78,.056*smile-.027),1.-exp(-dt*8.1))
 parts.eyes.scale.y=1. if posing else clampf(absf(fmod(t,3.77)-1.277)*13.,.053,1.)
 parts.lips.scale.y=1.+(1.85*absf(sin(t*16.1)*sin(t*10.1)) if speaking else .0)
 parts.lips.scale.x=1.+.073*smile
 for j in [-1,1]:
  var s=str(j)
  var arm=parts["arm"+s]
  var fore=parts["hand"+s]
  var lift=(wave or (posing and peer in [0,2])) and j==(-1 if peer==0 else 1)
  arm.rotation=Vector3(.77 if seated else .87 if lift else -.073+breath*.031,0.,j*(.18 if seated else .96 if lift else .135))
  fore.rotation=Vector3(.92 if seated else 1.74 if lift else .37+.059*sin(t*2.),j*.47 if seated else .0,-j*.137)
  if lift:fore.rotation.z+=sin(t*6.7)*.28
  if not seated:
   var walk=clampf(speed*.37,0.,1.)*sin(step)*j
   parts["leg"+s].rotation.x=walk*.51
   parts["shin"+s].rotation.x=minf(.0,walk*.47)
   arm.rotation.x-=walk*.42
