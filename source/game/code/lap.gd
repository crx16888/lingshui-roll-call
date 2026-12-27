extends RefCounted
# Last Lap is a short time trial on the original running track. Only fictional
# relay markers, equipment and infected take part in combat.
const POINTS=[Vector2(-41,-16),Vector2(-37.,-60.),Vector2(0.,-83.),Vector2(36.,-62.),Vector2(41.,-15.),Vector2(41.,35.),Vector2(25.,74.),Vector2(-15.,80.),Vector2(-39.,55.),Vector2(-41.,32.)]
const START=Vector2(-41.,32.)
const RADIUS=5.15
var gate=0
var locked=false
var elapsed=0.
var started=false
var splits=[]
var target
var poles
var core
var lamp
var gate_beam
var beacon
var active=false
var best=0.
var new_best=false
var clock=0.
var activated=.0
var jam_count=0
var previous_tier=0
var trigger_time=.0
var warm=.0
func setup(world):
 target=Node3D.new()
 world.props.add_child(target)
 poles=Node3D.new()
 target.add_child(poles)
 beacon=StandardMaterial3D.new()
 beacon.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 beacon.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 beacon.emission_enabled=true
 beacon.cull_mode=BaseMaterial3D.CULL_DISABLED
 for side in [-1.,1.]:
  var tower=Node3D.new()
  poles.add_child(tower)
  tower.position.x=side*5.08
  world.art.instantiate("timing",tower,world.prop_material)
  var flag=MeshInstance3D.new()
  var fence=BoxMesh.new()
  fence.size=Vector3(.11,6.6,.11)
  fence.material=beacon;flag.mesh=fence
  tower.add_child(flag)
  flag.position.y=3.35
  flag.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 gate_beam=MeshInstance3D.new()
 var bar=BoxMesh.new()
 bar.size=Vector3(10.22,.049,.27)
 bar.material=beacon;gate_beam.mesh=bar
 gate_beam.position=Vector3(0,.061,0)
 gate_beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 poles.add_child(gate_beam)
 var arc=MeshInstance3D.new()
 var ring=TorusMesh.new()
 ring.inner_radius=5.04;ring.outer_radius=5.17;ring.rings=48;ring.ring_segments=5
 arc.position.y=.086
 ring.material=beacon;arc.mesh=ring
 arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 poles.add_child(arc)
 core=Node3D.new();target.add_child(core)
 world.art.instantiate("interference",core,world.prop_material)
 lamp=OmniLight3D.new()
 lamp.omni_range=6.8
 lamp.position=Vector3(0,1.47,0)
 target.add_child(lamp)
 target.visible=false
func hide():
 active=false
 if target:target.visible=false
func centre():
 return POINTS[clampi(gate,0,POINTS.size()-1)]
func begin(g):
 if not target:setup(g.world)
 active=true
 gate=0;started=false;new_best=false
 best=g.profile["lap"+str(g.difficulty)]
 elapsed=.0;warm=.0;clock=.0;trigger_time=.0
 jam_count=0;splits=[]
 target.visible=true
 g.initial_tips=5.
 g.pitch=.075;g.yaw=.0
 g.position3=g.world.world_point(START)
 g.note("移动后开始计时　沿跑道穿过绿色光圈",4.1)
 g.world.show_score("READY")
 g.battery=true
 place(g)
func timecode(t):
 var tenths=floori(t*10.)
 return "%02d:%02d.%d"%[tenths/600,(tenths/10)%60,tenths%10]
func tint():
 var hue=Color("ff672f") if locked else Color("5affcd")
 beacon.albedo_color=Color(hue,.71)
 beacon.emission=hue
 beacon.emission_energy_multiplier=1.54
 lamp.light_color=hue
 core.visible=locked
func place(g):
 var prev=POINTS[gate-1] if gate>0 else START
 target.position=g.world.world_point(centre())
 var fwd=centre()-prev
 poles.rotation.y=atan2(fwd.x,fwd.y)
 locked=gate%2==1
 core.position=Vector3(0.,1.57,0.)
 tint()
 activated=elapsed
func send_foes(g):
 var p=centre()
 var d=(centre()-(POINTS[gate-1] if gate>0 else START)).normalized()
 var spread=Vector2(d.y,-d.x)
 var count=2 if gate<3 else (3 if gate<6 else 4)
 if g.difficulty==0:count=maxi(count-1,1)
 if g.difficulty==2:count+=1
 var many=g.enemies_active
 for i in count:
  if many>=g.hardcap:break
  var place_at=p-d*(3.22+randf_range(-2.,8.))+spread*((i-(count-1)*.5)*3.27)
  var pt=g.world.safe_pos(place_at)
  if pt.distance_to(Vector2(g.position3.x,g.position3.z))<13.:continue
  var kind=0
  if i==0 and gate>=2:kind=1
  if gate in [4,7,8] and i==1:kind=2
  var a=g.spawn_enemy(kind,pt,true)
  a.anger=32.
  if kind==1 and gate>=4:a.speed*=1.12
  many+=1
func try_shot(g,origin,dir,limit):
 if not active or not locked:return false
 var head=core.global_position
 if g.intersect(origin,dir,head,.63)>limit:return false
 rupture(g)
 return true
func slam(g):
 if not active or not locked:return
 if core.global_position.distance_to(g.camera.position)<2.8:rupture(g)
func rupture(g):
 jam_count+=1
 locked=false
 trigger_time=.64
 g.last_hit=.173
 var pt=core.global_position
 g.vfx.burst(pt,true,true,Vector3.UP,1)
 g.sound.at("staticburst",pt,-1.7)
 g.sound.fx("ping",-8.)
 for a in g.foes:
  if not a.down and a.position.distance_to(pt)<12.:
   a.windup=.0;a.dash=.0;a.charging=.0;a.strike_ready=false
   a.stumble=2.16;a.attack_cd=2.36;a.cry=0.;a.blink=.16
   var away=a.position-pt
   away.y=.0
   a.impulse=away.normalized()*6.2
 tint()
func tick(g,delta,p):
 warm+=delta
 if not started:
  if g.wish.length_squared()<.01 and not g.shoot_input:return
  g.sound.fx("beacon",-9.)
  started=true
  send_foes(g)
 elapsed+=delta
 trigger_time=maxf(.0,trigger_time-delta)
 clock+=delta
 if clock>.1:
  g.world.show_score(timecode(elapsed))
  clock=.0
 core.rotation.y=elapsed*1.69
 core.rotation.z=elapsed*1.28
 core.position.y=1.61+sin(elapsed*3.42)*.132
 lamp.light_energy=1.83+sin(elapsed*5.)*.42+trigger_time*(8. if g.options.flash else 1.)
 for a in g.foes:
  if not a.down and a.position.distance_to(g.position3)>58.:
   a.down=true;a.falling=2.2
 if locked or p.distance_to(centre())>RADIUS:return
 splits.append(elapsed)
 gate+=1
 if gate==POINTS.size():
  finish(g)
  return
 place(g)
 g.sound.fx("ping",-9.,1.05+gate*.025)
 g.sprint_amt=1.;g.fatigue=.0
 g.health=minf(100.,g.health+8.)
 g.bag[0]=mini(110,g.bag[0]+6)
 g.bag[1]=mini(37,g.bag[1]+2)
 g.bag[2]=mini(96,g.bag[2]+6)
 if gate%3==0:g.throwable=mini(3,g.throwable+1)
 send_foes(g)
func finish(g):
 active=false
 target.visible=false
 g.clear_buttons()
 g.gun.visible=false;g.torch.visible=false
 g.mappressed=false
 g.world.show_score(timecode(elapsed))
 g.state="victory"
 g.sound.clear()
 g.sound.fx("acquire",-9.)
 g.sound.fx("ping",-8.)
 if best<=.0 or elapsed<best:
  new_best=true;best=elapsed
  g.profile["lap"+str(g.difficulty)]=elapsed
 g.profile.total+=g.kills
 g.write_profile()
 g.mouse_for_state()
func describe(g):
 g.quest="最后一圈　　"+timecode(elapsed)
 if not started:g.guide="开始移动后计时，依次通过十个检查点"
 elif locked:g.guide="射击橙色核心解除干扰，近身也可按 V"
 else:g.guide="冲过绿色光圈　每过一站恢复体力"
