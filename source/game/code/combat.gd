extends Node3D

const Campus=preload("res://code/campus.gd")
const Models=preload("res://code/models.gd")
const Weapon=preload("res://code/weapon.gd")
const Husk=preload("res://code/actor.gd")
const Sfx=preload("res://code/sound.gd")
const FX=preload("res://code/vfx.gd")
const USP=[12,5,24]
const DELAY=[.215,.885,.109]
const SHOT=["shot","boom","auto"]
var camera:Camera3D
var world
var plaza
var bridge_map
var coda=preload("res://code/coda.gd").new()
var lap=preload("res://code/lap.gd").new()
var gun
var sound
var models
var vfx
var torch:SpotLight3D
var state="menu"
var playmode="story"
var difficulty=1
var bindings=preload("res://code/controls.gd").new()
var options={"language":0,"caption_lang":0,"sensitivity":.95,"fov":68.,"volume":.78,"music":.68,"shake":.72,"quality":1,"flash":true,"fps":false,"invert":false,"ads_toggle":false,"subtitles":true,"auto":true,"assist":false,"brightness":1.}
var elapsed=0.
var people=0
var battery=false
var evacuating=false
var uploaded=false
var tx=0.
var freq=0.
var held_tag=""
var health=100.
var hurt_timer=0.
var ouch=0.
var hurt_dir=0.
var regen=0.
var warnings=0.
var blur=0.
var position3=Vector3(0,0,-23)
var yaw=0.0
var pitch=0.
var velocity3=Vector3.ZERO
var speed_factor=.0
var sprint=false
var walk_timer=0.
var gun_id=0
var mag=[12,5,24]
var bag=[48,13,24]
var ready_timer=0.
var reload_dt=-1.
var reload_len=0.
var reload_stage=0
var queued_shot=0.
var aim_input=false
var shoot_input=false
var use_input=false
var wish=Vector2.ZERO
var sprint_input=false
var crouch=false
var ads=false
var fire_kick=Vector2.ZERO
var spring=Vector2.ZERO
var shot_flash=.0
var last_hit=.0
var headshot=.0
var lethal=.0
var foes=[]
var kills=0
var crits=0
var shots=0
var hits=0
var hit_count=0
var loud=0.
var throwable=1
var lure_timer=0.
var lure_pos=Vector3.ZERO
var lure_start=Vector3.ZERO
var lure_land=Vector3.ZERO
var lure_flight=.0
var lure_elapsed=.0
var lure_clip=""
var screen_alert=""
var alert_time=.0
var alert_source=Vector3.ZERO
var echo_cooldown=.0
var pace_audio=.0
var side_hit=.0
var aim_slack=.0
var lure_next=.0
var combat=.0
var risk=.0
var nearest=.0
var threat_hint=0.
var maybe_refill=.0
var shot_rng=RandomNumberGenerator.new()
var notice=""
var note_time=.0
var attack_bump=0.
var recoil_side=.0
var crouch_height=1.64
var toolcd=0.
var ping_time=0.
var pitch_bump=.0
var reload_index=0
var echo_dist=0.
var echo_warning=false
var burst_cd=0.
var jump_y=0.
var jump_speed=0.
var step_buffer=0.
var heal_fx=0.
var sprint_amt=1.
var footsteps=.0
var tracking_mark=false
var thump_delay=.0
var shell_dt=0.
var op_cool=.0
var impact_noise=.0
var move_kit=false
var active_time=.0
var hit_sign_time=.0
var damage_in=0.
var guard=.0
var detail=""
var timers=[]
var melee_progress=0.
var threat_dir=.0
var nearest_foe=null
var enemies_active=0
var scene_director=0.
var wave=0
var free_cam=false
var fatigue=.0
var camera_height=1.64
var use_flashlight=false
var storm_timer=25.
var bolt_flash=.0
var footsteps_last=0.
var pending_sounds=[]
var mission_lock=0.
var shell_pickup=false
var player_speed=0.
var hardcap=12
var threat_notice=.0
var aim_assist=0.
var reloading=false
var enemy_seed=0
var free_hide=false
var dummies=false
var kills_rush=0
var serial=0
var auto_test=false
var dry_cooldown=0.
var shove_cd=0.
var last_shot_at=-100.
var pump_eject=-1.
var burst_bloom=.0
var pitch_offset=0.
var turn_remaining=.0
var turn_sign=1.
var wheel_lock=.0
func build_game():
 models=Models.new()
 world=Campus.new()
 add_child(world)
 world.load_campus()
 world.setup_playfield(models)
 plaza=world
 sound=Sfx.new()
 add_child(sound)
 sound.setup()
 vfx=FX.new()
 add_child(vfx)
 vfx.setup(models,sound)
 camera=Camera3D.new()
 camera.near=.014;camera.far=255.
 add_child(camera);camera.current=true
 gun=Weapon.new()
 camera.add_child(gun)
 gun.build(models)
 torch=SpotLight3D.new()
 camera.add_child(torch)
 torch.position=Vector3(.14,-.1,-.27)
 torch.light_color=Color("d0e9ff")
 torch.light_energy=8.2;torch.spot_range=30.;torch.spot_angle=24.
 torch.spot_angle_attenuation=2.15;torch.spot_attenuation=.93
 torch.visible=false
 for i in 3:models.bank("husk"+str(i))
func clear_buttons():
 aim_input=false;shoot_input=false;use_input=false;sprint_input=false
 wish=Vector2.ZERO;queued_shot=0.
func reset_combat():
 for a in foes:a.queue_free()
 foes.clear()
 vfx.clear();sound.clear()
 clear_buttons()
 position3=world.world_point(world.spawn)
 yaw=0.;pitch=.068;turn_remaining=.0;wheel_lock=.0;warnings=.0;velocity3=Vector3.ZERO;speed_factor=0.;sprint=false
 walk_timer=.0;footsteps=.0;crouch_height=1.64;camera_height=position3.y+1.64
 health=100.;sprint_amt=1.;hurt_timer=.0;regen=.0;ouch=0.;guard=1.8;damage_in=0.
 mag=[12,5,24];bag=[48,13,24] if difficulty==1 else ([60,22,48] if difficulty==0 else [36,10,12])
 pump_eject=-1.;gun.landing=.0;gun.rushing=.0;gun.sink=.0;gun.step_time=.0
 gun_id=0;gun.select(0);ready_timer=.28;reload_dt=-1.;reload_stage=0;gun.empty=false;gun.sway=Vector2.ZERO;gun.timer=0.
 velocity3=Vector3.ZERO;fire_kick=Vector2.ZERO;spring=Vector2.ZERO;jump_y=0.;jump_speed=0.
 shot_flash=.0;last_hit=.0;headshot=.0;lethal=.0;ads=false;held_tag="";freq=.0
 hits=0;shots=0;hit_count=0;crits=0;kills=0;shove_cd=.0;melee_progress=.0
 loud=0.;throwable=1;lure_timer=.0;combat=.0;risk=.0;nearest=99.;threat_hint=.0;notice="";note_time=.0
 pitch_bump=0.;heal_fx=.0;pending_sounds.clear();use_flashlight=false;torch.visible=false
 fatigue=.0;active_time=.0;impact_noise=0.;enemies_active=0;last_shot_at=-100.;dry_cooldown=0.;burst_bloom=0.
 free_hide=false;echo_warning=false;screen_alert="";alert_time=.0;echo_cooldown=.0;pace_audio=.0;lure_flight=0.;lure_elapsed=0.;lure_clip="";storm_timer=19.;bolt_flash=.0;gun.visible=playmode!="photo"
 camera.fov=options.fov
func note(t,sec=2.25):
 notice=t;note_time=sec
func later(delay,key,db,pitch_scale=1.):
 pending_sounds.append([delay,key,db,pitch_scale])
func select_weapon(index):
 if index<0 or index>=USP.size() or index==gun_id or playmode=="photo":return
 gun_id=index
 pump_eject=-1.
 reload_dt=-1.
 queued_shot=.0
 ready_timer=maxf(.31,ready_timer*.56)
 gun.select(gun_id)
 sound.fx("swish",-14.,1.23)
 sound.fx("clack",-12.,.9)
 if mag[gun_id]==0 and bag[gun_id]>0 and options.auto:begin_reload()
func begin_reload():
 if reload_dt>=.0 or mag[gun_id]>=USP[gun_id] or playmode=="photo":return
 if bag[gun_id]<=0:
  note("没有备用弹药　可滚轮切枪或靠近绿色补给箱")
  return
 reload_stage=0;reload_dt=0.;reload_len=[1.39,.613,1.725][gun_id]
 queued_shot=.0
func reload_tick(dt):
 if reload_dt<0:return
 reload_dt+=dt
 var q=reload_dt/reload_len
 if gun_id!=1:
  if q>.113 and reload_stage==0:
   sound.fx("magout",-10.);reload_stage=1
  elif q>.515 and reload_stage==1:
   sound.fx("magin",-9.);reload_stage=2
  elif q>.776 and reload_stage==2:
   sound.fx("rack",-9.);reload_stage=3
 elif q>.53 and reload_stage==0:
  sound.fx("single",-9.,randf_range(.93,1.08));reload_stage=1
 if q>=1.:
  var got=mini(USP[gun_id]-mag[gun_id],bag[gun_id])
  if gun_id==1:got=mini(got,1)
  bag[gun_id]-=got;mag[gun_id]+=got
  reload_dt=-1.
  if gun_id==1 and mag[1]<5 and bag[1]>0 and not shoot_input:begin_reload()
  else:ready_timer=.063
func camera_turn(d:Vector2):
 var sens=.00205*options.sensitivity*(.56 if ads else 1.)*(.74 if aim_slack>.0 and options.assist and ads else 1.)
 yaw=wrapf(yaw-d.x*sens,-PI,PI)
 pitch=clampf(pitch-(d.y*sens)*(-1. if options.invert else 1.),-1.36,1.36)
 gun.sway=(gun.sway-d*.31).limit_length(54.)
func quick_turn():
 if turn_remaining>.02:return
 turn_sign=-1. if threat_dir>=0. and nearest<16. else 1.
 turn_remaining=PI
func motion(dt):
 wheel_lock=maxf(0.,wheel_lock-dt)
 if turn_remaining>0.:
  var step=minf(turn_remaining,dt*13.6)
  turn_remaining-=step
  yaw=wrapf(yaw+turn_sign*step,-PI,PI)
 var photo=playmode=="photo" or (playmode=="winter" and not gun.visible)
 ads=aim_input and not photo and reload_dt<0 and not use_input
 sprint=sprint_input and wish.y<-.32 and not ads and not use_input and fatigue<=0 and not shoot_input and elapsed-last_shot_at>.24
 if sprint and not photo:
  sprint_amt=maxf(0.,sprint_amt-dt*.129)
  if sprint_amt<.015:fatigue=1.57
 else:
  fatigue=maxf(0.,fatigue-dt)
  sprint_amt=minf(1.,sprint_amt+dt*.195)
 var sp= (7.92 if photo else 6.2) if sprint else 3.86
 if ads:sp=2.44
 if use_input:sp=minf(sp,2.72)
 var direction=Vector3(wish.x,0.,wish.y).rotated(Vector3.UP,yaw)
 velocity3=velocity3.lerp(direction*sp,1.-exp(-dt*(16. if direction.length()>0 else 21.)))
 var prev=position3
 position3=world.slide(position3,velocity3*dt)
 for a in foes:
  if a.down:continue
  var diff=position3-a.position
  diff.y=0.
  var dist=diff.length()
  if dist<.8 and dist>.001:
   position3=world.slide(position3,diff.normalized()*minf(.8-dist,dt*4.))
 player_speed=Vector2(position3.x-prev.x,position3.z-prev.z).length()/maxf(.00001,dt)
 if jump_y>0. or jump_speed>0.:
  jump_speed-=dt*16.9
  jump_y+=jump_speed*dt
  if jump_y<=0:
   jump_y=0.;jump_speed=.0;gun.landing=-.034*options.shake
   sound.fx("drop",-10.)
 speed_factor=lerpf(speed_factor,clampf(player_speed/4.,0.,1.) if jump_y<=.0 else .0,1.-exp(-dt*12.))
 walk_timer+=dt*player_speed*2.09
 footsteps+=dt*player_speed*(.84 if sprint else 1.)
 if footsteps>1.64 and jump_y<=.0:
  footsteps=.0
  var floor_sound="step"
  if world.is_stadium:floor_sound="turf" if absf(position3.x)<34.6 and absf(position3.z)<51.9 else "runway"
  sound.fx(floor_sound+str(randi_range(0,2)),-13. if sprint else -18.,randf_range(.89,1.1))
  if sprint and not photo:noise(position3,13.,.14)
 camera_height=lerpf(camera_height,position3.y+crouch_height,1.-exp(-dt*21.))
 var bob=options.shake*speed_factor*(.029 if sprint else .014)*(.55 if ads else 1.)
 camera.position=Vector3(position3.x,camera_height+jump_y+bob*sin(walk_timer*2.),position3.z)
 pitch_bump=move_toward(pitch_bump,.0,dt*1.46)
 spring=spring.lerp(Vector2.ZERO,1.-exp(-dt*13.))
 fire_kick=fire_kick.lerp(spring,1.-exp(-dt*33.))
 camera.rotation=Vector3(pitch+fire_kick.y+pitch_bump*.148,yaw+fire_kick.x,options.shake*(.0055*sin(walk_timer)*speed_factor+ouch*.023*recoil_side))
 camera.fov=lerpf(camera.fov,30. if photo and aim_input else options.fov+(5. if sprint else 0.)-(15. if ads else .0),1.-exp(-dt*12.6))
 gun.max_recoil=.64+.36*options.shake
 gun.rounds=mag[gun_id]
 gun.empty=mag[gun_id]==0
 gun.update(dt,speed_factor,sprint,ads,reload_dt/reload_len if reload_dt>=0 else -1.,freq>0,not options.flash)
func jump():
 if jump_y<=.0 and jump_speed==.0 and not use_input:
  jump_speed=4.46;gun.landing=.012
  sound.fx("swish",-20.)
func shot_pressed():
 if playmode=="photo":return
 if gun_id==1 and reload_dt>=0 and mag[1]>0:
  reload_dt=-1.;ready_timer=.081
 queued_shot=.188
 shoot_input=true
func gun_tick(dt):
 if pump_eject>0.:
  pump_eject-=dt
  if pump_eject<=0.:
   vfx.eject(camera.global_transform,true,position3.y,gun.aim)
 ready_timer=maxf(0.,ready_timer-dt)
 reload_tick(dt)
 dry_cooldown=maxf(0.,dry_cooldown-dt)
 queued_shot=maxf(0.,queued_shot-dt)
 burst_bloom=maxf(.0,burst_bloom-dt*2.3)
 if playmode=="photo" or use_input or melee_progress>.14:return
 if ready_timer<=.0 and reload_dt<0:
  if queued_shot>.0 or shoot_input:
   if mag[gun_id]>0:fire()
   elif options.auto and bag[gun_id]>0:begin_reload()
   elif dry_cooldown<=.0:
    sound.fx("clack",-5.)
    note("按 R 装填" if bag[gun_id]>0 else "弹药用尽    切换武器 / 绿色补给箱 / V 近战")
    dry_cooldown=.52
  elif mag[gun_id]==0 and bag[gun_id]>0 and options.auto:begin_reload()
func assisted_direction(o:Vector3,d:Vector3):
 # Only soften small tracking errors inside an ADS cone. No camera snapping.
 if not options.assist or not ads:return d
 var dot_min=.99941
 var result=d
 for a in foes:
  if a.down:continue
  for p in [a.chest_point(),a.aim_point()]:
   var off:Vector3=p-o
   if off.length_squared()>900.:continue
   var candidate=off.normalized()
   var score=candidate.dot(d)
   if score>dot_min and world.clear_view(o,p):
    dot_min=score;result=candidate
 if dot_min>.99941:aim_slack=.26
 return d.lerp(result,.55).normalized()
func fire():
 queued_shot=0.;last_shot_at=elapsed
 mag[gun_id]-=1;shots+=1
 var fast=gun_id==2
 var heavy=(gun_id==1)
 ready_timer=DELAY[gun_id]
 gun.rounds=mag[gun_id]
 gun.empty=mag[gun_id]==0
 gun.fire()
 gun.update(0.,speed_factor,sprint,ads,-1.,false,not options.flash)
 shot_flash=.054 if fast else .083
 var right=randf_range(-1.,1.)
 var bloom=burst_bloom
 burst_bloom=minf(1.,burst_bloom+(.399 if fast else .62))
 spring=Vector2(.016*right,.129 if heavy else .049)*options.shake*(.72 if ads else 1.)
 if fast:spring=Vector2(.018*right,.043+.022*bloom)*options.shake*(.69 if ads else 1.)
 sound.fx(SHOT[gun_id]+str(randi_range(0,2)),-5.4 if fast else -3.8 if not heavy else -2.6,randf_range(.962,1.04))
 if heavy:
  later(.11,"pump",-8.5)
  pump_eject=.196
 else:vfx.eject(camera.global_transform,false,position3.y,gun.aim)
 noise(position3,44. if heavy else 33. if fast else 27.,1. if heavy else .78 if fast else .53)
 var origin:Vector3=camera.position
 var dir:Vector3=assisted_direction(origin,-camera.global_basis.z)
 var scatter=(.054 if not ads else .037) if heavy else (.0 if ads else .0021+bloom*.004)
 if fast:scatter=(.0016+bloom*.0115) if ads else (.00348+bloom*.0217+speed_factor*.004)
 var contacts={}
 var scored=false
 var end=origin+dir*72.
 for n in (10 if heavy else 1):
  var off=Vector2.from_angle(randf()*TAU)*sqrt(randf())*scatter
  if n==0 and not fast:off=Vector2.ZERO
  var d=(dir+camera.global_basis.x*off.x+camera.global_basis.y*off.y).normalized()
  var lim=world.ray_depth(origin,d,85.,.083)
  var result=pick(origin,d,lim)
  var a=result[0];var crit=result[1];var depth=result[2]
  var pt=origin+d*depth
  if n==0:end=pt
  if coda.running and coda.try_shot(self,origin,d,depth):
   scored=true
   continue
  if lap.active and lap.try_shot(self,origin,d,depth):
   scored=true
   continue
  if a!=null:
   scored=true
   var damage=(17.5 if heavy else 21.7*clampf(1.-(depth-17.)*.023,.61,1.) if fast else 35.0)
   if crit:damage*=2.66 if not heavy else 1.84
   if heavy:damage*=clampf(1.-(depth-9.)*.039,.42,1.)
   if not contacts.has(a):contacts[a]=[0.,crit,pt]
   contacts[a][0]+=damage
   if crit:contacts[a][1]=true
  elif lim<84.8 and n<4:
   vfx.burst(pt,false,false,d)
   if lim<33. and d.y<-.064:vfx.chip(pt,world)
  if (n==0 or (heavy and n%4==0)) and not ads:
   vfx.trail(origin+dir*.78+camera.global_basis*Vector3(.12,-.10,0),pt,.0042)
 if scored:
  hits+=1
  for a in contacts:
   var info=contacts[a]
   strike(a,info[0],info[1],info[2],dir,heavy)
 else:
  if origin.distance_to(end)<42.:sound.at("metal",end,-10.,randf_range(.83,1.12))
func intersect(o:Vector3,d:Vector3,c:Vector3,r:float)->float:
 var diff=c-o
 var f=diff.dot(d)
 var q=r*r-(diff.length_squared()-f*f)
 if q<0. or f<0.:return INF
 return maxf(.01,f-sqrt(q))
func pick(o:Vector3,d:Vector3,maxdist:float):
 var best=maxdist
 var target=null
 var head=false
 for a in foes:
  if a.down:continue
  var c:Vector3=a.chest_point()
  if c.distance_squared_to(o)>(best+1.)*(best+1.):continue
  if intersect(o,d,c,1.62)>best:continue
  var s=a.chosen_scale
  var tt=intersect(o,d,a.aim_point(),.174*s)
  if tt<best:
   best=tt;target=a;head=true
   continue
  var x=a.global_basis.x.normalized()
  tt=minf(intersect(o,d,c,.263*s),intersect(o,d,c-Vector3.UP*.28*s,.219*s))
  for h in [-1,1]:
   tt=minf(tt,intersect(o,d,c+x*.222*h*s+Vector3.UP*.047*s,.124*s))
   var limb=(h+1)/2
   var elbow=a.hands[limb].global_position
   tt=minf(tt,intersect(o,d,elbow,.091*s))
   tt=minf(tt,intersect(o,d,elbow.lerp(a.arms[limb].global_position,.5),.098*s))
   tt=minf(tt,intersect(o,d,a.hands[limb].to_global(Vector3(0,-.158,0)),.083*s))
   var k=a.boots[limb].global_position
   tt=minf(tt,intersect(o,d,k,.159*s))
   tt=minf(tt,intersect(o,d,k.lerp(a.legs[(h+1)/2].global_position,.52),.147*s))
   tt=minf(tt,intersect(o,d,k-Vector3.UP*.244*s,.119*s))
  if tt<best:best=tt;head=false;target=a
 return [target,head,best]
func strike(a,amount,crit,pt,dir,heavy):
 if a.down:return
 a.life-=amount
 hit_count+=1
 last_hit=.205;hit_sign_time=elapsed
 if crit:
  crits+=1;headshot=.23
  sound.fx("head",-11.,randf_range(.92,1.12))
 a.hit_effect=.127
 a.flinch_side=1. if randf()>.5 else -1.
 vfx.burst(pt,true,crit,dir,a.category)
 a.anger=12.;a.target=position3
 a.impulse=Vector3(dir.x,.0,dir.z)*(3.86 if heavy else 1.39)
 a.stumble=.375 if heavy or crit else .125
 if heavy or crit:
  a.windup=.0;a.dash=.0;a.charging=.0;a.strike_ready=false
  if a.cry>0.:
   a.cry=.0;a.stumble=.71;a.blink=.08;a.echo_cd=8.
   sound.fx("head",-14.,.81)
   note("已打断复读者的呼叫",1.45)
 sound.fx("hit"+str(randi_range(0,2)),-9. if heavy else -11.,randf_range(.93,1.02))
 if a.life<=0.:
  kills+=1;lethal=.28
  a.down=true;a.falling=.0001
  a.impulse*=1.55
  sound.at("drop",a.position,-8.,.78)
  if crit or randf()<.64:sound.at("grunt"+str(randi_range(0,3)),a.position,-8.,.74)
  if kills%6==0:bag[0]=mini(96,bag[0]+6)
 elif a.noise_clock<=0:
  sound.at("grunt"+str(randi_range(0,3)),a.position,-8.,1.03)
  a.noise_clock=.6
func melee():
 if shove_cd>0 or playmode=="photo" or use_input:return
 shove_cd=.7;melee_progress=.38
 gun.shove=.35
 if lap.active:lap.slam(self)
 if coda.running:coda.slam(self)
 sound.fx("swish",-8.)
 var d=-camera.global_basis.z
 var count=0
 for a in foes:
  if a.down:continue
  var diff=a.chest_point()-camera.position
  if diff.length()<2.5 and diff.normalized().dot(d)>.42 and world.clear_view(camera.position,a.chest_point()):
   strike(a,46.,false,a.chest_point(),d,true)
   count+=1
   if count>=3:break
func throw_lure():
 if playmode=="photo":return
 if lure_timer>0.:
  note("已有一枚信标正在播放",1.2);return
 if throwable<=0:
  note("信标已用完　寻找绿色补给箱");return
 var d=-camera.global_basis.z
 var depth=world.ray_depth(camera.position,d,15.)
 var flat=Vector2(d.x,d.z).normalized()
 var p=world.safe_pos(Vector2(position3.x,position3.z)+flat*maxf(2.3,depth-.61))
 lure_start=camera.position+camera.global_basis*Vector3(-.19,-.17,-.31)
 lure_land=world.world_point(p,.092)
 lure_pos=lure_start
 lure_elapsed=.0
 lure_flight=clampf(.26+lure_start.distance_to(lure_land)*.045,.31,.91)
 lure_timer=8.+lure_flight;lure_next=.0;throwable-=1
 lure_clip="he3" if people==1 else "she3" if people>=2 else "echo_intro"
 sound.fx("swish",-8.);note("录音信标已启动　8 秒")
func sound_alert(desc:String,origin:Vector3,duration=1.4):
 screen_alert=desc
 alert_source=origin
 alert_time=duration
func noise(p:Vector3,r:float,intensity:float):
 if playmode=="wind" and p==position3:
  r*=1.-coda.power*.63;intensity*=1.-coda.power*.69
 loud=maxf(loud,intensity)
 for a in foes:
  if a.down:continue
  var dst=a.position.distance_to(p)
  if dst<r:
   a.target=p;a.investigation=6.6
   if p==position3 and dst<r*.63:a.anger=maxf(a.anger,4.5)
func take_hit(amount,pt):
 if hurt_timer>0. or guard>0. or state!="play" or playmode=="photo":return
 var harm=amount*[.62,1.,1.35][difficulty]
 health=maxf(0.,health-harm);damage_in+=harm
 hurt_timer=.74;ouch=1.;regen=6.25;pitch_bump=.37*options.shake
 var local=camera.global_transform.affine_inverse()*pt
 hurt_dir=atan2(local.x,-local.z)
 recoil_side=signf(local.x)
 sound.fx("claw",-6.3)
 if health<39. and warnings<=.0:
  warnings=35.
  if playmode!="winter" and not sound.speech.playing and sound.queue.is_empty():sound.speak("control12")
 if health<=0.:on_death()
func on_death():pass

func spawn_enemy(kind,point:Vector2,alert=false):
 var a=Husk.new()
 add_child(a)
 a.build(models,kind,randf())
 if world.site==4:
  for piece in a.mesh_parts.values():piece.layers=9
 var q=world.safe_pos(point)
 a.position=world.world_point(q)
 var v=position3-a.position
 a.rotation.y=atan2(-v.x,-v.z)
 a.anger=11. if alert else .0
 a.investigation=8. if alert else .0
 a.target=position3 if alert else a.position
 a.noise_clock=randf_range(.1,4.7)
 a.strafe_side=randf_range(-1.,1.)
 a.step_sound=randf_range(.08,.41)
 a.sense_clock=randf_range(0.,.25)
 a.charge_cd=randf_range(1.,3.4)
 a.echo_cd=randf_range(1.,3.)
 a.speed*=[.83,1.,1.19][difficulty]
 a.life*=[.88,1.,1.09][difficulty]
 a.attack_cd=1.
 foes.append(a)
 return a
func path_direction(a,goal:Vector2,dt:float)->Vector2:
 var p=Vector2(a.position.x,a.position.z)
 a.nav_delay-=dt
 if a.nav_delay<=.0:
  a.nav_delay=randf_range(.22,.56)
  if world.traversable(p,goal):
   a.nav_path=PackedVector2Array()
   a.nav_index=0
  elif a.last_goal.distance_to(goal)>1.4 or a.nav_path.is_empty() or a.stuck_time>.39:
   a.nav_path=world.route(p,goal)
   a.nav_index=0
   a.last_goal=goal
 if not a.nav_path.is_empty():
  while a.nav_index<a.nav_path.size() and p.distance_to(a.nav_path[a.nav_index])<.42:
   a.nav_index+=1
  if a.nav_index<a.nav_path.size():
   var last=mini(a.nav_index+6,a.nav_path.size()-1)
   if last>a.nav_index and world.traversable(p,a.nav_path[last]):a.nav_index=last
   return p.direction_to(a.nav_path[a.nav_index])
  a.nav_path=PackedVector2Array()
 return p.direction_to(goal)
func minds(dt):
 var active=0
 var closest=999.
 var now_enemy=null
 var pressure=0.
 for i in range(foes.size()-1,-1,-1):
  var a=foes[i]
  if a.down:
   a.falling+=dt
   a.position=world.slide(a.position,a.impulse*dt)
   a.impulse*=exp(-dt*9.)
   a.animate(dt,0.)
   if a.falling>2.1:
    foes.remove_at(i);a.queue_free()
   continue
  active+=1
  a.born+=dt
  a.stumble=maxf(0.,a.stumble-dt)
  a.strike=maxf(0.,a.strike-dt*2.7)
  a.step_sound-=dt;a.echo_mark-=dt
  a.attack_cd-=dt;a.charge_cd-=dt;a.echo_cd-=dt;a.noise_clock-=dt;a.sense_clock-=dt
  a.anger=maxf(.0,a.anger-dt*(1.+coda.power*2.74 if playmode=="wind" else 1.));a.investigation=maxf(.0,a.investigation-dt)
  var vec=position3-a.position;vec.y=0.
  var distance=vec.length()
  if distance<closest:
   closest=distance;now_enemy=a
  if a.sense_clock<=0:
   a.sense_clock=randf_range(.16,.33)
   a.saw_player=distance<(21.-coda.power*10. if playmode=="wind" else 21.) and world.clear_view(a.aim_point(),camera.position)
   if a.saw_player or distance<3.95:
    a.anger=maxf(a.anger,4.2);a.target=position3
  var is_lured=lure_timer>0. and lure_elapsed>=lure_flight and a.position.distance_to(lure_land)<34. and distance>1.43
  var hunt=a.anger>0. or a.investigation>0.
  var dst=a.target
  if a.anger>0.:dst=position3
  if is_lured:dst=lure_land;hunt=true
  if hunt:pressure=maxf(pressure,clampf((27.-distance)/22.,.0,1.))
  if a.noise_clock<=0 and distance<28.:
   a.noise_clock=randf_range(3.7,8.7)
   sound.at("growl"+str(randi_range(0,3)),a.chest_point(),-7. if hunt else -12.,[.97,1.28,.78][a.category]*randf_range(.86,1.13))
  var move=Vector3.ZERO
  var attack_range=1.44 if a.category!=2 else 1.68
  if a.strike_ready and a.strike<=.73:
   a.strike_ready=false
   if distance<attack_range+.37 and not is_lured and world.clear_view(a.chest_point(),camera.position):
    take_hit([14.,12.,21.][a.category],a.position)
   else:sound.at("swish",a.chest_point(),-11.)
  if not hunt or dummies:
   a.rotation.y+=dt*.21*sin(elapsed*.78+i)
  elif a.stumble>0.:
   pass
  elif a.windup>0.:
   a.windup+=dt*(2.48 if a.category!=1 else 3.32)
   if a.windup>=1.:
    a.windup=0.;a.strike=1.;a.attack_cd=1.12 if a.category!=2 else 1.45
    a.strike_ready=true
  elif a.cry>0.:
   a.cry-=dt*.763
   if a.cry<=0.:
    a.blink=1.
    a.echo_mark=2.25
    sound.at("echo",a.chest_point(),-3.5,randf_range(.81,.91))
    echo_cooldown=8.8
    sound_alert("复读者　·　重复的呼叫",a.chest_point(),2.16)
    for o in foes:
     if not o.down and o.position.distance_to(a.position)<25.:
      o.anger=maxf(o.anger,10.)
      if o.category==1:o.charge_cd=minf(o.charge_cd,.58)
    if not echo_warning:
     echo_warning=true
     sound.speak("control5")
  elif a.charging>0.:
   a.charging-=dt
   if a.charging<=0.:
    a.dash=.68;a.charge_cd=5.
    a.mortis=vec.normalized()
  elif a.dash>0.:
   move=a.mortis*7.5
   a.dash-=dt
   if distance<1.32 and not is_lured:
    a.dash=0.
    a.windup=.4
   elif a.dash<=0:a.stumble=.53
  elif distance<attack_range and a.attack_cd<=0. and not is_lured and world.clear_view(a.chest_point(),camera.position):
   a.windup=.055
   sound.at("grunt"+str(randi_range(0,3)),a.chest_point(),-7.,1.08)
  elif a.category==1 and distance<8.6 and distance>3. and a.charge_cd<=.0 and a.saw_player and not is_lured:
   a.charging=.61
   sound_alert("骤跑者　·　准备突进",a.chest_point(),1.08)
   sound.at("growl2",a.chest_point(),-4.,1.55)
  elif a.category==2 and distance<21. and a.echo_cd<=.0 and not is_lured and echo_cooldown<=.0:
   a.echo_cd=12.5;a.cry=1.;echo_cooldown=2.5
   sound.at("breath",a.chest_point(),-6.,.75)
   sound_alert("复读者　·　蓄声中",a.chest_point(),1.33)
  else:
   var fun=Vector2(dst.x,dst.z)
   var here=Vector2(a.position.x,a.position.z)
   if here.distance_to(fun)>(1.0 if not is_lured else .61):
    if a.saw_player and a.anger>0. and not is_lured and distance>3.9 and distance<16.:
     var flank=fun+here.direction_to(fun).orthogonal()*a.strafe_side*minf((distance-3.8)*.43,2.6)
     if world.available(flank):fun=flank
    var v=path_direction(a,fun,dt)
    move=Vector3(v.x,0.,v.y)*a.speed
    if distance>21. and a.anger>0:move*=1.2
    if a.strike>.0:move*=.38
  var aim_vec=move if move.length_squared()>.03 and distance>2.6 else vec
  if hunt and aim_vec.length_squared()>.01:
   a.rotation.y=lerp_angle(a.rotation.y,atan2(-aim_vec.x,-aim_vec.z),1.-exp(-dt*10.))
  for other in foes:
   if other==a or other.down:continue
   var gap=a.position-other.position
   gap.y=0.
   var r=gap.length_squared()
   if r<.84 and r>.00001:
    move+=gap.normalized()*(.92-sqrt(r))*4.5
  if distance<.87 and distance>.01:move-=vec.normalized()*(.87-distance)*8.
  var before=a.position
  a.position=world.slide(a.position,(move+a.impulse)*dt)
  a.impulse*=exp(-dt*8.)
  if before.distance_to(a.position)<dt*.22 and move.length_squared()>.8:
   a.stuck_time+=dt
   if a.stuck_time>.53:
    a.nav_delay=.0
    a.position=world.slide(a.position,move.rotated(Vector3.UP,a.fall_side*1.46).normalized()*.173)
    if a.stuck_time>2.2:
     a.nav_path=PackedVector2Array();a.stuck_time=0.
  else:a.stuck_time=0.
  var travel=before.distance_to(a.position)/maxf(.001,dt)
  a.animate(dt,travel)
  if a.step_sound<=0. and travel>.83 and distance<13. and pace_audio<0.:
   a.step_sound=[.493,.296,.545][a.category]*randf_range(.91,1.11)
   pace_audio=.12
   sound.at("drag" if a.category==0 else "step"+str(randi_range(0,2)),a.position,-13.7,[.87,1.04,.68][a.category])
   if distance<7.5 and alert_time<=.0 and camera.is_position_behind(a.position):
    sound_alert("身后有脚步",a.position,.97)
 nearest=closest;nearest_foe=now_enemy;enemies_active=active
 if now_enemy:
  var off=camera.global_transform.affine_inverse()*now_enemy.position
  threat_dir=atan2(off.x,-off.z)
 combat=pressure
func tick_fps(dt):
 elapsed+=dt;active_time+=dt
 for i in range(pending_sounds.size()-1,-1,-1):
  var s=pending_sounds[i]
  s[0]-=dt
  if s[0]<=0.:
   sound.fx(s[1],s[2],s[3]);pending_sounds.remove_at(i)
 note_time-=dt;alert_time-=dt;echo_cooldown-=dt;pace_audio-=dt;aim_slack-=dt
 last_hit=maxf(0.,last_hit-dt);headshot=maxf(0.,headshot-dt);lethal=maxf(0.,lethal-dt)
 shot_flash=maxf(0.,shot_flash-dt);heal_fx=maxf(0.,heal_fx-dt)
 loud=maxf(0.,loud-dt*.39)
 regen-=dt;warnings-=dt;guard-=dt;hurt_timer-=dt;ouch=maxf(.0,ouch-dt*1.67)
 shove_cd-=dt;melee_progress=maxf(0.,melee_progress-dt)
 if regen<=0 and health<([70.,36.,19.][difficulty]):health+=dt*3.8
 if health<32.:
  thump_delay-=dt
  if thump_delay<=0.:thump_delay=.82;sound.fx("pulse",-15.)
 motion(dt)
 gun_tick(dt)
 if playmode!="photo":
  minds(dt)
  storm_timer-=dt
  if storm_timer<0. and world.effects:
   storm_timer=randf_range(31.,55.)
   if options.flash:bolt_flash=.29
   later(1.07,"thunder",-15.,randf_range(.79,1.12))
  bolt_flash=maxf(0.,bolt_flash-dt)
  world.lightning(.77 if bolt_flash>.235 or (bolt_flash<.098 and bolt_flash>.029) else .0,dt)
 if lure_timer>0.:
  lure_timer=maxf(.0,lure_timer-dt);lure_elapsed+=dt
  var t=clampf(lure_elapsed/lure_flight,0.,1.)
  lure_pos=lure_start.lerp(lure_land,t)+Vector3.UP*9.32*lure_flight*lure_flight*t*(1.-t)
  if t>=1.:
   if lure_clip!="":
    sound.at("drop",lure_land,-13.)
    sound.at(lure_clip,lure_land,-7.,1.02)
    lure_clip=""
   lure_next-=dt
   if lure_next<=0.:
    lure_next=.94
    sound.at("beacon",lure_pos,-5.)
    noise(lure_pos,36.,.08)
    for i in 14:vfx.fleck(lure_pos,Vector3(cos(i*.449),.3,sin(i*.449)),Color("67ffdc"),.048,.7,.2)
  vfx.beacon(lure_pos,lure_elapsed,t<1.)
 else:vfx.beacon_mesh.visible=false
 vfx.tick(dt)
