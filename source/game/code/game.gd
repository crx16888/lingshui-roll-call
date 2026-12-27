extends "res://code/mission.gd"
const Hud=preload("res://code/hud.gd")
const SLIDERS={"sensitivity":[.2,2.6,.05],"fov":[53.,87.,1.],"shake":[0.,1.,.05],"volume":[0.,1.,.05],"music":[0.,1.,.05],"brightness":[.64,1.57,.03]}
var winter
func enter_winter(id=-1):
 if winter!=null:return
 winter=preload("res://winter/play.gd").new()
 add_child(winter)
 winter.setup(self,id)
var hud
var webmaps=preload("res://code/webmaps.gd").new()
var screen_shader:ShaderMaterial
var finish_shader:ShaderMaterial
var drag_key=""
var probing_event=false
var start_opt={}
var confirm_mode="story"
var origin_state="menu"
var cue_started=false
var exiting=false
var initialized=false
var actual_ticks=0.
var light_accum=0.
var profile_dirty=false
var task
var pausing=false
var delay_capture=.0
var transition=0.
var ready_at=0
var has_focus=true
var test_args=[]
var menu_motion=0.
var site_mode="survival"
var overview
var gallery=preload("res://code/photograph.gd").new()
var origin_scenic={}
func scenic_gate():
 if not overview or not overview.walking:return -1
 var p=overview.foot
 if p.distance_to(Vector2(262.,312.))<63.:return 0
 if p.distance_to(Vector2(264.5,482.))<62.:return 4
 if p.distance_to(Vector2(-189.,-192.))<64.:return 1
 if p.distance_to(Vector2(463.,509.5))<92.:return 2
 return -1
func visit_detail():
 var site=scenic_gate()
 if site<0:return
 if webmaps.require_map(self,site,visit_detail):return
 var previous={"foot":overview.foot,"angle":yaw,"tilt":pitch,"hour":overview.hour,"miles":overview.miles,"index":overview.index}
 begin("photo",false,site)
 origin_scenic=previous
 if previous.hour>0:world.set_day(false)
 task_tick(.0)
func leave_detail():
 if origin_scenic.is_empty():return
 var previous=origin_scenic.duplicate()
 begin("sky")
 overview.index=previous.index
 overview.land(self,previous.foot,previous.angle,previous.tilt)
 overview.miles=previous.miles
 overview.set_hour(self,previous.hour)
func start_here():
 var place=Vector2(position3.x,position3.z)
 var basis=Vector2(yaw,pitch)
 begin("survival",false,world.site)
 var at=world.safe_pos(place)
 if world.available(at):
  position3=world.world_point(at)
  camera_height=position3.y+1.64
  yaw=basis.x;pitch=basis.y
  motion(.001)
func select_site(mode):
 site_mode=mode
 state="site"
 mouse_for_state()
var stadium_map
var library_map
func activate_site(index):
 if overview:overview.visible=false
 if bridge_map:bridge_map.visible=false
 if library_map:library_map.visible=false
 if stadium_map:stadium_map.visible=false
 var current=bridge_map if index==1 else library_map if index==4 else stadium_map
 if not current:
  current=Campus.new()
  add_child(current)
  current.load_campus(index,plaza.env)
  current.setup_playfield(models)
  if index==1:bridge_map=current
  elif index==4:library_map=current
  else:stadium_map=current
 plaza.visible=false
 world=current
 world.visible=true
 world.env.fog_enabled=true
 camera.far=364.;camera.near=.014
var loading_mode="sky"
var sky_generation=0
func restore_plaza():
 if library_map:library_map.visible=false
 if stadium_map:stadium_map.visible=false
 if bridge_map:bridge_map.visible=false
 world=plaza
 if overview:overview.visible=false
 world.visible=true
 world.env.fog_enabled=true
 world.sky_material.set_shader_parameter("air",.0)
 camera.far=255.;camera.near=.014
 world.flash=.0;world.mat.set_shader_parameter("pulse",.0)
var open_spawn=0
var free_start=Vector2.INF
var free_yaw=.0
func fly_overview(mode="sky",restore=false):
 loading_mode=mode
 var battle=mode!="sky"
 if world!=plaza:restore_plaza()
 sky_generation+=1
 var epoch=sky_generation
 if not overview:
  overview=preload("res://code/overview.gd").new()
  overview.visible=false
  add_child(overview)
 state="loading"
 mouse_for_state()
 if not overview.done:
  if not overview.generating:overview.generate()
  while not overview.done:
   if exiting or epoch!=sky_generation:return
   await get_tree().process_frame
 overview.clear_equipment()
 world.set_day(true)
 world.env.fog_enabled=false
 world.sky_material.set_shader_parameter("air",1.)
 world.solar.shadow_enabled=false
 world.visible=false
 overview.visible=true
 if battle:
  world=overview
  camera.far=2875.;camera.near=.014
  if mode=="line":
   lastbus.configure(self,restore)
   mission_begin("line",restore)
   mouse_for_state();apply_options();return
  if mode=="wind":
   world.spawn=coda.AVENUE;world.index=6;world.where=6;world.site_name="银杏路"
   world.walking=true;world.spawn_yaw=.074
   mission_begin("wind",restore)
   world.set_hour(self,2 if people==3 else 1)
   mouse_for_state();apply_options();return
  var initial=world.STOPS[open_spawn]
  var delta=initial[1]-initial[0]
  var free=free_start!=Vector2.INF
  world.spawn=world.nearby(free_start if free else initial[0])
  if world.spawn==Vector2.INF:world.spawn=world.STOPS[0][0]
  world.spawn_yaw=free_yaw if free else atan2(-delta.x,-delta.y)
  world.index=open_spawn;world.walking=true
  world.where=world.closest(world.spawn)
  world.site_name=world.SCENES[world.where] if world.where>=0 else "凌水主校区"
  mission_begin("survival")
  world.set_hour(self,world.hour if free else 0)
  mouse_for_state()
  apply_options()
  return
 playmode="sky"
 elapsed=.0
 reset_combat()
 mappressed=false
 gun.visible=false
 camera.far=4600.;camera.near=.79
 overview.miles=.0;overview.show_view(self,0)
 overview.set_hour(self,0)
 state="play";intro_flash=.0
 mouse_for_state()
func _ready():
 ready_at=Time.get_ticks_msec()
 test_args=OS.get_cmdline_user_args()
 auto_test=test_args.has("--winter-checks") or test_args.has("--hands") or test_args.has("--line") or test_args.has("--sequence") or test_args.has("--qa") or test_args.has("--walkthrough") or test_args.has("--soak") or test_args.has("--checks") or test_args.has("--tour") or test_args.has("--gallery") or test_args.has("--model-qa") or test_args.has("--bridge") or test_args.has("--cards") or test_args.has("--waves") or test_args.has("--stadium") or test_args.has("--shots") or test_args.has("--lap") or test_args.has("--roam") or test_args.has("--wide") or test_args.has("--hours") or test_args.has("--coda") or test_args.has("--stills") or test_args.has("--books") or test_args.has("--details")
 get_tree().auto_accept_quit=false
 options.brightness=1.
 start_opt=options.duplicate()
 read_profile()
 # Voice-specific sharing links only change the broadcast channel, never progression.
 for item in test_args:
  if item.begins_with("--voice="):
   var requested=tuner.LOCALES.find(item.trim_prefix("--voice="))
   if requested>=0:
    options.language=requested
    options.caption_lang=0
    options.subtitles=true
 window_init()
 build_game()
 var layer=CanvasLayer.new()
 add_child(layer)
 var glass=ColorRect.new()
 screen_shader=ShaderMaterial.new()
 screen_shader.shader=preload("res://shaders/glass.gdshader")
 glass.size=Vector2(1600,900)
 glass.mouse_filter=Control.MOUSE_FILTER_IGNORE
 glass.material=screen_shader
 layer.add_child(glass)
 hud=Hud.new()
 layer.add_child(hud)
 webmaps.init()
 hud.start(self)
 tuner.setup(self)
 apply_options()
 home()
 initialized=true
 get_window().size_changed.connect(rescale)
 for item in test_args:
  if not auto_test and item.begins_with("--winter="):enter_winter(int(item.get_slice("=",1))-1)
 if auto_test and test_args.has("--winter-checks"):
  var probe=load("res://winter/verify_winter.gd").new()
  add_child(probe);probe.call_deferred("prepare",self)
 elif auto_test and ResourceLoader.exists("res://code/verify.gd"):
  task=load("res://code/verify.gd").new()
  add_child(task)
  task.call_deferred("prepare",self,test_args)
 if webmaps.web!=null:webmaps.web.started(tuner.LOCALES[options.language])
 print("READY ",Time.get_ticks_msec()-ready_at,"ms ",RenderingServer.get_video_adapter_name()," ",get_window().size)
func window_init():
 if DisplayServer.get_name()=="headless" or OS.has_feature("web"):return
 var win=get_window()
 var rect=DisplayServer.screen_get_usable_rect(win.current_screen)
 if rect.size.x>1000 and rect.size.y>660:win.min_size=Vector2i(880,495)
 if not full() and (not auto_test or test_args.has("--stock")) and win.size==Vector2i(1408,792):
  var k=maxi(30,floori(minf(rect.size.x*.855/32.,rect.size.y*.866/18.)))
  win.size=Vector2i(32*k,18*k)
  win.position=rect.position+(rect.size-win.size)/2
func rescale():
 if not is_instance_valid(world):return
 var dim=get_window().size
 var maxw=[1280.,1600.,2080.][options.quality]
 var width=minf(float(dim.x),float(dim.y)*16./9.)
 get_viewport().scaling_3d_scale=clampf(maxw/maxf(1.,width),.36,1.)
func full():
 return get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]
func switch_full():
 get_window().mode=Window.MODE_WINDOWED if full() else Window.MODE_FULLSCREEN
func apply_options():
 tuner.apply(self)
 sound.audio_scale=options.volume
 sound.score_scale=options.music
 world.env.adjustment_brightness=options.brightness
 get_viewport().msaa_3d=Viewport.MSAA_DISABLED
 if RenderingServer.get_current_rendering_method()!="gl_compatibility":
  get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if options.quality>0 else Viewport.SCREEN_SPACE_AA_DISABLED
 world.env.glow_enabled=options.quality>=1
 rescale()
func mouse_for_state():
 if webmaps.web!=null:webmaps.web.setState(state,playmode)
 if not auto_test:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if state=="play" else Input.MOUSE_MODE_VISIBLE
  Engine.max_fps=90 if state in ["play","ending"] else 30
 if hud:
  hud.kb=0;hud.mouse=true;hud.spots.clear()
 drag_key=""
 delay_capture=.13
func home():
 if winter!=null:
  winter.end_session();winter=null
 lap.hide();coda.hide();lastbus.hide()
 sky_generation+=1
 restore_plaza()
 state="menu";sound.clear();vfx.clear()
 for a in foes:a.queue_free()
 foes.clear()
 gun.visible=false;torch.visible=false;world.set_day(false);world.reset_props(false,false)
 menu_motion=0.;end_timer=0.;free_hide=false;use_flashlight=false
 intro_flash=.0;ouch=0.;heal_fx=0.;health=100.;mappressed=false;combat=0.
 world.flash=.0;world.mat.set_shader_parameter("pulse",.0)
 position_menu()
 mouse_for_state()
func position_menu():
 var x=sin(menu_motion*.117)*2.35
 camera.position=Vector3(-11.+x,1.78+sin(menu_motion*.23)*.19,-25.8+cos(menu_motion*.142)*1.83)
 camera.look_at(Vector3(-15.86+x*.38,6.1+sin(menu_motion*.11)*.29,-64.))
 camera.fov=54.
func begin(mode,load_saved=false,site=0):
 if OS.has_feature("web"):
  var dest=3 if mode in ["line","sky","wind"] else 1 if mode=="relay" else 2 if mode in ["lap","finale"] else int(site) if mode in ["photo","survival"] else 0
  if webmaps.require_map(self,dest,begin.bind(mode,load_saved,site)):return
 gallery.toast=.0
 origin_scenic={}
 coda.hide();lap.hide();lastbus.hide()
 if mode=="sky":
  fly_overview()
  return
 if mode in ["wind","line"] or (mode=="survival" and int(site)==3):
  fly_overview(mode,load_saved)
  return
 if mode in ["lap","finale"]:activate_site(2)
 elif mode=="relay":activate_site(1)
 elif int(site)>0 and mode in ["photo","survival"]:activate_site(int(site))
 else:restore_plaza()
 mission_begin(mode,load_saved)
 mouse_for_state()
 apply_options()
func pause_game():
 if winter!=null:
  if state=="play":winter.pause()
  return
 if state!="play":return
 state="pause";clear_buttons();mappressed=false
 sound.freeze(true);mouse_for_state()
func unpause():
 clear_buttons()
 sound.freeze(false);state="play";mouse_for_state()
func ask_restart(mode):
 if not save_at(mode).is_empty():
  confirm_mode=mode
  origin_state=state
  state="confirm"
  mouse_for_state()
 else:begin(mode,false,world.site)
func option(key:String,step=1,frac=-1.):
 if key=="full":
  switch_full();return
 if key=="quality":options[key]=posmod(int(options[key])+step,3)
 elif SLIDERS.has(key):
  var limits=SLIDERS[key]
  var v=options[key]+step*limits[2] if frac<0 else lerpf(limits[0],limits[1],clampf(frac,.0,1.))
  options[key]=clampf(snappedf(v,limits[2]),limits[0],limits[1])
 elif options.has(key):options[key]=not options[key]
 apply_options()
func execute(key:String,move=1,mouse_pos=-1.):
 if key=="winter":enter_winter();return
 if key.is_empty() or exiting:return
 if state=="streaming":
  webmaps.button(self,key)
  return
 if state=="tuner":
  tuner.execute(self,key,move)
  return
 if key=="tuner" and state in ["menu","settings"]:
  tuner.open(self)
  return
 if key.begins_with("channel_"):
  archive.turn(self,key.trim_prefix("channel_").to_int());return
 if key.begins_with("track_"):
  archive.choose(self,key.trim_prefix("track_").to_int());return
 if key.begins_with("district_"):
  open_spawn=clampi(int(key.trim_prefix("district_")),0,8);free_start=Vector2.INF
  begin("survival",false,3)
  return
 if key.begins_with("bind_"):
  bindings.listening=int(key.trim_prefix("bind_"))
  bindings.feedback=""
  sound.fx("clack",-19.)
  return
 if key.begins_with("opt_"):
  var opt=key.trim_prefix("opt_")
  if mouse_pos>=0 and SLIDERS.has(opt):
   drag_key=opt
   adjust_drag(mouse_pos)
  else:option(opt,move)
  sound.fx("clack",-21.,1.1)
  return
 sound.fx("choose",-13.)
 match key:
  "difficulty":
   difficulty=posmod(difficulty+move,3)
   write_profile()
  "exit":shutdown()
  "new":ask_restart("story")
  "archive":archive.open(self)
  "campaign":
   var mode=STORY_ORDER[main_chapter()]
   begin(mode,not save_at(mode).is_empty())
  "chapters":
   if state!="menu":home()
   state="chapters";mouse_for_state()
  "wind","finale","relay":begin(key,not save_at(key).is_empty())
  "lap":begin("lap")
  "line":begin("line",not lastbus.saved.is_empty())
  "arena":select_site("survival")
  "walk":select_site("photo")
  "site_a":begin(site_mode)
  "site_b":begin(site_mode,false,1)
  "site_c":begin(site_mode,false,2)
  "site_d":begin(site_mode,false,4)
  "site_open":state="district";mouse_for_state()
  "sky":begin("sky")
  "resume_save":begin("story",not checkpoint.is_empty())
  "retry":begin(playmode,not active_save().is_empty())
  "assist_retry":
   if not active_save().is_empty():
    var save=active_save()
    save.assistance=true
    write_profile()
    begin(playmode,true)
  "restart":ask_restart(playmode)
  "yes":begin(confirm_mode,false,world.site)
  "cancel":
   state=origin_state;mouse_for_state()
  "home":home()
  "photos":gallery.show(self)
  "keys":
   state="keys";bindings.listening=0;bindings.feedback=""
   mouse_for_state()
  "reset_keys":
   bindings.reset()
   bindings.feedback="已恢复默认键位"
  "default":
   options=start_opt.duplicate();apply_options()
  "back":
   write_profile()
   if state=="archive":archive.stop(self);state="menu";mouse_for_state()
   elif state in ["site","chapters"]:state="menu";mouse_for_state()
   elif state=="district":state="site";mouse_for_state()
   elif state=="keys":state="settings";bindings.listening=0;mouse_for_state()
   elif state=="pause":unpause()
   elif state=="confirm":state=origin_state;mouse_for_state()
   else:state=mode_before;mouse_for_state()
  "settings","credits","help":
   mode_before=state
   state=key;mouse_for_state()
  "ack":
   if state=="ending" and playmode=="finale":coda.answer(self);return
   if state=="ending" and playmode=="story" and end_timer>ROLL_WAIT and not player_ack:
    player_ack=true;end_timer=0.
    sound.speak("control10",true)
    sound.fx("ping",-14.)
func adjust_drag(x):
 if drag_key=="":return
 var x0=1072. if drag_key=="brightness" else 305.
 option(drag_key,1,clampf((x-x0)/263.,0.,1.))
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST:shutdown()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
  has_focus=false
  if initialized and (not auto_test or probing_event):pause_game()
 elif what==NOTIFICATION_APPLICATION_FOCUS_IN or what==NOTIFICATION_WM_WINDOW_FOCUS_IN:has_focus=true
func shutdown():
 if exiting:return
 exiting=true
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if initialized:
  write_profile()
  sound.clear()
  if winter!=null:
   winter.radio.voice.stop();winter.radio.wind.stop();winter.radio.music.stop()
  coda.hide();lastbus.hide()
  for a in sound.loops.values():a.stop()
  await get_tree().create_timer(.25).timeout
 get_tree().quit()
func _input(event):
 if not initialized or exiting or (auto_test and not probing_event):return
 handle(event)
func handle(e):
 if winter!=null and winter.handle(e):return
 if state=="menu" and e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode==KEY_K or e.keycode==KEY_K):
  enter_winter();return
 if e is InputEventMouseMotion:
  if state=="play":
   if delay_capture<=0. and not mappressed:
    if playmode=="sky":overview.manual(self)
    camera_turn(e.screen_relative)
  else:
   hud.mouse=true
   if drag_key!="":adjust_drag(e.position.x)
  return
 if e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:drag_key=""
  if state!="play":
   if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
    var id=hud.clicked(e.position)
    if id!="":execute(id,1,e.position.x)
   return
  if mappressed:
   if not e.pressed:
    if e.button_index==MOUSE_BUTTON_LEFT:shoot_input=false
    if e.button_index==MOUSE_BUTTON_RIGHT:aim_input=false
   return
  match e.button_index:
   MOUSE_BUTTON_LEFT:
    if playmode in ["sky","photo"]:
     if e.pressed and delay_capture<=.0:gallery.capture(self)
     return
    if e.pressed and delay_capture<=.0:shot_pressed()
    elif not e.pressed:shoot_input=false
   MOUSE_BUTTON_RIGHT:
    if options.ads_toggle:
     if e.pressed:aim_input=not aim_input
    else:aim_input=e.pressed
   MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
    if e.pressed and wheel_lock<=0.:
     if playmode=="sky":overview.go_to(self,overview.index+(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1))
     else:select_weapon(posmod(gun_id+(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1),USP.size()))
     wheel_lock=.36
  return
 if not e is InputEventKey or e.echo:return
 var k=e.physical_keycode if e.physical_keycode!=0 else e.keycode
 if (k==KEY_F11 or (k==KEY_ENTER and e.alt_pressed)) and e.pressed:switch_full();return
 if e.pressed and (e.meta_pressed or e.ctrl_pressed):return
 if state=="keys" and bindings.listening!=0:
  if e.pressed:bindings.capture(k);sound.fx("choose",-17.)
  return
 if state=="streaming" and e.pressed:
  if k==KEY_ESCAPE:execute("back")
  elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:execute("stream_next")
  return
 if state=="tuner" and e.pressed:
  tuner.press(self,k)
  return
 if state=="archive" and e.pressed:
  if k==KEY_ESCAPE:execute("back")
  elif k>=KEY_1 and k<=KEY_4:archive.turn(self,k-KEY_1)
  elif k in [KEY_LEFT,KEY_RIGHT]:archive.turn(self,archive.page+(1 if k==KEY_RIGHT else -1))
  elif k in [KEY_UP,KEY_DOWN,KEY_TAB]:
   archive.stop(self)
   archive.slot=4*archive.page+posmod(archive.slot+(1 if k!=KEY_UP else -1),4)
  elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:archive.choose(self,archive.slot)
  return
 if state=="chapters" and e.pressed and k>=KEY_1 and k<=KEY_4:
  execute(["resume_save","relay","wind","finale"][k-KEY_1]);return
 if state=="site" and e.pressed and k>=KEY_1 and k<=KEY_4:
  execute(["site_a","site_b","site_c","site_d"][k-KEY_1]);return
 if state=="district" and e.pressed and k>=KEY_1 and k<=KEY_9:
  execute("district_"+str(k-KEY_1));return
 if state=="loading":
  if k==KEY_ESCAPE and e.pressed:home()
  return
 if state=="play" and playmode=="sky" and k!=KEY_ESCAPE:
  if bindings.inverse.get(k)==KEY_C:aim_input=e.pressed
  if not e.pressed:return
  var action=bindings.inverse.get(k)
  if action==KEY_J:gallery.capture(self);return
  if k>=KEY_1 and k<=KEY_9 and action not in [KEY_W,KEY_S,KEY_A,KEY_D,KEY_E,KEY_Q,KEY_C,KEY_SHIFT,KEY_T,KEY_TAB,KEY_M,KEY_F,KEY_H,KEY_SPACE]:overview.go_to(self,k-KEY_1)
  elif action==KEY_M:mappressed=not mappressed
  elif action==KEY_E and overview.walking and not mappressed and not free_hide:visit_detail()
  elif action==KEY_F and overview.walking and not mappressed and not free_hide:
   free_start=overview.foot;open_spawn=overview.index;free_yaw=yaw
   begin("survival",false,3)
  elif action==KEY_TAB:overview.alternate(self)
  elif action==KEY_H:free_hide=not free_hide
  elif action==KEY_T:overview.next_hour(self)
  elif action==KEY_SPACE and overview.walking and overview.lift<=0.:overview.upward=4.3
  elif k==KEY_ENTER:overview.go_to(self,overview.index)
  return
 if state in ["play","ending"] and k!=KEY_ESCAPE:k=bindings.inverse.get(k,k if k in [KEY_ENTER,KEY_KP_ENTER,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN] else KEY_NONE)
 if not e.pressed:
  if k==KEY_J:shoot_input=false
  if k==KEY_C and not options.ads_toggle:aim_input=false
  if k==KEY_TAB:mappressed=false
  return
 if state=="menu" and k==KEY_L:execute("tuner");return
 if k==KEY_ESCAPE:
  if state=="play" and mappressed:mappressed=false
  elif state=="play":pause_game()
  elif state=="menu":pass
  elif state=="ending":end_clock=maxf(1.9,end_clock);ending_step(.01);state="victory";sound.cut();mouse_for_state()
  elif state in ["victory","dead"]:home()
  else:execute("back")
  return
 if state=="play" and mappressed and k not in [KEY_M,KEY_TAB]:return
 if state=="play" and playmode=="photo" and not free_hide and not mappressed:
  if k==KEY_E and not origin_scenic.is_empty():leave_detail();return
  if k==KEY_F:start_here();return
 if state=="ending" and k in [KEY_E,KEY_ENTER,KEY_SPACE]:
  execute("ack");return
 if state!="play":
  if k==KEY_UP or k==KEY_W:hud.move_select(-1)
  if k==KEY_DOWN or k==KEY_S or k==KEY_TAB:hud.move_select(1)
  if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
   if state=="menu" and hud.mouse:execute("campaign")
   else:execute(hud.focused())
  if k in [KEY_LEFT,KEY_RIGHT]:
   var step=1 if k==KEY_RIGHT else -1
   if state=="settings" and hud.focused().begins_with("opt_"):execute(hud.focused(),step)
   elif state=="menu":execute("difficulty",step)
   elif state in ["site","chapters"]:hud.move_select(step)
  return
 match k:
  KEY_1:select_weapon(0)
  KEY_2:select_weapon(1)
  KEY_3:select_weapon(2)
  KEY_J:
   if playmode=="photo":gallery.capture(self)
   else:shot_pressed()
  KEY_C:aim_input=not aim_input if options.ads_toggle else true
  KEY_G:quick_turn()
  KEY_V:melee()
  KEY_Q:throw_lure()
  KEY_R:begin_reload()
  KEY_SPACE:jump()
  KEY_F:
   if playmode=="photo":return
   use_flashlight=not use_flashlight
   torch.visible=use_flashlight
   sound.fx("clack",-14.)
  KEY_TAB,KEY_M:
   mappressed=not mappressed if k==KEY_M else true
   shoot_input=false;aim_input=false;queued_shot=0.
  KEY_H:
   if playmode=="photo":free_hide=not free_hide
  KEY_T:
   if playmode=="photo":world.set_day(not world.day)
func axes(dt):
 if Input.is_key_pressed(KEY_META) or Input.is_key_pressed(KEY_CTRL):
  clear_buttons()
  return
 var x=int(bindings.down(KEY_D))-int(bindings.down(KEY_A))
 var y=int(bindings.down(KEY_S))-int(bindings.down(KEY_W))
 wish=Vector2(x,y).normalized()
 use_input=bindings.down(KEY_E) and not mappressed
 sprint_input=bindings.down(KEY_SHIFT)
 var rx=int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT))
 var ry=int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP))
 if rx!=0 or ry!=0:camera_turn(Vector2(rx,ry)*dt*1020.)
func run(dt):
 if state=="play":
  if playmode=="sky":
   elapsed+=dt;wheel_lock-=dt
   overview.move_view(self,dt)
   overview.tick_sky(self,dt)
   return
  tick_fps(dt)
  if world.site==3:world.tick_sky(self,dt)
  if state=="play":task_tick(dt)
 elif state=="menu":
  menu_motion+=dt
  position_menu()
 elif state=="ending":ending_step(dt)
 elif state=="dead":
  end_timer+=dt
  camera.position.y=lerpf(camera.position.y,position3.y+.48,1.-exp(-dt*3.))
  camera.rotation.z=lerpf(camera.rotation.z,-.19,1.-exp(-dt*3.))
func _process(delta):
 if not initialized or exiting:return
 var dt=minf(.058,delta)
 if state=="streaming":webmaps.update()
 scene_time+=dt
 gallery.tick(dt)
 delay_capture=maxf(.0,delay_capture-dt)
 if winter!=null:
  winter.frame(dt);hud.queue_redraw();return
 if not auto_test:
  if state=="play":axes(dt)
  run(dt)
 if task and task.has_method("frame"):task.frame(dt)
 sound.background=not has_focus and not auto_test
 if coda.running and is_instance_valid(coda.gust_audio) and coda.gust_audio.stream_paused!=(state!="play"):coda.gust_audio.stream_paused=state!="play"
 if world.site==4:world.reading.frame(world,self)
 sound.environment(dt,world.site==4 and camera.position.z<-4.48)
 sound.dry_field=world.is_stadium or world.site in [3,4]
 sound.time_of_day=-1.
 if world.site==3 or (playmode=="sky" and overview):sound.time_of_day=overview.mix_time
 elif playmode=="photo" or sound.dry_field:sound.time_of_day=.0 if world.day else 2.
 sound.tick(dt,"photo" if state=="play" and playmode in ["photo","sky"] else state,combat)
 if state in ["play","ending"] and playmode in STORY_ORDER and sound.speech.playing:archive.receive(self,sound.speech_key)
 screen_shader.set_shader_parameter("pain",ouch if state=="play" else 0.)
 screen_shader.set_shader_parameter("critical",1. if health<31. and state=="play" else 0.)
 screen_shader.set_shader_parameter("healing",heal_fx if state=="play" else 0.)
 screen_shader.set_shader_parameter("storm",0. if world.day or world.is_stadium or world.site==4 else .24 if world.is_bridge else 1.)
 screen_shader.set_shader_parameter("menu",1. if state in ["menu","pause","dead","victory","tuner"] else 0.)
 screen_shader.set_shader_parameter("veil",.4 if state in ["pause","dead","victory","ending"] else .0)
 screen_shader.set_shader_parameter("fl",world.flash)
 hud.queue_redraw()
