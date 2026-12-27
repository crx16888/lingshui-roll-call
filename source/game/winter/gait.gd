extends RefCounted
## Procedural walking for the winter rig. Call after the idle pose and path
## transform are updated. All lengths are metres in the unscaled actor frame.
## Phase zero is heel strike on leg1. The opposite foot strikes at 0.5.
const FABRIC = preload("res://winter/outerwear.gdshader")
const CONTACT = preload("res://art/contact.png")
const THIGH = .44
const CALF = .37
const ANKLE = .115
const STANCE = .605

# One-frame notification, side of the foot being loaded and relative force.
var footfall := 0
var impact := 0.0
var weight := 0.0
var cadence := 0.0 # individual footsteps per second
var phase := 0.0

class Foot:
 var side: int
 var thigh: MeshInstance3D
 var shin: MeshInstance3D
 var shoe: ShaderMaterial
 var shade: MeshInstance3D
 var origin := Vector3.ZERO # the point directly below a flat ankle
 var flat := Vector3.ZERO
 var ankle := Vector3.ZERO
 var knee := Vector3.ZERO
 var hip := Vector3.ZERO
 var sole := Basis.IDENTITY
 var yaw := 0.0
 var pitch := 0.0
 var lift := 0.0
 var planted := false
 var time := 0.0

var _feet: Array[Foot] = []
var _skins: Dictionary = {}
var _rest: Dictionary = {}
var _active := false
var _tailored := false
var _last := Transform3D.IDENTITY
var _blend := 0.0
var _travel := 0.0
var _pace := 0.0
var _drive := 0.0
var _accel := 0.0
var _adjust := 0.0
var _length := 0.0
var _head := Vector3.ZERO

func _skin(node: MeshInstance3D, layer:int) -> ShaderMaterial:
 # Materials, not the shared mesh resources, own the moving vertices.
 var old: ShaderMaterial = node.material_override
 _skins[node] = [old,node.extra_cull_margin]
 var m := ShaderMaterial.new()
 m.shader = FABRIC
 m.set_shader_parameter("pattern",old.get_shader_parameter("pattern"))
 m.set_shader_parameter("walking_layer",layer)
 m.set_shader_parameter("plain_cloth",not _tailored)
 node.material_override = m
 node.extra_cull_margin = .25
 return m

func _contact(actor: Node3D) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 var p := PlaneMesh.new()
 p.size = Vector2(.222,.439) if _tailored else Vector2(.255,.451)
 var m := StandardMaterial3D.new()
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_texture = CONTACT
 m.albedo_color = Color(.005,.009,.017,0.)
 p.material = m
 n.mesh = p
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 actor.add_child(n)
 return n

func _start(actor, speed:float) -> void:
 _active = true
 _tailored = actor.parts.has("hem")
 phase = .585 if actor.peer in [0,2,6] else .085
 _last = actor.global_transform
 _pace = speed
 _accel = 0.
 _travel = 0.
 _adjust = 0.
 if _tailored:
  _skin(actor.parts.coat,2)
  _skin(actor.parts.hem,3)
 for j in [1,-1]:
  var foot := Foot.new()
  var key := str(j)
  foot.side = j
  foot.thigh = actor.parts["leg"+key]
  foot.shin = actor.parts["shin"+key]
  foot.shoe = _skin(foot.shin,1)
  foot.shade = _contact(actor)
  foot.origin = Vector3(j*.074,0.,.0)
  foot.yaw = -j*.081
  foot.time = fposmod(phase+(.5 if j<0 else .0),1.)
  _feet.append(foot)

func _release() -> void:
 for foot in _feet:
  if is_instance_valid(foot.shade):
   foot.shade.visible = false
   foot.shade.queue_free()
 for node in _skins:
  if is_instance_valid(node):
   node.material_override = _skins[node][0]
   node.extra_cull_margin = _skins[node][1]
 _skins.clear()
 _feet.clear()
 _rest.clear()
 _active = false
 _head = Vector3.ZERO
 _blend = 0.
 _pace = 0.
 _drive = 0.
 cadence = 0.
 weight = 0.
 phase = 0.

func reset(actor) -> void:
 ## Optional immediate cut for teleportation and camera setups.
 footfall = 0
 impact = 0.
 if not _active:return
 for name in _rest:
  if actor.parts.has(name):actor.parts[name].transform = _rest[name]
 _drape(actor)
 _release()

func _drape(actor) -> void:
 var face:Node3D = actor.parts.face
 actor.hair.set_shader_parameter("drape",face.basis.inverse()*Basis.from_scale(face.scale))

func _idle(actor,dt:float) -> void:
 # The original animator writes only X rotation on the calves and only
 # moves the unloaded hip vertically. Drop last frame's IK on the other axes.
 if not actor.seated:
  for foot in _feet:
   var leg := foot.thigh
   if not _tailored:
    leg.position = _rest[leg.name].origin if _rest.has(leg.name) else leg.position
    leg.rotation = Vector3(leg.rotation.x,0.,0.)
   elif foot.side == (1 if actor.peer==5 else -1):
    leg.position.y = actor.height
   foot.shin.rotation = Vector3(foot.shin.rotation.x,0.,0.)
 # Subtract the residual of the previous frame's small head compensation
 # after the gaze filter has run, otherwise the nod accumulates.
 actor.parts.face.rotation -= _head*exp(-dt*8.1)
 _head = Vector3.ZERO
 for name in ["leg1","leg-1","shin1","shin-1","coat","arm1","arm-1","hand1","hand-1","face","hem"]:
  if actor.parts.has(name):_rest[StringName(name)] = actor.parts[name].transform

func _pose(node:Node3D, basis:Basis, origin:Vector3) -> void:
 var idle:Transform3D = _rest[node.name]
 if weight>.9999:
  node.transform = Transform3D(basis,origin)
 else:
  node.transform = idle.interpolate_with(Transform3D(basis,origin),weight)

func _advance(f:Foot, delta:Transform3D, speed:float, correction:float) -> void:
 var j := float(f.side)
 var q := fposmod(phase+(.5 if j<0 else 0.),1.)
 var width := .055 if _tailored else .069
 var toe_out := -j*(.061 if _tailored else .089)
 var length := _length
 var strike := -.469*length
 # Re-express the last contact in the moving character frame. During stance
 # this is the only motion of the contact patch, even through a turn.
 f.origin = delta*f.origin
 f.origin.y = 0.
 f.origin.z += correction
 f.yaw += delta.basis.get_euler().y
 f.yaw = clampf(f.yaw,-.39,.39)
 if q < f.time:
  f.origin = Vector3(j*width,0.,strike+2.*q*length)
  f.yaw = toe_out
  if weight>.32 and speed>.063:
   footfall = f.side
   impact = weight*clampf(.12+.75*speed,.0,1.)
 f.time = q
 f.planted = q < STANCE
 f.flat = f.origin
 f.lift = 0.
 var yaw := f.yaw
 var heel := _drive*(.175 if _tailored else .198)
 var push := _drive*(.569 if _tailored else .638)
 if f.planted:
  # Heel rocker, full-foot support, heel rise, then toe-off.
  f.pitch = heel*(1.-smoothstep(0.,.104,q))-push*smoothstep(.405,.626,q)
 else:
  var u := (q-STANCE)/(1.-STANCE)
  var arc := sin(PI*u)
  var sweep := smoothstep(.0,1.,u)
  var remaining := (1.-q)*2./cadence
  var landing := Vector3(j*width,0.,strike-remaining*speed)
  # Cap only the airborne trailing leg after rapid acceleration. Contact
  # coordinates remain fixed throughout the load-bearing interval.
  f.flat = f.origin.lerp(landing,sweep)
  f.flat.z = lerpf(f.flat.z,minf(.428,f.flat.z),smoothstep(.0,.126,u))
  f.flat.x += j*.017*_drive*arc*arc
  f.lift = _drive*arc*(.046+.017*sin(TAU*u))
  yaw = lerpf(f.yaw,toe_out,sweep)-j*.036*arc
  # The heel leads as the knee folds. Dorsiflex before reaching forward.
  f.pitch = lerpf(-push*.976,heel,smoothstep(.15,.87,u))-.11*_drive*sin(PI*clampf(u/.43,0.,1.))
 f.pitch *= smoothstep(.0,.11,_travel)
 var turn := Basis(Vector3.UP,yaw)
 f.sole = turn*Basis(Vector3.RIGHT,f.pitch)
 var pivot:float = (.048 if _tailored else .06) if f.pitch>0. else -.15
 f.ankle = f.flat+Vector3.UP*f.lift+turn*Vector3(0.,0.,pivot)+f.sole*Vector3(0.,ANKLE,-pivot)
 var shadow:StandardMaterial3D = f.shade.mesh.material
 var contact := 1.-smoothstep(.001,.064,f.lift)
 shadow.albedo_color = Color(.006,.009,.018,weight*(.075+.49*contact)*(1.-.41*absf(f.pitch)))
 f.shade.position = f.flat+turn*Vector3(0.,.012,-.063+f.pitch*.139)
 f.shade.rotation.y = yaw
 f.shade.scale.z = 1.-.48*absf(f.pitch)

func _clearance(f:Foot, loaded:Foot) -> void:
 # A sharp bend can carry the planted shoe across the new forward axis.
 # Route the free foot around it. Never push a planted foot sideways.
 if f.planted:return
 var u := (f.time-STANCE)/(1.-STANCE)
 var ease := smoothstep(0.,.112,u)*(1.-smoothstep(.79,1.,u))
 var offset := f.ankle-loaded.ankle
 var passing := 1.-smoothstep(.15,.415,absf(offset.z))
 var room := (.111 if _tailored else .133)*passing+.037*(1.-passing)
 var change := f.side*ease*maxf(0.,room-f.side*offset.x)
 f.flat.x += change
 f.ankle.x += change
 f.shade.position.x += change

func _axis(up:Vector3,forward:Vector3) -> Basis:
 var x := forward.cross(up).normalized()
 return Basis(x,up,x.cross(up))

func _solve(f:Foot) -> void:
 # Analytic two-link IK with a soft forward knee pole. The sole keeps its
 # own heading, independent of the calf angle during the support phase.
 var span := f.ankle-f.hip
 var dist := clampf(span.length(),.24,THIGH+CALF-.00025)
 var axis := span.normalized()
 var toe := Vector3(.059*f.side,0.,-1.).normalized()
 var along := (THIGH*THIGH-CALF*CALF+dist*dist)/(2.*dist)
 var arc := sqrt(maxf(0.,THIGH*THIGH-along*along))
 var pole := (toe-axis*toe.dot(axis)).normalized()
 f.knee = f.hip+axis*along+pole*arc
 var upper := _axis((f.hip-f.knee).normalized(),toe)
 var lower := _axis((f.knee-f.ankle).normalized(),toe)
 _pose(f.thigh,upper,f.hip)
 _pose(f.shin,upper.transposed()*lower,Vector3.DOWN*THIGH)
 var relative := lower.transposed()*f.sole
 f.shoe.set_shader_parameter("ankle_pose",Basis.IDENTITY.slerp(relative,weight))
 f.shoe.set_shader_parameter("toe_flex",maxf(0.,-f.pitch-.018)*weight)

func _torso(actor,body:Vector3,drive:float,t:float,turn:float) -> void:
 var coat:Node3D = actor.parts.coat
 var old:Vector3 = coat.rotation
 var roll := -.034*sin(t-.05)*drive
 var twist := -.097*cos(t-.21)*drive
 var pitch := -.041-.045*drive-.013*clampf(_accel,-1.,1.)+.011*sin(t*2.-.48)*drive
 var torso := Vector3(pitch+.17*old.x,twist+.54*old.y+.026*turn,roll+.12*old.z)
 _pose(coat,Basis.from_euler(torso),body)
 # Counter-rotate the head to keep the gaze stable while the shoulders turn.
 _head = weight*Vector3(.031*drive-.011*sin(2.*t-.82)*drive,-twist*.78+.46*old.y,-roll*.68)
 actor.parts.face.rotation += _head
 _drape(actor)
 for f in _feet:
  var j := f.side
  if actor.wave and j==(-1 if actor.peer==0 else 1):continue
  var arm:Node3D = actor.parts["arm"+str(j)]
  var hand:Node3D = actor.parts["hand"+str(j)]
  var beat := -j*cos(t-.23)
  var loose := sin(2.*t-.61+j*.39)
  var bias:float = sin(.87*actor.elapsed+actor.phase+j*.9)
  var swing := drive*(.219*beat+.017*loose)+.014*bias
  var side := j*(.182 if _tailored else .165)
  var upper := Vector3(-.144+swing,-j*.058,side-roll*.76+j*.013*loose)
  var elbow := .342+drive*(.101*beat+.047*j*sin(t-.3))+.02*bias
  var lower := Vector3(elbow,-j*(.171+.049*beat),-j*(.077+.011*bias))
  _pose(arm,Basis.from_euler(upper),arm.position)
  _pose(hand,Basis.from_euler(lower),hand.position)
 if _tailored:
  var tail:Node3D = actor.parts.hem
  var blow:float = actor.wind*sin(actor.elapsed*1.9)
  var fold := Vector3(-pitch-.019*drive+.017*blow,
     -.90*torso.y+.052*cos(t-.43)*drive,-.83*torso.z+.023*sin(t-.51)*drive)
  _pose(tail,Basis.from_euler(fold),tail.position)
  for piece in [coat,tail]:
   var cloth:ShaderMaterial = piece.material_override
   var local:Transform3D = piece.transform if piece==coat else coat.transform*piece.transform
   var inv := local.affine_inverse()
   for f in _feet:
    var line := Basis(inv*f.hip,inv*f.knee,inv*f.ankle)
    cloth.set_shader_parameter("leg_pos" if f.side==1 else "leg_neg",line)
   cloth.set_shader_parameter("walk_weight",weight)
   if piece==tail:
    cloth.set_shader_parameter("trail",weight*drive*Vector2(sin(2.*t-.53),cos(t-.96)))

func apply(actor,dt:float,speed:float) -> void:
 footfall = 0
 impact = 0.
 if actor.frozen or dt<=0.:return
 var moving:bool = speed>.021 and not actor.seated and not actor.posing
 if not moving and not _active:return
 var root:Transform3D = actor.global_transform
 var scale := maxf(.3,root.basis.y.length())
 var v := clampf(speed/scale,0.,1.92)
 if not _active:_start(actor,v)
 _idle(actor,dt)
 var delta := root.affine_inverse()*_last
 _last = root
 if actor.seated or actor.posing or delta.origin.length()>.61 or dt>.24:
  _drape(actor)
  _release()
  return
 _blend = move_toward(_blend,1. if moving else .0,dt/(.19 if moving else .31))
 weight = smoothstep(0.,1.,_blend)
 if _blend<=0.:
  _drape(actor)
  _release()
  return
 _travel += dt
 _accel = lerpf(_accel,(v-_pace)*4.5,1.-exp(-dt*12.))
 _pace = lerpf(_pace,v,1.-exp(-dt*12.))
 _drive = clampf(sqrt(_pace/1.13),.0,1.16)
 # Shorter, quicker first step, followed by the character's natural cadence.
 var first := 1.-smoothstep(.15,.46,_travel)
 var natural := clampf((1.08+.88*_drive)/sqrt(scale),1.09,2.37)
 var target := maxf(natural,v/.606)
 _length = clampf(lerpf(_pace,v,.78)/target,.0,.626)
 # Shorten a support interval rather than stretching the stance leg when
 # the route accelerates, or when the outside shoe travels farther on a bend.
 var urgency := .0
 for f in _feet:
  if f.time>.17 and f.time<STANCE:
   var ahead := f.origin.z-(2.*f.time-.469)*.570
   urgency = maxf(urgency,clampf(ahead*11.,.0,.99))
 _adjust = lerpf(_adjust,urgency,1.-exp(-dt*(22. if urgency>_adjust else 10.)))
 cadence = clampf(target+.51*first+_adjust,1.09,3.27)
 phase = fposmod(phase+.5*cadence*dt,1.)
 var t := TAU*phase
 var correction := v*dt if delta.origin.length_squared()<.00000001 else 0.
 var turn := clampf(-delta.basis.get_euler().y/(dt*2.5),-1.,1.)
 var sway := .028*_drive*sin(t-.048)
 var hip_height:float = actor.height-.006-(_drive*_drive)*(.021+.018*cos(2.*t-.32))
 var center := Vector3(sway,hip_height,0.)
 var yaw := .112*_drive*cos(t-.04)
 var drop := .043*_drive*sin(t-.095)
 var pelvis := Basis.from_euler(Vector3(0.,yaw,drop))
 # Both legs share one pelvis. Lower the hips only as far as necessary
 # for the longer reach before solving either knee.
 for f in _feet:
  _advance(f,delta,v,correction)
 _clearance(_feet[0],_feet[1])
 _clearance(_feet[1],_feet[0])
 for f in _feet:
  f.hip = pelvis*Vector3(f.side*(.084 if _tailored else .093),0.,0.)
  var rel := f.ankle-(center+f.hip)
  var fall := sqrt(maxf(.0,pow(THIGH+CALF-.001,2)-rel.x*rel.x-rel.z*rel.z))
  var ceiling := f.ankle.y+fall-f.hip.y
  var ease := maxf(0.,.016-absf(ceiling-center.y))
  center.y = minf(center.y,ceiling)-ease*ease/.064
 for f in _feet:
  f.hip += center
  _solve(f)
 _torso(actor,center,_drive,t,turn)
