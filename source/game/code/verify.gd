extends Node
# Reproducible, no-input regression player. Does not modify player saves.
var game
var args
var route=PackedVector2Array()
var current_index=0
var ordinary=false
var reaction=0.
var lock_id=0
var attended=.0
var aim_at_head=false
var pulse=.0
var target=Vector2.INF
var prior_state=""
var timer=.0
var elapsed=0.
var fail=0
var passed=0
var loops=0
var rescues=3
var attempts=0
var stall=0.
var prior=Vector2.INF
var stamp=""
var run_type=""
var moment=.0
var frame_id=0
var startat=0
var bench_frames=PackedFloat64Array()
var fps_data=[]
var damage_count=0
var local_report={}
var run_ready=false
var log_epoch=0.
var best_phase=-1
var photos=[]
var stopping=false
var debug=args
var exporting=false
var slow_mo=1.
var aim_drift=0.
var log_tick=0.
var last_log_stage=""
var stepcount=0
var shots_due=0.
var last_pos=Vector2.INF
var pos_clock=0.
var manual=false
var codes=[]
func prepare(g,arguments):
 game=g;args=arguments
 seed(777657)
 for a in args:
  if a.begins_with("--seed="):seed(a.trim_prefix("--seed=").to_int())
 if args.has("--languages"):
  await tune_tests()
 elif args.has("--hands"):
  await input_pipeline()
 elif args.has("--line"):
  await line_test()
 elif args.has("--sequence"):
  await sequence()
 elif args.has("--walkthrough"):
  run_type="story"
  ordinary=args.has("--ordinary")
  rescues=1 if args.has("--short") else 2 if args.has("--two") else 3
  g.difficulty=0 if args.has("--easy") else 2 if args.has("--hard") else 1
  g.begin("wind" if args.has("--wind") else "finale" if args.has("--finale") else "relay" if args.has("--radio") else "story")
  while g.state=="loading":await get_tree().process_frame
  run_ready=true
  if DisplayServer.get_name()=="headless":
   manual=true
   for i in 20400:
    if stopping:break
    play(1./45.)
    if i%128==0:await get_tree().process_frame
   if not stopping:done("TIMEOUT")
 elif args.has("--tour"):
  var stage_reel=load("res://code/reel.gd").new()
  add_child(stage_reel)
  await stage_reel.start(g,self,args)
 elif args.has("--details"):
  await test_details()
 elif args.has("--books"):
  await book_check()
 elif args.has("--waves"):
  await test_waves()
 elif args.has("--cards"):
  await render_cards()
 elif args.has("--lap"):
  await run_lap()
 elif args.has("--shots"):
  await action_qa()
 elif args.has("--stadium"):
  await stadium_qa()
 elif args.has("--bridge"):
  await bridge_qa()
 elif args.has("--wide"):
  await test_open()
 elif args.has("--coda"):
  await late_tests()
 elif args.has("--stills"):
  await four_stills()
 elif args.has("--hours"):
  await hours_qa()
 elif args.has("--roam"):
  await ground_qa()
 elif args.has("--gallery"):
  await gallery()
 elif args.has("--model-qa"):
  await lineup()
 elif args.has("--checks"):
  await test_suite()
 elif args.has("--soak"):
  start_soak()
 else:
  await survey()
func survey():
 var g=game
 await snap("menu")
 g.execute("archive")
 await snap("emptyfile")
 for name in ["control0","he1","she2"]:g.archive.receive(g,name)
 g.archive.choose(g,0)
 await snap("archive")
 key(KEY_SPACE)
 check(g.archive.paused,"pause tape")
 key(KEY_SPACE);key(KEY_4)
 check(not g.archive.paused and not g.sound.speech.playing and g.archive.slot==12,"tape page change")
 key(KEY_ESCAPE)
 check(g.state=="menu" and g.archive.count(g)==3,"return from archive")
 g.execute("settings");await snap("settings")
 g.execute("keys");await snap("bindings");g.execute("back")
 g.execute("back");g.execute("help");await snap("help")
 g.execute("back");g.execute("credits");await snap("credits")
 g.execute("back");g.execute("new")
 for i in 97:g.run(.016667)
 await snap("playing")
 g.mappressed=true;await snap("map");g.mappressed=false
 g.pause_game();await snap("pause")
 g.unpause()
 g.position3=g.world.world_point(Vector2(0,-59.2));g.pitch=-.49
 g.camera_height=g.position3.y+1.67
 for i in 15:g.run(.016667)
 g.use_input=true
 for i in 16:g.run(.016667)
 await snap("using")
 g.use_input=false
 g.take_hit(9999.,g.position3);await snap("lost")
 check(g.state=="dead","loss menu visible")
 done("SCREENS" if fail==0 else "FAILURE")
func snap(label):
 for i in 10:await get_tree().process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(OS.get_environment("W")+"/previews/screen_"+label+".png")
 print("CAPTURE ",label)
func done(result):
 if stopping:return
 stopping=true
 var g=game
 print("RESULT ",result," people=",g.people," kills=",g.kills," shots=",g.shots," t=",snapped(g.elapsed,.1)," life=",snapped(g.health,.1)," retries=",attempts," damage=",roundi(g.damage_in)," precision=",snapped(100.*g.hits/maxi(1,g.shots),.1))
 g.shutdown()
func goal():
 var g=game
 if g.playmode=="line":return g.lastbus.goal
 if g.coda.is_late(g.playmode):return g.coda.destination(g)
 if g.playmode=="relay":return g.relay.destination(g)
 if g.uploaded:return g.world.door_pos
 if g.people>=rescues or g.evacuating:return g.world.exit_pos
 return g.marker()
func plan(p,pt):
 var g=game
 if g.playmode=="line":
  g.lastbus.scan(g,p)
  route=g.lastbus.trace.slice(0,60);current_index=0;target=pt
  return
 var sp=g.world.safe_pos(pt+Vector2(0,1.51))
 if g.uploaded:sp=g.world.safe_pos(pt+Vector2(0,-1.64))
 route=g.world.route(p,sp)
 current_index=0;target=pt
func frame(dt):
 if not run_ready or manual or stopping:return
 if run_type=="soak":soak(dt)
 else:play(dt)
func play(dt):
 var g=game
 if g.state=="dead":
  attempts+=1
  if attempts>=4:done("DEFEAT");return
  print("Retry at ",str(g.position3)," time=",g.elapsed," deaths=",attempts)
  g.begin(g.playmode,not g.active_save().is_empty())
  target=Vector2.INF;stall=0.
 if g.state=="ending" and g.playmode!="line" and g.end_timer>g.ROLL_WAIT+.12 and not g.player_ack:g.execute("ack")
 if g.state=="victory":
  done("CLEAR" if g.people==rescues else "WRONG ENDING")
  return
 if g.state!="play":g.run(dt);return
 var p=Vector2(g.position3.x,g.position3.z)
 var q=goal()
 if q!=target or stall>.8 or (g.playmode=="line" and current_index>19):
  plan(p,q)
  if q!=target:stamp=""
  stall=.0
  if g.playmode!="line":print("Navigation ",q," route=",route.size()," p=",p," life=",roundi(g.health)," e=",roundi(g.elapsed))
 var dir=Vector2.ZERO
 if g.evacuating:
  if p.distance_to(q)>10.:dir=p.direction_to(q)
 elif p.distance_to(q)>2.16:
  while current_index<route.size() and p.distance_to(route[current_index])<.37:current_index+=1
  if current_index<route.size():
   var ahead=mini(current_index+5,route.size()-1)
   if g.world.traversable(p,route[ahead]):current_index=ahead
   dir=p.direction_to(route[current_index])
  else:dir=p.direction_to(q)
 if dir.length()>.2 and p.distance_to(prior)<dt*.115:stall+=dt
 elif dir.length()>.2:stall=0.
 prior=p
 var nearest=null
 var dist=99.
 for a in g.foes:
  if a.down:continue
  var d=g.position3.distance_to(a.position)
  if d>27. or d>=dist:continue
  if g.world.clear_view(g.camera.position,a.aim_point()):
   nearest=a;dist=d
 var aiming=p.distance_to(q)<2.37 and not g.evacuating
 var call=aiming and (g.held_for<4. or dist>10. or g.freq>0. or g.lure_timer>0.)
 if g.playmode=="relay" and g.people<3 and not g.relay.decoded:call=false
 if g.playmode=="line" and not g.lastbus.charged:call=false
 if g.playmode=="wind" and g.people<3 and not g.coda.going() and g.freq<=.0:call=false
 if g.playmode=="finale" and g.coda.part!=0:call=false
 if ordinary:
  if g.elapsed<3.8:dir=Vector2.ZERO
  reaction-=dt;pulse+=dt
  if nearest and dist>16.:nearest=null
  if nearest and nearest.get_instance_id()!=lock_id:
   lock_id=nearest.get_instance_id()
   aim_at_head=randf()<.19
   reaction=randf_range(.19,.51)
   attended=.0
  else:attended+=dt
  if nearest and dist<15. and not aiming and randf()>.13:dir*=.15
  if aiming and dist<4. and g.health<42. and g.freq<4.:call=false
 var facing=g.world.world_point(q,1.14)-g.camera.position
 if dir.length()>.1:facing=Vector3(dir.x,.016,dir.y)
 if nearest and not call:facing=nearest.aim_point()-g.camera.position
 if facing.length_squared()>.00001:
  var aimyaw=atan2(-facing.x,-facing.z)
  if not ordinary:
   g.yaw=lerp_angle(g.yaw,aimyaw,minf(1.,dt*13.))
   g.pitch=lerp(g.pitch,asin(clampf(facing.normalized().y,-1.,1.)),minf(1.,dt*15.))
  elif reaction<=0.:
   if nearest and not call and not aim_at_head:facing=nearest.chest_point()-g.camera.position
   aimyaw=atan2(-facing.x,-facing.z)
   var lean=cos(13.*pulse)*.017+sin(4.5*pulse)*.014
   var offset=sin(17.77*pulse)*.019+cos(6.7*pulse)*.019
   g.yaw=rotate_toward(g.yaw,aimyaw+lean,dt*2.45)
   g.pitch=move_toward(g.pitch,asin(clampf(facing.normalized().y,-1.,1.))+offset,dt*1.79)
 g.wish=dir.rotated(g.yaw)
 g.sprint_input=g.playmode=="line" and dist>17. and p.distance_to(q)>5.
 g.shoot_input=false
 g.use_input=call
 g.aim_input=nearest!=null and not call and dist>6.5
 if aiming and g.held_for>4. and g.throwable>0 and g.lure_timer<=.0 and dist<17.:
  g.throw_lure()
 if not call:
  if g.mag[g.gun_id]==0 and g.bag[g.gun_id]==0:
   for weapon in g.mag.size():
    if g.mag[weapon]+g.bag[weapon]>0:
     g.select_weapon(weapon);break
  if dist<=1.65 and (not ordinary or reaction<-.25):g.melee()
  if ordinary and nearest and dist<5. and g.gun_id==0 and g.mag[1]>0:g.select_weapon(1)
  if ordinary and g.gun_id==1 and g.mag[1]==0 and g.bag[0]>0:g.select_weapon(0)
  if nearest and (not ordinary or reaction<=0.) and (-g.camera.global_basis.z).dot(facing.normalized())>(.9966 if ordinary else .9999) and (g.ready_timer<=.03 or g.mag[g.gun_id]==0):g.shoot_input=true
  if dist>32. and g.mag[g.gun_id]<7 and g.gun_id==0 and g.reload_dt<0 and not aiming:g.begin_reload()
 if g.playmode=="finale" and g.coda.part==2 and dist>4.:
  var idx=1 if g.coda.broken[0] else 0
  var face=g.coda.cores[idx].global_position-g.camera.position
  var vect=face.normalized()
  g.yaw=rotate_toward(g.yaw,atan2(-face.x,-face.z),dt*2.75)
  g.pitch=move_toward(g.pitch,asin(vect.y),dt*1.81)
  g.shoot_input=(-g.camera.global_basis.z).dot(vect)>.999
  if face.length()<2.7:g.melee()
  else:g.wish=Vector2.ZERO
 if g.freq>0. and g.freq<.07:print("Using ",g.current_item,"  ",g.hint)
 if g.playmode!="line" and g.quest!=last_log_stage and not g.evacuating:print("TASK ",g.quest);last_log_stage=g.quest
 log_tick-=dt
 if log_tick<=0.:
  print("tick ",roundi(g.elapsed)," pos ",p.snapped(Vector2.ONE)," supply ",g.mag," ",g.bag," kil ",g.kills," contact ",g.people," life ",roundi(g.health)," tx ",roundi(g.tx))
  log_tick=10.
 g.run(dt)
# Real time in-engine benchmark. All modes deliberately bypass the real profile.
var course=[Vector2(1,-52),Vector2(-25,-34),Vector2(-22,13),Vector2(-24,40),Vector2(1,61),Vector2(25,54),Vector2(23,14),Vector2(15,-16),Vector2(-4,-23)]
var course_at=0
var warm=4.
var tick_usec=0
var target_duration=1200.
var report_tick=.0
var report_start=0
var report_active=0
var report_total=0
var peak_mem=0.
var peak_draws=0
var peak_tris=0
var longest=0.
var stutter=""
var target_switch=0.
var next_lure=9.
var total_time=0.
var cpu_peak=0
var cpu_sum=0
var fires=0
var next_blip=0.
func start_soak():
 var g=game
 run_type="soak"
 if args.has("--fast"):target_duration=28.
 if args.has("--minute"):target_duration=62.
 if args.has("--economy"):g.options.quality=0
 if args.has("--fine"):g.options.quality=2
 if args.has("--cross"):
  g.execute("district_6")
  while g.state=="loading":await get_tree().process_frame
  g.wave_delay=3200.;g.initial_tips=.0
  course=[Vector2(-102.,96.),Vector2(-98.,78.),Vector2(-99.,107.),Vector2(-97.,139.),Vector2(-94.,164.),Vector2(-97.,132.)]
  for j in course.size():course[j]=g.world.safe_pos(course[j])
 elif args.has("--foyer"):
  g.begin("survival",false,4)
  g.wave_delay=3200.
  course=[Vector2(.0,-16.),Vector2(-7.,-28.2),Vector2(6.,-19.),Vector2(-1.,-8.),Vector2(.0,6.),Vector2(16.5,16.7),Vector2(21.,27.),Vector2(14.6,16.4),Vector2(-5.,15.)]
 elif args.has("--arch"):
  g.begin("survival",false,1)
  g.wave_delay=3200.
  course=[Vector2(.0,3.),Vector2(1.,-29.),Vector2(.0,-46.),Vector2(-1.,-1.),Vector2(1.,39.)]
 elif args.has("--track"):
  g.begin("survival",false,2)
  g.wave_delay=3200.
  course=[Vector2(-41.,-23.),Vector2(-16.,-54.),Vector2(36.,-40.),Vector2(28.,11.),Vector2(.0,64.),Vector2(-35.,43.)]
 else:g.begin("story")
 if args.has("--unsync"):DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 if args.has("--single"):get_viewport().msaa_3d=Viewport.MSAA_DISABLED
 if args.has("--nofog"):g.world.env.glow_enabled=false
 if args.has("--clear"):g.world.visible=false
 if args.has("--noglass"):g.get_child(g.get_child_count()-2).visible=false
 g.options.fps=true
 g.initial_tips=.0
 for i in (12-g.foes.size()):g.spawn_enemy((i+1)%3,g.random_spawn(),true)
 for a in g.foes:a.anger=12345.
 print("BENCH time=",target_duration," site=",g.world.site," size=",get_window().size," screen=",DisplayServer.screen_get_size()," available=",DisplayServer.screen_get_usable_rect()," scale=",get_viewport().scaling_3d_scale," quality=",g.options.quality," start=",Time.get_datetime_string_from_system(true))
 run_ready=true
func metrics(vals):
 if vals.size()==0:return "empty"
 var t=0.
 var tail=0.
 var missed=0
 var count=maxi(1,ceili(vals.size()*.01))
 vals.sort()
 for i in vals.size():
  t+=vals[i]
  if vals[i]>.05:missed+=1
  if i>=vals.size()-count:tail+=vals[i]
 return "frames=%d avg=%.2f low1=%.2f p99=%.1fms over50=%d"%[vals.size(),vals.size()/t,count/tail,vals[vals.size()-count]*1000.,missed]
func soak(dt):
 var g=game
 var tick=Time.get_ticks_usec()
 if tick_usec>0:
  var rt=float(tick-tick_usec)*.000001
  if warm>.0:warm-=rt
  else:
   bench_frames.append(rt)
   total_time+=rt
   report_active+=g.enemies_active
   report_total+=1
   if rt>longest:
    longest=rt
    stutter="t=%.1f, x=%.2f z=%.2f, gun=%d, contacts=%d"%[total_time,g.position3.x,g.position3.z,g.gun_id,g.enemies_active]
   if total_time>=next_blip:
    next_blip+=.75
    peak_mem=maxf(peak_mem,float(OS.get_static_memory_usage())/1048576.)
    peak_draws=maxi(peak_draws,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
    peak_tris=maxi(peak_tris,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
   if (total_time-report_tick>30. and target_duration-total_time>1.) or total_time>target_duration:
    var summary=metrics(bench_frames.slice(report_start))
    print("PERF %.1fs "%total_time,summary,"  kills=",g.kills," engine_mem=",snappedf(peak_mem,.1)," MiB")
    report_start=bench_frames.size()
    report_tick=total_time
   if total_time>target_duration:
    print("BENCH_END ",metrics(bench_frames.duplicate())," live=%.3f ms_worst=%.2f "%[float(report_active)/report_total,longest*1000.],stutter," peak_draws=",peak_draws," peak_primitives=",peak_tris," sys=",Time.get_datetime_string_from_system(true))
    print("ACTORS peak ",cpu_peak*.001,"ms, mean ",float(cpu_sum)*.001/maxi(1,report_total)," ms, last memory: ",OS.get_static_memory_usage())
    done("SOAK")
    return
 tick_usec=tick
 var p=Vector2(g.position3.x,g.position3.z)
 var dest=course[course_at]
 if p.distance_to(dest)<1.85 or stall>1.:
  course_at=(course_at+1)%course.size()
  target=Vector2.INF;stall=0.
  dest=course[course_at]
 if target!=dest:
  route=g.world.route(p,dest)
  current_index=0;target=dest;pos_clock=0.
 while current_index<route.size() and p.distance_to(route[current_index])<.47:current_index+=1
 var dir=p.direction_to(dest)
 if current_index<route.size():
  var lead=mini(current_index+5,route.size()-1)
  if g.world.traversable(p,route[lead]):current_index=lead
  dir=p.direction_to(route[current_index])
 pos_clock+=dt
 if p.distance_to(prior)<dt*.165 or pos_clock>18.:stall+=dt
 else:stall=.0
 prior=p
 var nearest=null
 var shortest=500.
 var actors=0
 for a in g.foes:
  if a.down:continue
  actors+=1
  a.anger=40.
  var dist=g.position3.distance_to(a.position)
  if dist>44.:
   a.position=g.world.world_point(g.random_spawn())
   a.nav_path=PackedVector2Array()
  elif dist<shortest and g.world.clear_view(g.camera.position,a.chest_point()):
   shortest=dist;nearest=a
 while actors<12:
  g.spawn_enemy(randi_range(0,2),g.random_spawn(),true)
  actors+=1
 var aim=Vector3(dir.x,.01,dir.y)
 if nearest!=null and fmod(g.elapsed,6.8)<5.35:aim=nearest.chest_point()-g.camera.position
 g.yaw=lerp_angle(g.yaw,atan2(-aim.x,-aim.z),minf(1.,dt*7.5))
 g.pitch=lerpf(g.pitch,asin(clampf(aim.normalized().y,-1.,1.)),minf(1.,dt*8.))
 g.wish=dir.rotated(g.yaw)
 g.aim_input=shortest>8. and fmod(g.elapsed,8.4)<2.4
 g.shoot_input=shortest<23. and (-g.camera.global_basis.z).dot(aim.normalized())>.993
 g.sprint_input=not g.shoot_input
 g.health=100.
 g.bag=[70,24,72]
 g.incoming=0
 if g.elapsed>next_lure:
  g.throwable=2;g.throw_lure();next_lure+=22.6
 if shortest<1.5 and fmod(g.elapsed,4.)<1.5:g.melee()
 target_switch-=dt
 if target_switch<=0.:
  target_switch=14.5;g.select_weapon((g.gun_id+1)%3)
 g.run(dt)
 var cpu_t=Time.get_ticks_usec()-tick
 if warm<=0.:
  cpu_peak=maxi(cpu_peak,cpu_t);cpu_sum+=cpu_t

func check(predicate,name):
 if predicate:passed+=1
 else:fail+=1
 print("PASS " if predicate else "FAIL ",name)
func key(k,pressed=true):
 var e=InputEventKey.new()
 e.pressed=pressed;e.physical_keycode=k;e.keycode=k
 game.handle(e)
func click(button,pressed=true,pos=Vector2(800,450)):
 var e=InputEventMouseButton.new()
 e.pressed=pressed;e.button_index=button;e.position=pos
 game.handle(e)
func advance(seconds):
 for i in ceili(seconds*60.):game.run(1./60.)
func transport(p):
 var g=game
 var safe=g.world.safe_pos(p)
 g.position3=g.world.world_point(safe)
 g.camera_height=g.position3.y+1.64
 g.velocity3=Vector3.ZERO;g.wish=Vector2.ZERO
 g.motion(.001)
func press_device(k,held):
 var e=InputEventKey.new()
 e.physical_keycode=k;e.keycode=k;e.pressed=held
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func device_check():
 var g=game
 var start=g.position3
 press_device(KEY_W,true);press_device(KEY_SHIFT,true)
 g.axes(.016);advance(.42)
 check(start.distance_to(g.position3)>1.68 and g.sprint,"physical W and shift move the player")
 press_device(KEY_SHIFT,false);press_device(KEY_W,false)
 g.axes(.016);advance(.4)
 check(g.wish==Vector2.ZERO and not g.sprint and g.player_speed<.05,"physical key release ends movement")
 var e=InputEventMouseMotion.new()
 e.screen_relative=Vector2(-66.,40.)
 g.delay_capture=.0
 var yaw0=g.yaw;var pitch0=g.pitch
 g.handle(e)
 check(g.yaw>yaw0+.05 and g.pitch<pitch0-.04,"relative motion rotates view")
 g.yaw=yaw0;g.pitch=pitch0;g.position3=start;g.motion(.01)
func relay_checks():
 var g=game
 g.dummies=true;g.home();g.execute("relay")
 var r=g.relay
 check(g.playmode=="relay" and g.world.is_bridge and g.world.signal_mats.size()==7,"load two radios per bridge group")
 var correct=r.correct(g)
 var ok_pt=r.receiver(g,correct)
 var wrong=r.receiver(g,1-correct)+Vector2(0,1.66)
 transport(wrong)
 g.use_input=true;advance(1.7)
 check(g.freq==.0 and g.people==0 and not r.decoded,"early guess rejected")
 g.use_input=false;advance(2.37)
 check(r.counts[correct]==3 and r.counts[1-correct]!=3 and r.decoded,"first sequence is legible without audio")
 g.use_input=true;advance(1.71);g.use_input=false;advance(.2)
 check(r.jam>4. and r.mistakes==1 and g.people==0 and g.incoming+g.enemies_active>3,"wrong response causes jamming and pursuers")
 transport(ok_pt+Vector2(0.,1.64));g.use_input=true;advance(2.)
 check(g.people==0 and g.freq==.0,"lockout during interference")
 g.use_input=false;advance(3.)
 g.use_input=true;advance(1.7);g.use_input=false;advance(.08)
 var pattern=r.pattern
 check(g.people==1 and r.valid(g,r.saved) and r.saved.mistakes==1,"first recording saved after error")
 g.home();r.saved={};g.read_profile()
 check(g.checkpoint.get("people")==1 and r.saved.get("people")==1,"chapter slots coexist after disk roundtrip")
 g.execute("relay")
 check(g.people==1 and g.world.is_bridge and r.mistakes==1 and r.pattern==pattern,"independent receiver restore")
 for attempt in 2:
  g.guard=.0;g.hurt_timer=.0;g.take_hit(555.,g.position3)
  check(g.state=="dead" and g.same_fail==attempt+1,"track consecutive relay failures")
  if attempt==0:g.execute("retry")
 g.execute("assist_retry")
 check(g.playmode=="relay" and g.help_active and g.hardcap==5 and g.people==1,"assisted retry limits the horde")
 for stage in [1,2]:
  var q=r.destination(g)
  transport(q+Vector2(.0,1.7))
  advance(4.2)
  g.use_input=true;advance(1.84);g.use_input=false;advance(.13)
  check(g.people==stage+1 and r.saved.get("people")==stage+1 and g.world.available(Vector2(g.position3.x,g.position3.z)),"restore and collect recording "+str(stage+1))
 g.pause_game();g.execute("restart")
 check(g.state=="confirm" and g.confirm_mode=="relay","restart asks about correct slot")
 g.execute("cancel");g.execute("retry")
 check(g.people==3 and g.world.available(Vector2(g.position3.x,g.position3.z)) and absf(g.yaw)>3.,"final bridge checkpoint faces return")
 transport(g.world.exit_pos+Vector2(.0,-1.7))
 g.use_input=true;advance(3.46);g.use_input=false
 check(g.state=="ending" and r.saved.is_empty() and g.profile.relay_cleared,"send recording from return terminal")
 advance(11.2)
 check(g.state=="victory" and g.checkpoint.get("people")==1 and not g.debrief_best,"relay ending preserves first chapter and separates assisted record")
 g.home()
func test_suite():
 var g=game
 g.qa_slot="user://unit_"+str(OS.get_process_id())+"_"+str(Time.get_ticks_usec())+".cfg"
 var slot=ProjectSettings.globalize_path(g.qa_slot)
 check(not FileAccess.file_exists(slot),"use isolated session")
 g.execute("settings")
 g.option("fov",1)
 g.execute("keys");g.execute("bind_"+str(KEY_C));key(KEY_J)
 check(g.bindings.keys[KEY_C]==KEY_J and g.bindings.keys[KEY_J]==KEY_C,"key conflict swaps without loss")
 g.execute("bind_"+str(KEY_Q));key(KEY_ESCAPE)
 check(g.bindings.listening==0 and g.state=="keys","cancel rebind")
 g.execute("back");g.execute("back")
 g.options.fov=76.
 g.bindings.reset();g.read_profile()
 check(g.bindings.keys[KEY_C]==KEY_J and g.options.fov==69. and not FileAccess.file_exists(slot+".tmp"),"settings and bindings reload after atomic write")
 g.execute("new")
 g.delay_capture=0.;g.dummies=true
 advance(.96)
 device_check()
 key(KEY_J);advance(.08)
 check(g.ads and g.shots==0,"reassigned key enters ADS")
 key(KEY_J,false);g.bindings.reset()
 click(MOUSE_BUTTON_LEFT);click(MOUSE_BUTTON_LEFT,false)
 advance(.04)
 check(g.mag[0]==11 and g.shots==1,"mouse down/up in one tick still fires")
 click(MOUSE_BUTTON_RIGHT);advance(.09);check(g.ads,"right click aim")
 click(MOUSE_BUTTON_RIGHT,false);advance(.09);check(not g.ads,"release aim")
 key(KEY_G);advance(.35)
 check(absf(absf(g.yaw)-PI)<.001,"quick turn through 180 degrees")
 key(KEY_R);advance(.72);check(g.reload_dt>0.,"pistol reload in progress")
 key(KEY_2);check(g.gun_id==1 and g.reload_dt<0. and g.mag[0]==11,"weapon change cancels reload")
 g.mag[1]=2;key(KEY_R);advance(.72)
 check(g.mag[1]==3 and g.reload_dt>=0.,"shotgun loads one shell at a time")
 key(KEY_J);advance(.12);key(KEY_J,false)
 check(g.mag[1]==2 and g.reload_dt<0.,"interrupt shell reload by firing")
 advance(.4)
 key(KEY_1);key(KEY_R);advance(1.64)
 check(g.mag[0]==12 and g.bag[0]==47,"reload accounting")
 key(KEY_M);check(g.mappressed,"toggle map")
 var before=g.shots
 click(MOUSE_BUTTON_LEFT);advance(.2);click(MOUSE_BUTTON_LEFT,false)
 key(KEY_ESCAPE);check(g.state=="play" and not g.mappressed and g.shots==before,"map input does not fire")
 key(KEY_TAB);check(g.mappressed,"hold tab");key(KEY_TAB,false);check(not g.mappressed,"release tab")
 key(KEY_F);check(g.torch.visible,"flashlight")
 key(KEY_SPACE);advance(.225);check(g.jump_y>.36,"jump");advance(.44);check(g.jump_y==.0,"land")
 key(KEY_Q);advance(.13);check(g.lure_timer>7. and g.throwable==0,"lure consumed once")
 key(KEY_ESCAPE);before=g.elapsed;advance(.5)
 check(g.state=="pause" and g.elapsed==before and g.sound.paused,"pause freezes mission and voice")
 g.execute("settings");key(KEY_ESCAPE);check(g.state=="pause","return to pause after options")
 key(KEY_ESCAPE);check(g.state=="play" and not g.sound.paused,"resume")
 g.yaw=.0;g.pitch=0.;g.motion(.01)
 g.bag=[0,0,0];g.mag=[0,0,0];g.ready_timer=0.
 var actor=g.spawn_enemy(0,Vector2(g.position3.x,g.position3.z-1.21),true)
 var life=actor.life
 key(KEY_J);advance(.05);key(KEY_J,false);key(KEY_V)
 check(g.mag[0]==0 and actor.life<life,"melee remains available out of ammo")
 var supply_ok=true
 for pt in g.world.supply_pos:
  var near=g.world.safe_pos(pt+Vector2(.0,1.24))
  var path=g.world.route(Vector2(.0,-22.),near)
  if near.distance_to(pt)>2.41 or path.is_empty():supply_ok=false;print("bad supply ",pt," ",near)
 check(supply_ok,"all supply crates reachable")
 transport(g.world.supply_pos[0]+Vector2(0.,1.31));g.use_input=true;advance(.65);g.use_input=false;advance(.1)
 check(g.used.has(0) and g.bag[0]==26 and g.bag[1]==8,"recover supplies")
 transport(Vector2(0,-59.27));g.use_input=true;advance(.85);g.use_input=false;advance(.1)
 check(not g.world.blocked(g.world.cell_pos.x,g.world.cell_pos.y),"battery does not leave hidden collision")
 check(g.battery and g.valid_progress(g.checkpoint) and not g.world.cell.visible,"cell checkpoint valid")
 transport(g.world.station_pos[0]+Vector2(0,1.45))
 g.use_input=true;advance(2.1);g.use_input=false;advance(.08)
 check(g.freq==0. and g.people==0,"cancelled call resets timer")
 g.use_input=true;advance(6.18);g.use_input=false;advance(.1)
 check(g.people==1 and g.checkpoint.get("people")==1,"six second call completes and saves")
 g.guard=0.;g.hurt_timer=.0;g.take_hit(501.,g.position3-Vector3.ONE)
 check(g.state=="dead","fatal damage")
 g.checkpoint={};g.read_profile()
 check(g.checkpoint.get("people")==1,"checkpoint on disk roundtrip")
 g.execute("retry")
 check(g.state=="play" and g.health>99. and g.people==1 and g.battery and g.used.has(0) and g.bag[0]>=32,"respawn state")
 g.execute("home");g.execute("new");check(g.state=="confirm","new story protects saved slot")
 g.execute("cancel");check(g.state=="menu" and g.checkpoint.get("people")==1,"cancel restart")
 g.execute("walk");g.execute("site_a");advance(.45)
 check(g.world.day and not g.gun.visible and g.foes.is_empty() and not g.world.props.visible,"photo removes enemies, equipment and fictional props")
 key(KEY_H);key(KEY_T);check(g.free_hide and not g.world.day,"photo switches light and visibility")
 g.execute("home");g.execute("arena");g.execute("site_a");g.dummies=false
 advance(4.65)
 check(g.wave==1 and g.playmode=="survival" and g.world.props.visible,"survival first wave starts")
 await get_tree().process_frame
 for i in 6600:
  if g.state!="play" or g.wave>3:break
  g.guard=5.
  var closest=null
  var distance=999.
  for a in g.foes:
   if a.down:continue
   var d=g.camera.position.distance_to(a.aim_point())
   if d<distance and g.world.clear_view(g.camera.position,a.aim_point()):distance=d;closest=a
  if closest and distance<21.:
   var aim=(closest.aim_point()-g.camera.position).normalized()
   g.yaw=atan2(-aim.x,-aim.z);g.pitch=asin(aim.y)
   g.shoot_input=true
  else:g.shoot_input=false
  g.run(1./45.)
  if i%240==0:await get_tree().process_frame
 check(g.wave>=4 and g.kills>=24 and g.profile.best>=3,"survive three waves without stuck enemies")
 g.guard=0.;g.hurt_timer=.0;g.take_hit(991.,g.position3)
 check(g.state=="dead" and g.profile.best>=3,"survival result persisted")
 g.execute("home");g.read_profile()
 check(g.checkpoint.get("people")==1,"other modes do not erase story")
 relay_checks()
 g.execute("resume_save");g.dummies=true
 transport(g.world.exit_pos+Vector2(0,-1.63));g.use_input=true;advance(1.9);g.use_input=false;advance(1.05)
 check(g.evacuating and g.in_zone and g.tx>1.,"partial extraction enabled")
 transport(Vector2(-24,61));before=g.tx;advance(.76)
 check(not g.in_zone and g.tx==before,"upload pauses outside ring")
 transport(Vector2(3,61));advance(.53)
 check(g.tx>before+.45,"upload resumes")
 g.tx=44.95;advance(.09)
 check(g.uploaded and not g.evacuating and g.checkpoint.uploaded,"uploaded checkpoint")
 g.execute("retry");check(g.uploaded and g.world.available(Vector2(g.position3.x,g.position3.z)),"uploaded restore spawn accessible")
 transport(g.world.door_pos+Vector2(0.,-1.66));g.use_input=true;advance(.96);g.use_input=false
 check(g.state=="ending" and g.checkpoint.is_empty(),"board and clear checkpoint")
 advance(5.1);check(g.state=="victory","partial victory debrief")
 firearm_checks()
 var bad=ConfigFile.new()
 bad.set_value("game","checkpoint",{"people":7,"bag":[0]})
 bad.set_value("game","options",{"quality":-123,"fov":178.,"invert":"wrong"})
 bad.set_value("game","keys",{"x":777})
 bad.save(g.qa_slot)
 g.read_profile()
 check(g.checkpoint.is_empty() and g.options.quality==0 and g.options.fov==87 and typeof(g.options.invert)==TYPE_BOOL,"damaged profile rejected safely")
 DirAccess.remove_absolute(slot)
 g.qa_slot=""
 check(not FileAccess.file_exists(slot),"clean isolated test save")
 print("CHECKS ",passed," passed, ",fail," failed")
 done("CHECKS" if fail==0 else "FAILURE")
func lineup():
 var g=game
 g.begin("photo");g.free_hide=true;g.intro_flash=0.
 g.world.set_day(false)
 g.gun.visible=false
 var actors=[]
 for kind in 3:
  var actor=g.spawn_enemy(kind,Vector2((kind-1)*1.18,-27.2),false)
  actor.rotation.y=PI
  actors.append(actor)
 g.camera.position=Vector3(0,1.58,-23.83)
 g.camera.fov=54.
 g.camera.rotation=Vector3(-.19,0.,0.)
 for i in 35:
  for a in actors:a.animate(.016,1.8)
 await snap("lineup")
 g.camera.position.z=-25.29
 g.camera.rotation.x=-.025
 await snap("closer")
 g.camera.position=Vector3(-1.17,1.54,-26.15)
 g.camera.rotation=Vector3(0,0,0)
 g.camera.fov=57
 await snap("portrait")
 g.torch.visible=true
 for a in actors:
  a.windup=.88
  a.animate(.05,.67)
 g.camera.position=Vector3(0,1.55,-24.84)
 g.camera.rotation.x=-.125
 await snap("torch")
 g.torch.visible=false
 for a in actors:
  a.windup=.0
  a.strike=.89
  a.animate(.05,1.)
 await snap("strike")
 g.camera.position=Vector3(0,1.61,-22.65)
 g.camera.rotation.x=-.08
 g.gun.visible=true
 for i in 2:
  g.gun.select(i)
  for j in 30:g.gun.update(.016,0.,false,false,-1.,false)
  await snap("gear"+str(i))
  for j in 15:g.gun.update(.016,0.,false,true,-1.,false)
  await snap("sight"+str(i))
 done("MODELS")

func test_open():
 var g=game
 var native=DisplayServer.get_name()!="headless"
 g.execute("arena");g.execute("site_open")
 if native:await snap("territory")
 for field in 9:
  key(KEY_1+field)
  while g.state=="loading":await get_tree().process_frame
  if g.world.site!=3:print("BAD SITE");done("FAILURE");return
  var anchor=g.world.spawn
  check(g.state=="play" and g.playmode=="survival" and g.world.available(anchor),"enter district "+str(field))
  check(g.world.supply_pos.size()>0,"available supplies")
  advance(1.45)
  if native and field in [2,4,6,8]:
   g.dummies=true
   for j in 3:
    var w=Vector3((j-1)*1.36,0,-5.53).rotated(Vector3.UP,g.yaw)+g.position3
    g.spawn_enemy(j,Vector2(w.x,w.z))
   advance(.56)
   await snap("wild"+str(field))
   if field==2:g.mappressed=true;await snap("wildatlas");g.mappressed=false
   g.dummies=false;g.execute("restart")
  var limit=2 if not args.has("--marathon") else 6
  var max_duration=365. if limit==6 else 143.
  for i in roundi(max_duration*35.):
   if g.wave>limit:break
   if i%250==0:await get_tree().process_frame
   g.guard=6.
   var close=null
   var d=75.
   for a in g.foes:
    if a.down:continue
    var distance=g.camera.position.distance_to(a.aim_point())
    if distance<d and g.world.clear_view(g.camera.position,a.aim_point()):close=a;d=distance
   g.shoot_input=false
   if close:
    var diff=(close.aim_point()-g.camera.position).normalized()
    g.yaw=atan2(-diff.x,-diff.z);g.pitch=asin(diff.y)
    g.shoot_input=true
   if g.mag[0]==0 and g.bag[0]==0:g.select_weapon(1)
   elif g.bag[0]>0 and g.gun_id==1:g.select_weapon(0)
   if d<1.52:g.melee()
   g.run(1./35.)
  check(g.wave>limit,"advance "+str(limit)+" waves in district "+str(field))
  if g.wave<=limit:
   print("STALLED ",field," wave ",g.wave," kills ",g.kills," remaining ",g.left_to_spawn," p ",g.position3)
   for a in g.foes:print("ALIVE ",a.position," dist=",a.position.distance_to(g.position3))
  g.execute("restart")
  check(g.world.spawn==anchor and g.world.site==3 and g.kills==0,"restart same district")
  g.home();g.execute("arena");g.execute("site_open")
 g.home();g.execute("sky")
 while g.state=="loading":await get_tree().process_frame
 key(KEY_7);key(KEY_TAB);advance(.65)
 g.wish=Vector2(.0,-1.);advance(1.4)
 var start=g.overview.foot
 key(KEY_F)
 check(g.world.site==3 and start.distance_to(Vector2(g.position3.x,g.position3.z))<1.76,"start from walking position")
 g.home();g.execute("new");advance(1.2)
 check(g.world==g.plaza and g.foes.size()==4,"return to campaign after large map")
 print("OPEN ",passed," passed, ",fail," failed")
 done("OPEN" if fail==0 else "FAILURE")
func ground_qa():
 var g=game
 g.execute("sky")
 while g.state=="loading":await get_tree().process_frame
 var t=g.overview
 advance(.75)
 key(KEY_TAB)
 check(t.walking and t.lanes.size()==33554432,"land in connected terrain")
 for i in 9:
  key(KEY_1+i)
  advance(.65)
  check(t.walking and t.index==i and t.close_clear(t.foot),"ground start "+str(i))
  await snap("stop"+str(i))
  g.wish=Vector2(0.,-1.);g.sprint_input=true
  key(KEY_SPACE);advance(.2);check(t.lift>.25,"jump at "+str(i));advance(.89)
  g.clear_buttons()
  check(t.field(t.foot)<32768 and t.lift==.0,"walk at "+str(i))
  if i==0:
   key(KEY_M);await snap("atlas");key(KEY_ESCAPE);check(not g.mappressed,"atlas escape")
   key(KEY_TAB);advance(.67);check(not t.walking and g.camera.position.y>t.low,"take off")
   key(KEY_TAB);advance(.47);check(t.walking,"land at free position")
 g.yaw=1.1;g.pitch=-.053
 g.wish=Vector2(.0,-1.);g.sprint_input=true
 for i in 2600:
  if i%400==0:await get_tree().process_frame
  if t.stalled>.29:g.yaw+=randf_range(.8,2.4)
  g.run(.033)
 check(t.miles>244 and t.field(t.foot)<32768,"continuous walk across sections")
 print("TRAVEL ",t.miles)
 g.home();g.begin("story");advance(.5)
 check(g.world==g.plaza and g.camera.near<.03 and not t.visible,"return from walking")
 print("ROAM ",passed," passed, ",fail," failed")
 done("ROAM" if fail==0 else "FAILURE")
func gallery():
 var g=game
 g.execute("sky")
 while g.state=="loading":await get_tree().process_frame
 for i in 9:
  g.overview.show_view(g,i)
  for j in 41:g.run(.0167)
  for j in 5:await get_tree().process_frame
  var stamp1=Time.get_ticks_usec()
  for j in 53:
   g.run(.01667)
   await get_tree().process_frame
  print("MOVING ",i," ",snappedf(53e6/(Time.get_ticks_usec()-stamp1),.1))
  await snap("sky"+str(i))
  print("SHOT ",i," fps ",Engine.get_frames_per_second()," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
 g.execute("home")
 g.execute("new")
 for i in 92:g.run(.0167)
 await snap("returned")
 done("GALLERY")

func bridge_qa():
 var g=game
 g.execute("arena");await snap("site")
 g.execute("site_b")
 advance(1.23)
 await snap("bridge")
 g.mappressed=true;await snap("bridgemap");g.mappressed=false
 g.dummies=true
 g.pitch=.052
 transport(Vector2(0.,3.))
 advance(1.2)
 await snap("bridgecentre")
 for i in 3:g.spawn_enemy(i,Vector2(-1.7+i*1.6,-3.-i))
 advance(.5)
 await snap("bridgefoes")
 g.execute("home");g.execute("walk");g.execute("site_b")
 advance(1.13);g.free_hide=true
 await snap("bridgeday")
 g.yaw=-1.5;g.pitch=-.087
 transport(Vector2(3,-2))
 advance(.2)
 await snap("bridgeriver")
 g.execute("home");g.execute("new");advance(1.1)
 await snap("plazareturn")
 g.home();g.execute("relay");advance(1.4)
 await snap("radiointro")
 transport(Vector2(0.,25.9));g.pitch=.0
 advance(4.15)
 await snap("radios")
 g.mappressed=true;await snap("radiomap");g.mappressed=false
 var q=g.relay.destination(g)
 transport(q+Vector2(0.,1.78));g.pitch=-.19
 g.use_input=true;advance(.84)
 await snap("radioheld")
 advance(.89)
 g.use_input=false;advance(.15)
 g.home();g.begin("story");g.battery=true;g.people=1;g.store_point()
 g.home();await snap("menusave")
 g.execute("relay");g.people=3
 g.finish_round()
 advance(5.16);await snap("radioend")
 advance(6.1);await snap("radiowin")
 g.home();g.begin("story");g.people=3;g.finish_round()
 advance(15.75);await snap("rollend");g.execute("ack")
 advance(4.11);await snap("rollwin")
 done("BRIDGE")

func run_lap():
 var g=game
 var renderer=DisplayServer.get_name()!="headless"
 g.difficulty=0 if args.has("--easy") else 2 if args.has("--hard") else 1
 g.execute("lap")
 var lap=g.lap
 advance(1.42)
 check(lap.elapsed==0. and g.world.is_stadium and lap.active,"clock waits for movement")
 if renderer:await snap("timedstart")
 var gates_seen={}
 var start_point=g.position3
 var prior_gate=-1
 var step=1./45.
 var no_fire=.0
 for i in 14000:
  if g.state!="play":break
  if i%94==0:await get_tree().process_frame
  var p=Vector2(g.position3.x,g.position3.z)
  var gate=lap.centre()
  var aim=g.world.world_point(gate,1.57)
  var dir=p.direction_to(gate)
  var dist=p.distance_to(gate)
  var nearest=null
  var nearest_dist=11.36
  for a in g.foes:
   var depth=g.position3.distance_to(a.position)
   if not a.down and depth<nearest_dist and g.world.clear_view(g.camera.position,a.chest_point()):nearest=a;nearest_dist=depth
  var engage=lap.locked and dist<15.
  if engage:aim=lap.core.global_position
  elif nearest:aim=nearest.chest_point()
  var diff=(aim-g.camera.position).normalized()
  g.yaw=rotate_toward(g.yaw,atan2(-diff.x,-diff.z),step*3.43)
  g.pitch=move_toward(g.pitch,asin(diff.y),step*2.6)
  g.wish=dir.rotated(g.yaw)
  g.sprint_input=true
  g.aim_input=false
  g.shoot_input=(engage or nearest!=null) and (-g.camera.global_basis.z).dot(diff)>.9986 and no_fire<=0.
  no_fire-=step
  if g.shoot_input and g.ready_timer<=0. and g.mag[g.gun_id]>0:no_fire=.187
  if g.mag[0]==0 and g.bag[0]==0:g.select_weapon(1)
  if nearest_dist<1.62:g.melee()
  if lap.locked and dist<2.1:g.melee()
  if lap.gate!=prior_gate:
   print("GATE ",lap.gate," t=",lap.timecode(lap.elapsed)," hp=",roundi(g.health)," xz=",p.snapped(Vector2.ONE))
   prior_gate=lap.gate
  if renderer and lap.gate==1 and dist<19. and not gates_seen.has(1):
   gates_seen[1]=true
   await snap("timedshot");g.mappressed=true;await snap("timedmap");g.mappressed=false
  if renderer and lap.gate==4 and dist<23. and not gates_seen.has(4):
   gates_seen[4]=true;await snap("timedrun")
  g.run(step)
 var won=g.state=="victory" and lap.gate==10 and lap.jam_count==5
 check(won,"pass ten gates and disable five interference cores")
 check(lap.new_best and lap.best==lap.elapsed and lap.splits.size()==10,"time record and split panel")
 var level=g.difficulty
 if renderer:await snap("timedend")
 print("LAP FINISHED ",lap.timecode(lap.elapsed)," hits=",g.hits," hp=",g.health," kills=",g.kills)
 g.execute("restart")
 check(lap.active and lap.gate==0 and lap.elapsed==0. and lap.best>0. and start_point.distance_to(g.position3)<.01,"reset to starting line")
 g.home();g.execute("arena");g.execute("site_c")
 check(g.world.site==2 and not lap.target.visible and not lap.active,"hide timing equipment in survival")
 g.home();g.difficulty=(level+1)%3;g.execute("lap")
 check(lap.best==0.,"record per difficulty")
 g.home()
 print("LAP ",passed," passed, ",fail," failed")
 done("LAP" if fail==0 else "FAILURE")
func action_qa():
 var g=game
 g.dummies=true;g.begin("story");g.intro_flash=.0
 g.sound.cut();advance(1.1)
 g.pitch=-.011
 g.yaw=-.003
 for idx in 3:
  g.select_weapon(idx);advance(.5)
  for zoom in [false,true]:
   g.aim_input=zoom
   advance(.86)
   if idx==2:await snap("compact%d"%int(zoom))
   g.shoot_input=true;g.run(.011);g.shoot_input=false
   await snap("bang"+str(idx)+str(int(zoom)))
   advance(.13);await snap("aftergun"+str(idx)+str(int(zoom)))
  advance(.73);g.aim_input=false
  g.begin_reload();advance(.61 if idx!=1 else .27)
  await snap("loadgun"+str(idx))
  advance(2.37)
 g.melee();advance(.075);await snap("pushgun")
 done("ACTION")

func stadium_qa():
 var g=game
 g.dummies=true;g.execute("arena");await snap("locations")
 g.execute("site_c");advance(2.21)
 await snap("field")
 g.mappressed=true;await snap("fieldmap");g.mappressed=false
 for i in 3:g.spawn_enemy(i,Vector2(-42.+1.78*i,16.8-.78*i),false)
 advance(.67);await snap("fieldfoes")
 g.pitch=.093;g.yaw=1.2
 transport(Vector2(15.,20.));advance(.68)
 await snap("fieldside")
 g.home();g.begin("photo",false,2)
 g.free_hide=true;advance(1.2)
 await snap("fieldday")
 g.yaw=-2.34;g.pitch=.092
 transport(Vector2(-30.,-67.));advance(.34)
 await snap("fieldhorse")
 g.world.set_day(false);advance(.74)
 await snap("fieldnight")
 g.home();g.begin("story");advance(1.2);await snap("postfield")
 done("FIELD")

func render_cards():
 var g=game
 for i in 6:
  var bridge=i%2==1
  g.begin("photo",false,2 if i>=4 else int(bridge))
  g.intro_flash=0.;g.free_hide=true
  g.world.set_day(i in [2,3,5])
  if i>=4:
   g.camera.position=Vector3(-31.,2.56,66.)
   g.camera.look_at(Vector3(9.,6.,-13.))
   g.camera.fov=57.
  elif bridge:
   g.camera.position=Vector3(-1.,1.73,26.)
   g.camera.look_at(Vector3(.2,5.6,-14.))
   g.camera.fov=59.
  else:
   g.camera.position=Vector3(-5.,1.81,-16.)
   g.camera.look_at(Vector3(1.,8.61,-68.))
   g.camera.fov=52.
  for j in 11:await get_tree().process_frame
  await RenderingServer.frame_post_draw
  var pic=get_viewport().get_texture().get_image()
  var h=roundi(pic.get_width()*249./451.)
  var card=pic.get_region(Rect2i(0,(pic.get_height()-h)/2,pic.get_width(),h))
  card.resize(962,531,Image.INTERPOLATE_LANCZOS)
  card.save_jpg(OS.get_environment("W")+"/previews/field"+str(i)+".jpg",.94)
  print("CARD ",i)
 done("CARDS")
func test_waves():
 var g=game
 g.difficulty=1
 var cap=12 if args.has("--marathon") else 5
 for level in ([4] if args.has("--only-books") else [0,1,2,4]):
  g.begin("survival",false,level)
  var last=0
  var limit=0.
  for i in 55000:
   if g.state!="play" or g.wave>cap:break
   if g.wave>last:
    limit=.0;last=g.wave
    print("PROGRESS ",level," ",last," kills=",g.kills," t=",snapped(g.elapsed,.1))
   limit+=1./35.
   if limit>160.:break
   g.guard=15.
   var close=null
   var dist=500.
   var all_enemy=null
   for a in g.foes:
    if a.down:continue
    if not all_enemy:all_enemy=a
    var d=g.camera.position.distance_to(a.aim_point())
    if d<dist and g.world.clear_view(g.camera.position,a.aim_point()):dist=d;close=a
   g.shoot_input=false
   if close and dist<42.:
    var aim=(close.aim_point()-g.camera.position).normalized()
    g.yaw=atan2(-aim.x,-aim.z);g.pitch=asin(aim.y)
    g.shoot_input=true
   elif limit>45. and all_enemy!=null:
    var vec=Vector2(all_enemy.position.x-g.position3.x,all_enemy.position.z-g.position3.z)
    g.wish=vec.normalized().rotated(g.yaw)
   else:g.wish=Vector2.ZERO
   if g.bag[0]==0 and g.mag[0]==0:g.select_weapon(1)
   if g.bag[0]>0 and g.gun_id!=0:g.select_weapon(0)
   if dist<1.6:g.melee()
   if i%300==0:await get_tree().process_frame
   g.run(1./35.)
  var ok=g.wave>cap
  check(ok,"survival "+str(level)+" "+str(cap)+" waves")
  if not ok:
   for actor in g.foes:print("remains ",actor.position," target=",actor.target," stuck=",actor.stuck_time," d=",actor.position.distance_to(g.position3)," ammo=",g.mag,g.bag)
  var mark=g.record_best()
  g.execute("restart")
  check(g.world.site==level and g.playmode=="survival" and g.record_best()==mark,"restart selected site")
  g.execute("home")
  check(g.world==g.plaza and g.world.visible,"return to courtyard")
 print("WAVES ",passed," passed ",fail," failed")
 done("WAVES" if fail==0 else "FAILURE")

func hours_qa():
 var g=game
 g.execute("sky")
 while g.state=="loading":await get_tree().process_frame
 var t=g.overview
 for i in 3:
  if i>0:key(KEY_T);advance(1.38)
  check(t.hour==i and is_equal_approx(t.mix_time,float(i)),"time "+str(i))
  t.show_view(g,2);advance(.71);g.free_hide=true
  await snap("sun"+str(i)+"sky")
  for n in [0,1,2,4,5,6,8]:
   t.walk_home(g,n);advance(.6)
   await snap("sun"+str(i)+str(n))
 g.free_hide=false;t.walk_home(g,6);key(KEY_F);advance(.91)
 check(g.world.site==3 and t.hour==2,"survival inherits moon")
 g.dummies=true
 for j in 3:g.spawn_enemy(j,Vector2(-101.+(j-1)*1.38,118.-j))
 advance(.18)
 await snap("nightsurv")
 key(KEY_F);advance(.41)
 await snap("nightsurvlit")
 g.home();advance(.6);await snap("menureturn")
 check(g.world==g.plaza and not g.overview.visible,"leave broad night")
 print("HOURS ",passed," passed, ",fail," failed")
 done("HOURS" if fail==0 else "FAILURE")

func four_stills():
 var g=game
 for i in 4:
  g.home();g.begin(["story","relay","wind","finale"][i])
  while g.state=="loading":await get_tree().process_frame
  advance(.99)
  if i==2:
   print("AVENUE POST ",g.coda.points," supply ",g.world.supply_pos)
   await snap("lane")
   advance(6.4)
   await snap("laneblow")
  if i==3:await snap("finalstart")
  g.hud.visible=false;g.gun.visible=false
  if i==0:
   g.camera.position=Vector3(-6.,2.,-23.)
   g.camera.look_at(Vector3(-7.,6.8,-67.))
   g.camera.fov=53.
  if i==1:
   g.camera.position=Vector3(-2.,1.92,29.)
   g.camera.look_at(Vector3(1.,5.86,-17.))
   g.camera.fov=55.
  if i==2:
   g.camera.position=Vector3(-97.51,17.42,136.)
   g.camera.look_at(Vector3(-99.04,17.84,88.))
   g.camera.fov=62.
  if i==3:
   g.camera.position=Vector3(-32.,2.35,39.)
   g.camera.look_at(Vector3(-36.,8.,-17.))
   g.camera.fov=55.
  await snap("cphoto"+str(i))
  await RenderingServer.frame_post_draw
  var pic=get_viewport().get_texture().get_image()
  var width=roundi(pic.get_height()*339./278.)
  var shot=pic.get_region(Rect2i((pic.get_width()-width)/2,0,width,pic.get_height()))
  shot.resize(847,695,Image.INTERPOLATE_LANCZOS)
  shot.save_jpg(OS.get_environment("W")+"/previews/ch"+str(i)+".jpg",.94)
  g.hud.visible=true
 done("STILLS")

func late_tests():
 var g=game
 var r=g.coda
 var preview=DisplayServer.get_name()!="headless"
 g.qa_slot="user://test-late-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())+".cfg"
 var slot=ProjectSettings.globalize_path(g.qa_slot)
 check(not FileAccess.file_exists(slot),"separate late save")
 g.execute("chapters")
 if preview:await snap("chapters")
 key(KEY_3)
 while g.state=="loading":await get_tree().process_frame
 check(g.playmode=="wind" and g.coda.points.size()==4 and g.world.supply_pos.size()==4,"four avenue targets + supplies")
 check(g.world.available(g.coda.AVENUE),"avenue spawn valid")
 var prev=r.AVENUE
 for pt in r.points:
  var q=pt+Vector2(0.,1.67)
  var startpoint=g.world.safe_pos(prev)
  var path=g.world.route(startpoint,g.world.safe_pos(q))
  check(path.size()>2,"nearby connected cassette "+str(pt))
  prev=q
 g.dummies=true;g.guard=999.
 transport(r.destination(g)+Vector2(.0,1.7));g.pitch=-.17
 advance(1.56)
 g.use_input=true;advance(1.66)
 check(g.freq==.0 and g.people==0,"hold through calm")
 if preview:await snap("waitwind")
 advance(3.34)
 check(g.freq>0. and g.people==0,"start as wind rises")
 if preview:await snap("windprogress")
 advance(1.41);g.use_input=false;advance(.4)
 check(g.people==1 and r.saves.wind.people==1,"store first cassette")
 key(KEY_M)
 if preview:await snap("windmap")
 key(KEY_ESCAPE)
 r.saves.wind={};g.read_profile()
 check(r.saves.wind.get("people")==1,"persist cassette on disk")
 g.pause_game();g.execute("restart")
 check(g.state=="confirm" and g.confirm_mode=="wind","keep cassette on cancel")
 g.execute("cancel");g.execute("retry");g.guard=999.;g.dummies=true
 check(g.people==1 and g.world.available(Vector2(g.position3.x,g.position3.z)),"reload third chapter")
 g.home();g.execute("chapters");key(KEY_4)
 check(g.playmode=="finale" and g.coda.points.size()==3,"stadium start")
 g.dummies=true;g.guard=999.
 advance(1.3)
 if preview:await snap("finale1")
 for i in 3:
  var target2=r.destination(g)+Vector2(0.,1.83)
  check(g.world.available(target2),"approach speaker "+str(i))
  transport(target2)
  g.use_input=true;advance(1.84);g.use_input=false;advance(.11)
  check(g.people==i+1,"speaker or centre "+str(i))
  if i==0:
   g.home()
   check(g.main_chapter()==3 and g.coda.saves.wind.get("people")==1,"separate concurrent chapter slots")
   if preview:await snap("chsave")
   g.execute("chapters")
   if preview:await snap("chapterprogress")
   g.execute("back");g.execute("campaign")
   g.dummies=true;g.guard=999.
   check(g.people==1 and g.playmode=="finale","resume most recent chapter")
 check(r.part==1,"first broadcast active")
 transport(Vector2(-6.,7.4));g.yaw=.0;g.pitch=.09
 advance(4.25)
 if preview:await snap("finale2")
 var remaining=r.time_left
 transport(Vector2(3.,18.));advance(1.)
 check(is_equal_approx(remaining,r.time_left) and not g.in_zone,"broadcast outside pauses")
 transport(Vector2(0.,6.))
 advance(remaining+.5)
 check(r.part==2 and r.cores[1].visible and r.saves.finale.phase==2,"broadcast jam both cores")
 if preview:await snap("offair")
 key(KEY_M)
 if preview:await snap("coremap")
 key(KEY_ESCAPE)
 g.guard=.0;g.take_hit(1000.,g.position3)
 check(g.state=="dead" and g.coda.saves.finale.failed_here==1,"fail into second phase")
 g.execute("retry");g.guard=999.;g.dummies=true;advance(1.)
 check(g.people==3 and r.part==2 and r.cores[0].visible,"resume jam state")
 var face=(r.cores[0].global_position-g.camera.position).normalized()
 g.yaw=atan2(-face.x,-face.z);g.pitch=asin(face.y);g.shoot_input=true
 advance(.2);g.shoot_input=false
 check(r.break_count==1 and not r.cores[0].visible,"gun ruptures core")
 transport(r.HISS[1]+Vector2(0.,1.9))
 g.mag=[0,0,0];g.bag=[0,0,0];g.melee()
 check(r.part==3 and r.break_count==2 and g.bag[0]>0,"empty player ruptures second core in melee")
 g.execute("retry");g.guard=999.;g.dummies=true
 check(r.part==3 and not r.cores[1].visible and r.break_count==2,"resume last broadcast")
 advance(21.2)
 check(g.state=="ending" and g.coda.saves.finale.is_empty() and g.profile.finale_cleared,"transmission ends")
 key(KEY_E);check(not g.player_ack,"wait for fourth reply")
 advance(31.)
 if preview:await snap("lastcall")
 key(KEY_E);advance(4.9)
 check(g.state=="victory" and g.player_ack,"full roster replies")
 if preview:await snap("answered")
 g.execute("chapters");key(KEY_3);g.dummies=true;g.guard=999.
 check(g.people==1 and g.playmode=="wind","last chapter keeps previous save")
 for i in [1,2]:
  transport(r.destination(g)+Vector2(0.,1.9))
  r.clock=7.
  advance(.1);g.use_input=true;advance(2.2);g.use_input=false;advance(.1)
  check(g.people==i+1,"collect cassette "+str(i+1))
 transport(r.destination(g)+Vector2(-.64,-9.4));g.yaw=PI+.11
 advance(4.5)
 if preview:await snap("busview")
 transport(r.destination(g)+Vector2(.0,1.9))
 g.use_input=true;advance(2.27)
 check(g.state=="ending","avenue handoff")
 for n in 15:
  advance(1.)
  if preview and n in [0,2,4,5,7,9,11,13]:await snap("laneend%02d"%n)
 check(g.state=="victory" and g.profile.wind_cleared,"avenue ending")
 if preview:await snap("avenuewon")
 g.home();g.execute("sky")
 while g.state=="loading":await get_tree().process_frame
 check(g.overview.available(r.POSTS[0]) and g.overview.available(r.DEPART),"temporary street geometry removed")
 g.home();g.execute("lap")
 check(g.lap.active and not r.running,"stadium reusable for time trial")
 g.qa_slot=""
 if FileAccess.file_exists(slot):DirAccess.remove_absolute(slot)
 check(not FileAccess.file_exists(slot),"removed temporary profile")
 print("CODA ",passed," passed, ",fail," failed")
 done("CODA" if not fail else "FAILURE")

func book_check():
 var g=game
 g.execute("walk")
 await snap("bookpicker")
 key(KEY_4)
 check(g.world.site==4 and g.playmode=="photo","direct entry on fourth card")
 g.intro_flash=.0;g.free_hide=true
 var line=[Vector2(15.94,41.),Vector2(17.,32.),Vector2(15.75,16.74),Vector2(.0,16.74),Vector2(.0,-16.),Vector2(-.35,-20.23),Vector2(-6.8,-21.36),Vector2(-6.8,-27.85)]
 check(g.world.available(g.world.spawn),"south pool initial footing")
 check(g.world.route(g.world.spawn,line[-1]).size()>80,"gallery route via edge and stairs")
 for dest in line:
  for it in 552:
   var ob=Vector2(g.position3.x,g.position3.z)
   if ob.distance_to(dest)<.126:break
   g.wish=ob.direction_to(dest).rotated(g.yaw)
   g.run(1./60.)
  var actual=Vector2(g.position3.x,g.position3.z)
  check(actual.distance_to(dest)<.131,"continuous passage "+str(dest)+" got "+str(actual))
  if actual.distance_to(dest)>.2:break
 check(absf(g.position3.y-4.881)<.06,"reached entrance floor without teleport")
 check(not g.world.clear_view(Vector3(1.,5.88,-13.),Vector3(6.82,5.88,-13.)),"shelf occlusion")
 check(g.world.clear_view(Vector3(.0,6.53,-13.),Vector3(.0,6.53,-1.)),"clear line through open doors")
 check(not g.world.available(Vector2(3.,32.)),"water is not traversable")
 g.wish=Vector2.ZERO;g.velocity3=Vector3.ZERO
 for lighting in [0,1]:
  g.world.set_day(lighting==1)
  var cams=[[5.4,41.09,.27,.193],[-15.98,35.31,-.413,.235],[.63,18.,.025,.286],[.14,.45,.0,.08],[.01,-6.75,.0,.272],[-5.,-17.62,-.673,.17],[1.67,-24.9,-2.93,.16],[.0,-16.5,.03,1.138]]
  for j in cams.size():
   var pair=cams[j]
   g.pitch=pair[3];g.yaw=pair[2]
   transport(Vector2(pair[0],pair[1]))
   await snap("books%d%d"%[lighting,j])
   if DisplayServer.get_name()!="headless" and ((lighting==0 and j==4) or (lighting==1 and j==0)):
    var pic=get_viewport().get_texture().get_image()
    var h=roundi(pic.get_width()*249./451.)
    var card=pic.get_region(Rect2i(0,(pic.get_height()-h)/2,pic.get_width(),h))
    card.resize(962,531,Image.INTERPOLATE_LANCZOS)
    card.save_jpg(OS.get_environment("W")+"/previews/field"+str(6+lighting)+".jpg",.94)
 g.free_hide=false
 g.mappressed=true
 await snap("bookmap")
 g.mappressed=false
 g.home()
 g.execute("arena");await snap("bookfightpicker")
 key(KEY_4)
 check(g.playmode=="survival" and g.world.site==4,"library under siege")
 g.initial_tips=.0;g.intro_flash=.0;g.wave_delay=1.1
 g.yaw=.0;g.pitch=.068;transport(Vector2(.0,-7.))
 for j in [-1,1]:g.spawn_enemy(0,Vector2(j*1.7,-18.),true)
 for i in 30:g.run(.02)
 await snap("bookfight")
 check(g.sound.room!=null and g.sound.room_gain>.0,"room reverb")
 g.home()
 g.begin("survival",false,4)
 g.wave_delay=360.
 g.yaw=.0;g.pitch=.06;transport(Vector2(.0,-19.2))
 var pursuer=g.spawn_enemy(0,Vector2(.16,17.2),true)
 pursuer.anger=86.
 for i in 1800:
  if pursuer.position.distance_to(g.position3)<2.5:break
  g.run(1./50.)
  if i%120==0:await get_tree().process_frame
 check(pursuer.position.distance_to(g.position3)<2.6,"infected path through public entrance "+str(pursuer.position))
 g.home()
 g.begin("survival",false,2)
 check(g.world.is_stadium and not g.library_map.visible,"leave atrium lighting")
 g.home()
 g.begin("sky")
 while g.state=="loading":await get_tree().process_frame
 var walk=g.overview
 for vals in [[0,0],[1,4],[3,2],[5,1]]:
  walk.walk_home(g,vals[0])
  walk.miles=109.;walk.set_hour(g,2)
  var before=walk.foot
  check(g.scenic_gate()==vals[1],"check gate "+str(vals))
  if vals[1]==4:
   walk.fade=.0;await snap("bookgate")
  key(KEY_E)
  check(g.playmode=="photo" and g.world.site==vals[1] and not g.world.day,"access destination")
  key(KEY_E)
  check(g.playmode=="sky" and walk.walking and walk.foot.distance_to(before)<1. and walk.hour==2 and walk.miles==109.,"restore walk")
 key(KEY_2);key(KEY_E)
 transport(Vector2(.0,-8.))
 key(KEY_F)
 check(g.world.site==4 and g.playmode=="survival" and g.position3.z<-6.,"start from stacks")
 g.home()
 print("BOOKS ",passed," passed ",fail," failed")
 done("BOOKS" if not fail else "FAILURE")

func test_details():
 var g=game
 g.begin("sky")
 while g.state=="loading":await get_tree().process_frame
 var t=g.overview
 g.free_hide=true
 t.walk_home(g,2)
 for u in range(3):
  t.set_hour(g,u)
  t.detail.clock=.0
  g.aim_input=false;advance(.8)
  await snap("duck%d"%u)
  g.aim_input=true
  g.pitch=-.231;g.yaw=1.058
  advance(.7);await snap("swan%d"%u)
  t.walk_home(g,2)
 g.aim_input=false
 t.walk_home(g,6)
 for u in range(3):
  t.set_hour(g,u)
  advance(.82)
  await snap("yellow%d"%u)
 t.set_hour(g,0)
 t.land(g,Vector2(-101.,96.5),.53,-.09)
 advance(.85);await snap("bikes")
 t.land(g,Vector2(211.,417.),1.344,-.05)
 advance(.85);await snap("parked")
 t.walk_home(g,2);advance(.85)
 check(t.detail.flock.visible and t.detail.birds.size()==7,"waterfowl during tour")
 g.free_hide=false
 if DisplayServer.get_name()!="headless" and not OS.get_environment("W").is_empty():
  key(KEY_J)
  await snap("savedview")
  var result=g.gallery.last_file
  check(g.profile.photos==1 and FileAccess.file_exists(result),"game-only postcard")
  if FileAccess.file_exists(result):
   var pic=Image.load_from_file(result)
   print("CAPTURE PHOTO ",pic.get_size()," ",result.get_file())
   check(absf(float(pic.get_width())/pic.get_height()-16./9.)<.005,"cropped clean frame")
  key(KEY_ESCAPE);await snap("bookphoto")
  key(KEY_ESCAPE)
 key(KEY_F);advance(.5)
 check(g.world.site==3 and not t.detail.flock.visible,"waterfowl leave in survival")
 g.home()
 g.begin("wind")
 g.free_hide=true;g.gun.visible=false
 advance(.4)
 await snap("earlyfall")
 g.home()
 print("DETAIL ",passed," passed ",fail," failed")
 done("DETAIL" if not fail else "FAILURE")

func firearm_checks():
 var g=game
 g.home();g.execute("new");g.dummies=true
 g.difficulty=1;g.options.auto=true
 g.delay_capture=.0
 advance(.69)
 key(KEY_3);advance(.4)
 check(g.gun_id==2 and g.mag[2]==24,"equip compact")
 var reserve=g.bag[2]
 var base=g.shots
 click(MOUSE_BUTTON_LEFT);advance(1.16)
 check(g.burst_bloom>.52 and g.shots>8 and g.shots<13,"hold trigger builds bloom at combat cadence")
 advance(1.83);click(MOUSE_BUTTON_LEFT,false)
 check(g.mag[2]==0 and g.shots==base+24 and g.bag[2]==reserve and g.reload_dt>=.0,"empty magazine starts automatic reload once")
 click(MOUSE_BUTTON_WHEEL_DOWN)
 check(g.gun_id==0 and g.reload_dt<.0 and g.bag[2]==reserve,"cycling through first cancels reload without ammo loss")
 advance(.52)
 click(MOUSE_BUTTON_WHEEL_UP)
 check(g.gun_id==2 and g.reload_dt>=.0,"wheel back to compact reloads empty weapon")
 advance(1.88)
 check(g.mag[2]==mini(reserve,24) and g.bag[2]+g.mag[2]==reserve and g.burst_bloom==0.,"automatic reload conserves ammo, recovers accuracy")
 g.bag[2]=43
 click(MOUSE_BUTTON_LEFT);advance(.50);click(MOUSE_BUTTON_LEFT,false);advance(.18)
 var consumed=24-g.mag[2]
 key(KEY_R);advance(1.83)
 check(g.mag[2]==24 and consumed>=4 and g.bag[2]==43-consumed,"manual top-up on partial magazine")
 g.battery=true;g.bag[2]=32
 var cp=g.snapshot()
 check(g.valid_progress(cp),"three-weapon progress accepted")
 g.checkpoint=cp;g.write_profile();g.checkpoint={};g.read_profile()
 g.execute("resume_save")
 check(g.bag[2]==32 and g.mag.size()==3,"compact reserve preserved across profile read")
 cp.bag.resize(2);g.checkpoint=cp
 g.write_profile();g.read_profile();g.execute("resume_save")
 check(g.battery and g.bag[2]==24,"legacy progress gets a playable compact reserve")

func sequence():
 var g=game
 manual=true;ordinary=true;rescues=3;g.difficulty=1
 run_type="sequence"
 for cycle in 3:
  if cycle:g.home()
  for chapter in 4:
   var mode=g.STORY_ORDER[chapter]
   attempts=0;target=Vector2.INF;prior=Vector2.INF;stall=0.;lock_id=0;reaction=0.;pulse=0.
   g.execute("campaign" if chapter==0 else mode)
   while g.state=="loading":await get_tree().process_frame
   check(g.playmode==mode and g.state=="play" and g.bag.size()==3 and g.mag==[12,5,24],"chapter start "+mode)
   for i in 23040:
    if stopping:return
    if g.state=="victory":break
    if i==90:
     var t0=g.elapsed
     var p0=g.position3
     g.pause_game();advance(.35)
     check(g.state=="pause" and g.elapsed==t0 and g.position3==p0 and not g.shoot_input,"pause "+mode)
     g.unpause()
    play(1./45.)
    if i%128==0:await get_tree().process_frame
   print("RUN ",cycle+1," ",mode," ",g.state," sec=",snapped(g.elapsed,.1)," people=",g.people," retries=",attempts," shots=",g.shots," life=",roundi(g.health))
   check(g.state=="victory" and g.has_finished(chapter) and g.people==3 and g.save_at(mode).is_empty(),"full clear "+mode)
   if g.state!="victory":
    done("FAILURE");return
   await get_tree().process_frame
  check(g.main_chapter()==0 and g.profile.all,"completed campaign returns to chapter one")
 print("CHECKS ",passed," passed, ",fail," failed")
 done("SEQUENCE" if fail==0 else "FAILURE")

func line_test():
 var g=game
 manual=true;ordinary=true
 run_type="line"
 g.difficulty=0 if args.has("--easy") else 2 if args.has("--hard") else 1
 var screen=args.has("--preview")
 var path="user://line_test_"+str(OS.get_process_id())+"_"+str(Time.get_ticks_usec())+".cfg"
 if screen:g.qa_slot=path
 g.execute("line")
 while g.state=="loading":await get_tree().process_frame
 var b=g.lastbus
 check(g.state=="play" and g.playmode=="line" and g.world.site==3 and b.splits.is_empty(),"route begins in full overworld")
 var stage=-1
 if screen:
  g.dummies=true
  g.intro_flash=.0
  await snap("commute")
  key(KEY_M);await snap("linemap");key(KEY_M)
  for i in 6:
   check(b.leg==i and b.field.size()==16777216,"flow grid "+str(i))
   if i==1:
    g.pause_game();g.execute("restart")
    check(g.state=="confirm","confirm commute overwrite")
    await snap("lineconfirm")
    g.execute("cancel");g.execute("home");b.saved={};g.read_profile()
    g.execute("line")
    while g.state=="loading":await get_tree().process_frame
    check(b.leg==1 and b.splits.size()==1 and g.health==100. and g.active_save().get("leg")==1,"resume after title from isolated file")
    check(g.world.available(Vector2(g.position3.x,g.position3.z)),"checkpoint footing")
    g.dummies=true
   g.intro_flash=.0
   var q=b.trace[mini(b.trace.size()-1,34)]
   b.scan(g,q)
   var dir=b.next_turn-q
   g.yaw=atan2(-dir.x,-dir.y);g.pitch=-.079
   transport(q);advance(.51)
   await snap("walkline"+str(i))
   var at=b.goal
   var spot=g.world.nearby(at+Vector2(-6.7,5.8))
   dir=at-spot
   g.yaw=atan2(-dir.x,-dir.y);g.pitch=-.086
   transport(spot);advance(.72)
   check(b.near and b.inside,"enter lamp radius "+str(i))
   await snap("lamp"+str(i))
   if i==0:
    var t=b.time_left
    transport(q);advance(.6)
    check(b.time_left==t and not b.inside,"leaving stops charging")
   transport(g.world.nearby(at+Vector2(-1.4,1.22)))
   advance(b.time_left+.43)
   check(b.charged and g.current_item=="ticket","lamp permits switch")
   if i==5:await snap("busdoor")
   g.use_input=true;advance(1.15);g.use_input=false
   if i<5:
    check(g.lastbus.valid(g,g.active_save()) and b.splits.size()==i+1,"progress saved at lamp")
    advance(.12)
  check(g.state=="ending" and b.saved.is_empty(),"route ending resets checkpoint")
  advance(4.7);await snap("lineending")
  advance(6.2);await snap("lineresult")
  check(g.state=="victory" and g.profile[b.best_key(g)]>0.,"record persisted by difficulty")
  g.execute("home");g.read_profile()
  check(g.lastbus.saved.is_empty() and g.profile[b.best_key(g)]>0.,"record survives profile reload")
  DirAccess.remove_absolute(ProjectSettings.globalize_path(path));g.qa_slot=""
  await snap("linemenu")
 else:
  for i in 64000:
   if stopping:return
   if g.state=="victory" or (g.state=="dead" and attempts>=3):break
   if stage!=b.leg:
    stage=b.leg
    print("STAGE ",stage+1," distance=",snapped(b.track_distance,.1)," at ",snapped(g.elapsed,.1)," hp=",roundi(g.health)," ammo=",g.bag," kills=",g.kills)
   play(1./45.)
   if i%144==0:await get_tree().process_frame
  check(g.state=="victory" and b.splits.size()==6 and b.saved.is_empty(),"route cleared continuously "+str(b.splits))
 print("CHECKS ",passed," passed, ",fail," failed")
 done("LASTBUS" if fail==0 else "FAILURE")

# Exercise Godot viewport routing and GUI hit rectangles, without sending
# events to other Mac applications or acquiring actual pointer capture.
func push_event(e):
 game.probing_event=true
 get_viewport().push_input(e,true)
 game.probing_event=false
func hitkey(k,pressed=true):
 var e=InputEventKey.new();e.keycode=k;e.physical_keycode=k;e.pressed=pressed
 push_event(e)
func point_at(pos,button=MOUSE_BUTTON_LEFT,pressed=true):
 var e=InputEventMouseButton.new()
 e.position=pos;e.global_position=pos;e.button_index=button;e.pressed=pressed
 push_event(e)
func choose_button(id):
 for item in game.hud.spots:
  if item[0]==id:
   var p=item[1].get_center()
   point_at(p);point_at(p,MOUSE_BUTTON_LEFT,false)
   return true
 return false
func input_pipeline():
 var g=game
 for j in 14:await get_tree().process_frame
 check(g.hud.clicked(Vector2(183,448))=="campaign","start action hit area")
 var found=choose_button("settings")
 await snap("retinasettings")
 check(found and g.state=="settings","open settings through viewport")
 point_at(Vector2(513,283));point_at(Vector2(513,283),MOUSE_BUTTON_LEFT,false)
 check(g.options.sensitivity>1.75 and g.drag_key=="","slider changes and releases")
 choose_button("default")
 choose_button("back")
 for j in 6:await get_tree().process_frame
 check(g.state=="menu" and g.options.sensitivity==.95,"settings restored and closed")
 point_at(Vector2(170,445))
 point_at(Vector2(170,445),MOUSE_BUTTON_LEFT,false)
 g.dummies=true
 g.delay_capture=.0;advance(1.1)
 check(g.state=="play" and g.playmode=="story" and g.shots==0,"start click does not discharge")
 var e=InputEventMouseMotion.new()
 e.relative=Vector2(87,-31);e.screen_relative=e.relative
 var start=g.yaw
 push_event(e);advance(.17)
 check(g.yaw<start-.02,"viewport mouse motion")
 hitkey(KEY_3);advance(.5)
 point_at(Vector2(800,450),MOUSE_BUTTON_RIGHT);advance(.25)
 check(g.gun_id==2 and g.ads,"viewport key select and right mouse hold")
 point_at(Vector2(800,450));advance(.66);point_at(Vector2(800,450),MOUSE_BUTTON_LEFT,false)
 check(g.mag[2]<20 and g.shots>=5,"mouse hold produces automatic burst")
 await snap("retinaburst")
 point_at(Vector2(800,450),MOUSE_BUTTON_RIGHT,false)
 hitkey(KEY_M)
 check(g.mappressed,"map opens")
 hitkey(KEY_ESCAPE);check(not g.mappressed and g.state=="play","Escape closes map before pausing")
 g.probing_event=true;g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
 g.probing_event=false
 check(g.state=="pause" and not g.aim_input and not g.shoot_input,"focus loss pauses and clears inputs")
 g._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
 await snap("retinapause")
 choose_button("back");advance(.2)
 check(g.state=="play","resume button works")
 hitkey(KEY_ESCAPE)
 for j in 6:await get_tree().process_frame
 choose_button("home")
 for j in 6:await get_tree().process_frame
 check(g.state=="menu" and choose_button("chapters"),"return and open chapter cards")
 for j in 6:await get_tree().process_frame
 hitkey(KEY_2);advance(1.)
 check(g.state=="play" and g.playmode=="relay","number selection through viewport")
 hitkey(KEY_ESCAPE)
 for j in 6:await get_tree().process_frame
 choose_button("home")
 for j in 6:await get_tree().process_frame
 choose_button("line")
 while g.state=="loading":await get_tree().process_frame
 check(g.playmode=="line" and g.state=="play","begin last bus from actual menu")
 g.home()
 await snap("stock")
 print("CHECKS ",passed," passed, ",fail," failed")
 done("INPUT" if fail==0 else "FAILURE")

func tune_tests():
 var g=game
 var win=DisplayServer.get_name()!="headless"
 g.qa_slot="user://channels_"+str(OS.get_process_id())+"_"+str(Time.get_ticks_usec())+".cfg"
 var slot=ProjectSettings.globalize_path(g.qa_slot)
 await snap("release_menu")
 if win:check(choose_button("tuner"),"open tuner by menu hit area")
 else:key(KEY_L)
 await snap("receive")
 check(g.state=="tuner" and g.options.language==0,"start in standard Chinese")
 for loc in 4:
  key(KEY_1+loc)
  var lang=g.tuner.LOCALES[loc]
  var list=g.tuner.catalog[lang]
  check(g.options.language==loc and g.sound.locale==lang,"select "+lang)
  check(g.sound.dictionary.size()==70 and g.archive.envelopes.size()==16,"voice index "+lang)
  var matches=true
  var correct=true
  var fallback=0
  for cue in g.sound.dictionary:
   var text=g.sound.words(cue)
   if loc>0 and text!=g.tuner.text[lang][cue]:correct=false
   var s=g.sound.clip(cue)
   var spoken=loc>0 and list.files.has(cue)
   var len_sec=list.files.get(cue,g.sound.dictionary[cue][1])
   var src=("res://radio/"+lang+"/"+cue+".ogg") if spoken else "res://audio/"+cue+".wav"
   if not s or s.resource_path!=src or absf(s.get_length()-len_sec)>.05:matches=false
   if loc>0 and not spoken:fallback+=1
  check(correct,"all lines "+lang)
  check(matches,"audio paths and timing "+lang+" fallback="+str(fallback))
  for p in 3:
   if win:check(choose_button("tune_person_"+str(p)),"hit role "+str(p))
   else:g.execute("tune_person_"+str(p))
   await get_tree().process_frame
   check(g.tuner.player.playing and g.tuner.peaks.size()==124 and g.tuner.speaker==p,"play sample "+lang+str(p))
   check(g.tuner.player.stream==g.sound.clip(g.tuner.active_line) and g.tuner.SPEAKERS[p]==g.sound.speaker_of(g.tuner.active_line),"role match "+lang+str(p))
   if (loc==3 and p==0) or (loc!=3 and p==1):await snap("dialect_"+lang)
  check(g.profile.tapes==0,"preview does not unlock tapes "+lang)
 key(KEY_TAB)
 check(g.options.caption_lang==1 and g.sound.locale=="yue" and g.sound.words("she0")==g.sound.dictionary["she0"][0],"standard subtitles and Cantonese audio")
 key(KEY_TAB);key(KEY_TAB);key(KEY_TAB);key(KEY_TAB)
 check(not g.options.subtitles,"subtitles off")
 key(KEY_TAB)
 check(g.options.subtitles and g.options.caption_lang==0,"follow audio again")
 key(KEY_ESCAPE)
 check(g.state=="menu" and not g.tuner.player.playing and FileAccess.file_exists(g.qa_slot),"save exit and stop preview")
 g.options=g.start_opt.duplicate();g.apply_options()
 g.read_profile();g.apply_options()
 check(g.options.language==3 and g.sound.locale=="yue","load saved dialect from disk")
 g.execute("new")
 for i in 83:g.run(.016667)
 await snap("release_play")
 check(g.state=="play","campaign start with localized assets")
 g.pause_game()
 g.execute("settings")
 await snap("release_settings")
 if win:check(choose_button("tuner"),"open from paused settings")
 else:g.execute("tuner")
 key(KEY_2);key(KEY_TAB);key(KEY_ESCAPE)
 check(g.state=="settings" and g.options.caption_lang==1 and g.options.language==1,"settings remembers subtitle language")
 g.execute("back")
 check(g.state=="pause","return to pause")
 g.unpause()
 check(g.state=="play" and not g.sound.paused,"resume after changing voice")
 g.home()
 g.archive.receive(g,"he1")
 g.execute("archive")
 g.archive.choose(g,1)
 await snap("release_archive")
 check(g.archive.slot==1 and g.archive.have(g,1) and g.sound.speech.stream==g.sound.clip("he1"),"play archive in selected voice")
 g.execute("back")
 DirAccess.remove_absolute(slot)
 g.qa_slot=""
 done("TUNER" if fail==0 else "FAILURE")
