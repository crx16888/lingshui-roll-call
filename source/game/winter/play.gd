extends Node3D
const S=preload("res://winter/story.gd")
const STORY=preload("res://winter/director.gd")
const SAVE="user://winter_06.cfg"
const SCENES=["hall","dining","cafe","street","studio","autumn","sea","gallery"]
var stroll=preload("res://winter/promenade.gd").new()
var dubbed=""
var exhibit=preload("res://winter/exhibit.gd").new()
var painter=preload("res://winter/ink.gd").new()
var radio=preload("res://winter/radio.gd").new()
var nav=preload("res://winter/navigation.gd").new()
var hand=preload("res://winter/hold.gd").new()
var book=preload("res://winter/keepsakes.gd").new()
var g
var b
var kit
var weather
var actors={}
var puzzle
var flags={}
var saved={}
var done={}
var slot=0
var shorts=false
var lvl=0
var night=false
var steps=[]
var idx=0
var key=""
var goal=""
var title=""
var ui=""
var before=""
var line=""
var by=""
var prompt=[]
var branch=""
var special=""
var clock=.0
var ui_time=.0
var intro=.0
var fade=.0
var tip=""
var duration=.0
var count=.0
var wait=.0
var flash=.0
var aim=Vector2.ZERO
var aligned=false
var fight=false
var quiet=false
var armed=false
var dead=false
var limit=.0
var attack=.0
var wavecount=0
var record_time=.0
var score=0
var taken=false
var pair=false
var image_saved=false
var report=""
var stored_camera
var free=false
var skip=false
var save_issue=false
func setup(game,chapter=-1):
 g=game
 var data=ConfigFile.new()
 if not g.auto_test and data.load(SAVE)==OK:
  read_saves(data)
 g.plaza.visible=false;g.playmode="winter";g.camera.far=343.
 g.camera.add_child(hand);hand.setup(g.models)
 add_child(radio);radio.setup(g)
 if chapter==7:portrait_studio()
 elif chapter<0:hub()
 else:begin(12 if chapter==6 else 11 if chapter==5 else clampi(chapter,0,4))
func read_saves(data):
 var choices=data.get_value("winter","choices",{})
 var entries=data.get_value("winter","steps",{})
 var finished=data.get_value("winter","complete",{})
 var ask=data.get_value("winter","peace",false)
 quiet=ask is bool and ask
 if choices is Dictionary:
  for id in ["study","invite","message","mistake","reply","channel","note","drink","side","paper","inscription","walk","tide","ocean","take0","take1","take2","partner"]:
   var item=choices.get(id)
   if item is int and item>=0 and item<=(3 if id=="drink" else 2):flags[id]=item
  # The original gallery saves have poses only. A missing face defaults
  # to the neutral expression when the corresponding portrait opens.
  for id in ["face0","face1","face2"]:
   var face=choices.get(id)
   if face is int and face>=0 and face<exhibit.FACES.size():flags[id]=face
  for id in ["dry","egg","fresh"]:
   if choices.get(id) is bool:flags[id]=choices[id]
  for id in ["chess","audio","draw","unfinished"]:
   var item=choices.get(id)
   if item is String and item.length()<=128:flags[id]=item
  if choices.get("pages") is Array:
   flags.pages=[]
   for val in choices.pages:
    if val is int and val>=0 and val<book.NOTES.size() and val not in flags.pages:flags.pages.append(val)
 for i in 13:
  var id=str(i)
  var cap=S.LONG[i].size() if i<5 else S.SHORT[i-5].size()
  if entries is Dictionary and entries.get(id) is int and entries[id]>=0 and entries[id]<cap:saved[id]=entries[id]
  if finished is Dictionary and finished.get(id) is bool and finished[id]:done[id]=true
func save_data():
 var f=ConfigFile.new()
 f.set_value("winter","choices",flags)
 f.set_value("winter","steps",saved)
 f.set_value("winter","complete",done)
 f.set_value("winter","peace",quiet)
 return f
func store_game():
 if g.auto_test:return
 var f=save_data()
 var dest=SAVE+".tmp"
 var err=f.save(dest)
 if err==OK:err=DirAccess.rename_absolute(ProjectSettings.globalize_path(dest),ProjectSettings.globalize_path(SAVE))
 save_issue=err!=OK
func end_session():
 g.sound.clear();g.vfx.clear()
 radio.voice.stop();radio.wind.stop();radio.music.stop()
 g.camera.environment=null
 g.camera.fov=g.options.fov
 g.playmode="story";g.camera.far=255.
 hand.visible=false;hand.queue_free()
 visible=false;queue_free()
func fx(name,volume=-8.):
 g.sound.fx("winter_"+name if name in ["bag","paper","card","snap","crunch"] else name,volume)
func toast(s,t=3.):
 tip=s;duration=t
func cut(pt,focus,fov=50.):
 if lvl==7:exhibit.focus_distance=pt.distance_to(focus)
 g.camera.position=pt
 g.camera.look_at(focus)
 g.camera.fov=fov
func look(pt):
 var d=pt-g.position3-Vector3.UP*1.64
 if Vector2(d.x,d.z).length()>.05:g.yaw=atan2(-d.x,-d.z)
 g.pitch=clampf(atan2(d.y,Vector2(d.x,d.z).length()),-.69,.28)
 g.camera.rotation=Vector3(g.pitch,g.yaw,0)
func warp(p):
 g.position3=b.world_point(b.safe_pos(b.xz(p)))
 g.jump_y=0.;g.jump_speed=0.;g.velocity3=Vector3.ZERO
 g.camera_height=1.64
 g.camera.position=g.position3+Vector3.UP*1.64
func teleport(mark):
 warp(b.marks[mark]);g.yaw=b.angles[mark];g.pitch=-.065
 g.camera.rotation=Vector3(g.pitch,g.yaw,0.)
func clear_fight():
 for a in g.foes:
  a.visible=false;a.queue_free()
 g.foes.clear()
 g.vfx.clear();g.clear_buttons()
 g.combat=0.;g.ouch=0.;g.lure_timer=.0;g.gun.visible=false;g.torch.visible=false
 g.use_flashlight=false;g.reload_dt=-1.;g.shot_flash=.0
 g.fire_kick=Vector2.ZERO;g.spring=Vector2.ZERO
 g.gun.landing=.0
 g.health=100.;g.pending_sounds.clear()
 fight=false;armed=false
func mount(n):
 stroll.clear()
 exhibit.leave()
 if b:
  b.visible=false;b.queue_free()
 actors.clear();clear_fight();radio.say("-")
 hand.show_item("")
 night=n
 b=preload("res://winter/build.gd").new()
 b.night=n;b.use_cull=lvl==3
 add_child(b)
 kit=load("res://winter/"+SCENES[lvl]+".gd").new()
 kit.build(b,n);b.finish()
 weather=preload("res://winter/weather.gd").new()
 weather.mount(b,g.camera,g.options.quality,lvl)
 b.spawn=b.xz(b.marks.start)
 g.world=b;g.reset_combat()
 g.gun.visible=false;g.apply_options();g.camera.far=343.
 g.elapsed=.0;g.hint="";g.bound_flash=.0;g.initial_tips=0.
 if lvl>=6:kit.sunset(weather,g.camera)
 radio.coast(lvl>=6)
 if lvl==5:
  weather.env.fog_light_color=Color("ffe4bc")
  weather.sun.light_color=Color("ffcd83")
  weather.sun.rotation_degrees.x=-19.
  weather.env.ambient_light_color=Color("e5ceaa")
  for node in b.get_children():
   if node is MultiMeshInstance3D and node.material_override==weather.mat:node.visible=false
 actors_for_scene()
 teleport("room" if n and lvl==0 else "spawn_night" if n and lvl==3 else "start")
 weather.tick(b,g.position3,.01)
func friend(id,mark,name_key="",sit=false):
 if not b.marks.has(mark):return
 var a=preload("res://winter/friend.gd").new()
 b.add_child(a)
 a.position=b.marks[mark];a.rotation.y=b.angles[mark];a.setup(g.models,id,sit)
 if lvl>=6:a.wind=1.
 var shade=.73 if night and lvl!=4 else .94 if lvl>=6 else 1.
 # WebGL delivers a darker diffuse response than the native mobile renderer.
 if OS.has_feature("web"):
  shade*=1.47 if lvl>=6 else 1.21
  a.hair.set_shader_parameter("web_fill",1.)
 a.physiognomy.set_shader_parameter("shade",shade)
 actors[mark if name_key=="" else name_key]=a
 return a
func actors_for_scene():
 if lvl==7:
  exhibit.mount(self);return
 if lvl==0 and not night:friend(0,"lin","lin",true)
 if lvl in [1,2] and not night:
  friend(4,"vendor")
  if lvl==1:
   var z=friend(1,"zhao","zhao",true)
   z.position=Vector3(4.153,0,2.719);z.rotation.y=2.82
  else:
   var lin=friend(0,"lin")
   lin.rotation.y=.96
 if lvl==3:
  if night:friend(2,"nightzhou","zhou").wave=true
  else:
   if not shorts:
    friend(0,"lin").wave=true;friend(1,"zhao");friend(2,"zhou")
    for who in ["lin","zhao","zhou"]:
     var v=actors[who].position-Vector3(-168.22,0.,110.24)
     actors[who].rotation.y=atan2(v.x,v.z)
   friend(4,"owner")
   friend(4,"seller")
   friend(0,"walklin","date").wave=true
 if lvl>=4:
  friend(0,"lin");friend(1,"zhao");friend(2,"zhou");friend(3,"self").visible=false
  if lvl==6:
   actors.zhao.visible=false;actors.zhou.visible=false
   actors.lin.rotation.y=1.79
func pose_people(show_all):
 for k in actors:
  actors[k].visible=show_all and k!="self"
func panel(name):
 ui=name;ui_time=.0;wait=.0
 g.state="play" if ui=="" else "winter"
 g.clear_buttons();g.mappressed=false
 g.mouse_for_state()
 if ui!="":nav.follow=false
func hub():
 clear_fight();lvl=0;title="考完见";count=.0
 mount(false)
 cut(Vector3(.2,1.83,26.),Vector3(-7.7,4.88,-3.5),45.)
 panel("hub");intro=.0;fade=.73;duration=.0
func portrait_studio():
 # Preview mode has no checkpoint, dialogue or ending writes.
 slot=12;shorts=true;lvl=7;idx=0;key="preview"
 title="镜头之外";steps=S.SHORT[7]
 mount(false)
 intro=.0;fade=.0;flash=.0;duration=.0;count=.0
 stroll.clear()
 exhibit.preview(self)
func begin(id,reset=false):
 slot=id;shorts=id>=5;lvl=id-5 if shorts else id
 steps=S.SHORT[lvl] if shorts else S.LONG[lvl]
 title=S.SHORTS[lvl] if shorts else S.TITLES[lvl]
 idx=0 if reset else clampi(int(saved.get(str(slot),0)),0,steps.size()-1)
 score=0;clock=.0;free=false;count=.0;duration=.0;report="";taken=false;pair=false;dead=false;skip=false
 load_point()
func time_changed():
 if shorts:return lvl==4
 return idx>=[8,7,7,12,0][lvl]
func load_point():
 var n=time_changed()
 if lvl==4:n=true
 mount(n)
 if lvl==0 and idx==7:teleport("upper")
 if shorts and lvl==0:teleport("room")
 if shorts and lvl==3:teleport("spawn_night")
 if lvl==4 and idx in [3,4,5] and not shorts:pose_people(false)
 intro=4.35;fade=.84
 task()
 if idx>0 and not (idx==[8,7,7,12,0,0,0,0][lvl] or (lvl==0 and idx==7)):
  var old=steps[idx-1][1]
  if lvl==3 and not night:
   var previous=kit.path().get(old,[b.xz(b.marks[old])])
   warp(b.world_point(previous[-1]))
  elif lvl==0 and key=="escape":teleport("lower")
  else:warp(b.marks[old])
  look(b.marks[goal]+(Vector3.UP*1.34 if key=="portrait" else Vector3.ZERO))
  nav.set_goal(self)
func task():
 key=steps[idx][0];goal=steps[idx][1]
 special="";branch="";aligned=false;duration=.0
 if not shorts and time_changed()!=night:
  mount(true);fade=1.;intro=4.5
 if key=="charge":teleport("upper");fade=.93
 if key=="tripod":
  pose_people(true);fade=1.;intro=3.7
 panel("")
 g.velocity3=Vector3.ZERO
 g.camera.fov=g.options.fov
 g.camera.position=g.position3+Vector3.UP*1.64
 g.camera.rotation=Vector3(g.pitch,g.yaw,0.)
 nav.set_goal(self)
 var obj={"pay":"ticket","pickup":"ticket","bonus":"pancake","deliver":"pancake","seat":"coffee","chess":"coffee","ask":"recorder","stairs":"recorder","charge":"recorder","write":"print","detour":"print","fruit":"print","align":"print","tape":"recorder","listen":"recorder","reply":"card","waves":"recorder","span":"recorder"}.get(key,"")
 if lvl==2 and flags.get("drink",0)==3:obj=""
 hand.show_item(obj)
 if obj=="coffee":hand.set_drink(int(flags.get("drink",0)))
 if lvl==0:
  if idx>4 or key=="reply":reveal()
  if not shorts:
   var pen=b.get_node_or_null("HallPen")
   if pen:pen.visible=not key in ["charge","stairs","ask","relay","escape"]
   var fruit=b.get_node_or_null("HallOrange")
   if fruit:fruit.visible=not (flags.get("study")==0 and idx>=4)
   var chalk=b.get_node_or_null("HallChalk")
   if chalk and idx>=6:chalk.text="f (a)   =   f (b)"
 if lvl==3 and key in ["shop","prints","write","detour","fruit"]:
  for k in ["lin","zhao","zhou"]:
   if actors.has(k):actors[k].visible=false
 if key=="fruit":
  actors.date.wave=false
  actors.date.rotation.y=.44
 if lvl==7:exhibit.prepare(self)
 if lvl==6:
  var ready=key in ["shutter","seaframe"]
  for who in ["zhao","zhou"]:actors[who].visible=ready and int(flags.get("ocean",1))!=0
  actors.lin.wave=key=="reunion"
  actors.lin.rotation.y=b.angles.lin if ready else 1.70
  if key=="seaframe":look(b.marks.self+Vector3.UP*1.32)
 if key=="portrait":
  pose_people(true)
  count=10.;radio.say("zhao5");look(b.marks.self+Vector3.UP*1.34)
 if key in ["replay","number","pod","align","battery","tripod"]:
  radio.say({"replay":"studio0","number":"zhao2","pod":"studio3","align":"studio4","battery":"zhao4","tripod":"studio6"}[key])
 stroll.begin(self)
 saved[str(slot)]=idx
 store_game()
func next(skip_count=1):
 idx+=skip_count
 if idx>=steps.size():finish();return
 task()
func finish():
 clear_fight()
 hand.show_item("")
 saved.erase(str(slot));done[str(slot)]=true
 store_game()
 panel("summary");fx("ping",-13.)
func reveal():
 var glass=b.get_node_or_null("HallFrost")
 if glass:glass.material_override.set_shader_parameter("trace",1.)
func dialogue(id,who,words,choices=["继续"],vo="",tag=""):
 dubbed=vo
 by=who;line=words;branch=id;prompt=choices;special=tag
 if vo!="":
  radio.say(vo)
  if words=="":line=radio.caption
 panel("talk")
func minigame(which):
 puzzle=load("res://winter/puzzles.gd").new()
 puzzle.start(which)
 panel("puzzle")
func interact():
 if fight:return
 if not nav.close(self):
  if hand.item!="":use_hand()
  else:toast("靠近标记再互动　 ·　 "+guide_label()+" 自动走过去",1.9)
  return
 nav.follow=false;g.velocity3=Vector3.ZERO;g.clear_buttons()
 stroll.arrive(self)
 for actor in actors.values():actor.gait.reset(actor)
 if lvl==7:exhibit.start(self)
 else:STORY.start(self,key)
func use_hand():
 if hand.using or hand.item=="":return
 hand.use()
 if hand.item=="recorder" and ui=="":
  radio.say("lin5" if key=="ask" else "studio5" if lvl==4 else "lin0")
 fx({"pancake":"crunch","coffee":"bag","recorder":"clack","ticket":"card"}.get(hand.item,"paper"),-12.)
func prepare_fight(seconds):
 pose_people(false)
 hand.show_item("")
 panel("");fight=true;armed=not quiet;limit=seconds;attack=0.;wavecount=0
 g.health=100.;g.guard=1.4;g.ouch=.0;g.note_time=.0
 g.mag=[12,5,24];g.bag=[72,24,72];g.throwable=2;g.gun_id=2
 g.gun.select(2);g.gun.visible=armed;g.ready_timer=.24;g.reload_dt=-1.
 g.velocity3=Vector3.ZERO
 g.camera.position=g.position3+Vector3.UP*1.64;g.camera.fov=g.options.fov
 var f="spawn1" if lvl==1 else "foe0"
 look(b.marks[f]+Vector3.UP*1.24)
 if quiet:limit=4.
 if flags.get("egg",false):g.guard+=2.5
 fade=.55
func defend(dt):
 if g.state=="dead":
  dead=true;clear_fight();panel("failed");return
 limit-=dt;attack-=dt
 if attack<=0 and armed:
  var points=["spawn1","spawn2","spawn3","spawn4","spawn5","spawn6"] if lvl==1 else ["foe0","foe1","foe2","foe3","foe4","foe5","foe6","foe7"]
  for i in (2 if wavecount%2==0 else 1):
   if g.enemies_active>=8:break
   var point=b.marks[points[(wavecount*3+i)%points.size()]]
   if point.distance_to(g.position3)<2.6:continue
   g.spawn_enemy(1 if wavecount%3==2 and i==0 else 0,b.xz(point),true)
  attack=[4.7,3.6,2.7][g.difficulty];wavecount+=1
 if limit<=0.:
  score+=g.kills;g.kills=0;clear_fight();fade=.58;fx("acquire")
  if lvl==0:radio.say("studio2")
  if lvl==1:radio.say("studio3")
  if lvl==4 and key=="transmit":radio.say("studio5")
  next()
var solo=false
var lens=0
var pan=.0
func sea_camera():
 var fovs=[[45.,38.,34.],[43.,32.,23.],[36.,26.,19.]]
 var focus=actors.lin.position if solo else (actors.lin.position+actors.self.position)*.5
 var tight=lens*.5
 var dist=1.37 if solo else 2.51 if pair else 4.95
 var height=lerpf(1.44,1.516,tight) if solo else lerpf(1.28,1.454,tight) if pair else lerpf(1.02,1.238,tight)
 var eye=focus+Vector3(-.21 if solo else -.29 if pair else -.66,1.527 if solo else 1.48 if pair else 1.3,dist).rotated(Vector3.UP,pan)
 var focus_point=focus+Vector3(.068 if solo else .0,height,.0)
 cut(eye,focus_point,fovs[2 if solo else 1 if pair else 0][lens])
 for k in actors:
  var a=actors[k]
  a.frozen=false
  if not a.visible:continue
  a.relaxed=solo or pair
  var towards=a.position-eye
  a.rotation.y=atan2(towards.x,towards.z)+(0.14 if k=="lin" else -.06)
  a.tick(.67,eye);a.frozen=true
func portrait(two=false,one=false):
 solo=one
 lens=0;pan=.0
 count=.0;pair=two;taken=true;image_saved=false
 hand.show_item("")
 for k in actors:
  var a=actors[k]
  a.visible=(k=="lin") if solo else (not two or k in ["lin","self"])
  a.frozen=false;a.posing=true
  if lvl==6:
   a.rotation.y=b.angles[k]
   a.position=b.marks[k]
   if two and k in ["lin","self"]:a.position.x+=.116 if k=="lin" else -.116
 var focus=Vector3.ZERO
 for k in ["lin","self"]:focus+=actors[k].position*.5
 var eye=b.marks.photo
 if two:eye=eye.lerp(Vector3(focus.x,eye.y,focus.z),.377)
 if lvl==6:
  sea_camera()
  flash=.25;fx("snap",-5.);panel("album");return
 cut(eye,focus+Vector3.UP*(1.28 if lvl==5 else 1.49 if two else 1.432),35. if two else 30.5)
 for a in actors.values():
  a.tick(.57,eye);a.frozen=true
 flash=.27;fx("snap",-5.);panel("album")
func checkpoint():
 if ui=="failed" or ui=="pause":
  g.sound.freeze(false)
  free=false
  load_point()
func pause():
 if ui=="pause":unpause();return
 if ui in ["hub","summary","failed"]:return
 if ui=="puzzle":puzzle.dragging=false
 before=ui;stored_camera=[ui_time,wait]
 g.sound.freeze(true);panel("pause")
func unpause():
 g.sound.freeze(false);panel(before);ui_time=stored_camera[0];wait=stored_camera[1]
func choose(id):
 if id=="" or wait>0.:return
 if id=="home":g.home();return
 if id=="notes":book.open(self,true);return
 if ui=="notes":book.action(self,id);return
 if id=="hub":
  g.sound.freeze(false);hub();return
 if id.begins_with("slot"):begin(int(id.substr(4)));return
 if id=="peace":quiet=not quiet;store_game();fx("clack");return
 if id=="resume":unpause();return
 if id=="retry":checkpoint();return
 if id=="restart":
  g.sound.freeze(false);begin(slot,true);return
 if id=="assist":
  unpause()
  if ui=="" and not fight:nav.nearby(self)
  return
 if id=="opt":g.execute("settings");return
 if id=="open":g.gallery.show(g);return
 if id=="next":
  begin((slot+1)%13);return
 if id=="save":
  if g.gallery.writing or exhibit.pending:return
  g.gallery.capture(g);image_saved=true;return
 if lvl==7 and ui=="album":exhibit.action(self,id);return
 if id=="group":portrait(false);return
 if id=="solo":portrait(false,true);return
 if id=="lens":
  lens=(lens+1)%3;sea_camera();fx("clack",-18.);return
 if id=="pair":portrait(not pair);return
 if id=="retake":
  for a in actors.values():a.frozen=false;a.posing=false;a.relaxed=false;a.wave=false
  actors.self.visible=false;pose_people(true)
  idx=6 if lvl==4 else 3 if lvl==6 else 2
  if lvl==6:
   for who in actors:actors[who].position=b.marks[who]
  task();return
 if id=="finish":finish();return
 if id=="aim":aim=Vector2.ZERO;aligned=true;return
 if id=="snap":shoot_photo();return
 if id.begins_with("a") and ui=="talk":
  var i=int(id.substr(1))
  if i<0 or i>=prompt.size():return
  fx("clack",-20.)
  if lvl==7:exhibit.answer(self,branch,i)
  else:STORY.answer(self,branch,i)
func shoot_photo():
 if aim.length()>15.:
  toast("两条檐线还没重合，按空格自动校正",2.6);return
 flash=.2;fx("snap",-6.)
 actors.zhou.wave=true
 next()
func guide_key():
 for k in [KEY_X,KEY_B,KEY_N,KEY_Z,KEY_P,KEY_Y,KEY_U,KEY_O,KEY_I,KEY_L,KEY_K,KEY_F6]:
  if not g.bindings.inverse.has(k):return k
 return KEY_F7
func guide_label():
 return OS.get_keycode_string(guide_key())
func handle(e):
 if exhibit.pending:return true
 if g.state in ["settings","keys","tuner","credits"]:return false
 var play=ui==""
 var pressed=e is InputEventKey and e.pressed and not e.echo
 var k=(e.physical_keycode if e.physical_keycode!=0 else e.keycode) if pressed else 0
 if pressed and (k==KEY_F11 or (k==KEY_ENTER and e.alt_pressed)):return false
 if pressed and k==KEY_ESCAPE:
  if exhibit.studio:hub()
  elif ui=="notes":book.action(self,"close")
  elif ui=="hub":g.home()
  elif ui in ["summary","failed"]:hub()
  else:pause()
  return true
 if ui=="puzzle":
  puzzle.handle(g,e);return true
 if play:
  if e is InputEventMouseMotion:return false
  if e is InputEventMouseButton:
   if armed:return false
   if e.pressed and e.button_index==MOUSE_BUTTON_LEFT and g.delay_capture<=0.:interact()
   if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:use_hand()
   return true
  if not pressed:return not armed
  var a=g.bindings.inverse.get(k,KEY_NONE)
  if a==KEY_E or k==KEY_ENTER:interact();return true
  if k==guide_key() and not fight:nav.toggle(self);return true
  if a==KEY_R and not fight:
   if book.nearest>=0:book.open(self)
   else:toast("读字条要再靠近金色光点一些",2.)
   return true
  if a==KEY_H and not fight:free=not free;return true
  if a in [KEY_M,KEY_TAB]:pause();return true
  if a==KEY_J and not fight:g.gallery.capture(g);return true
  if a==KEY_SPACE and not fight:g.jump();return true
  if a==KEY_G and not fight:g.quick_turn();return true
  if a==KEY_F and not fight:use_hand();return true
  return not armed
 if ui=="album" and lvl==7 and pressed and exhibit.handle(self,k):return true
 if ui=="album" and lvl==6:
  if k==KEY_Q or k==KEY_E:
   pan=clampf(pan+(.082 if k==KEY_E else -.082),-.41,.41)
   sea_camera();return true
  if k==KEY_F:choose("lens");return true
  if k==KEY_J:choose("save");return true
 if ui=="notes" and k in [KEY_LEFT,KEY_RIGHT,KEY_R,KEY_ESCAPE,KEY_ENTER]:
  book.action(self,"left" if k==KEY_LEFT else "right" if k==KEY_RIGHT else "close");return true
 if ui=="align":
  if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:aim+=e.relative
  if k==KEY_SPACE:choose("aim");return true
  if k in [KEY_ENTER,KEY_E]:choose("snap");return true
  if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:return true
 if e is InputEventMouseMotion:g.hud.mouse=true
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
  choose(g.hud.clicked(e.position))
 if pressed:
  if ui=="talk" and k>=KEY_1 and k<=KEY_3:choose("a"+str(k-KEY_1))
  elif ui=="hub" and k==KEY_8:portrait_studio()
  elif ui=="hub" and k==KEY_7:begin(12)
  elif ui=="hub" and k==KEY_6:begin(11)
  elif ui=="hub" and k>=KEY_1 and k<=KEY_5:choose("slot"+str(k-KEY_1))
  elif k in [KEY_LEFT,KEY_UP,KEY_W]:g.hud.move_select(-1)
  elif k in [KEY_RIGHT,KEY_DOWN,KEY_S,KEY_TAB]:g.hud.move_select(1)
  elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]:
   if ui=="pause" and g.hud.mouse:unpause()
   elif ui=="talk" and g.hud.mouse:choose("a0")
   else:choose(g.hud.focused())
 return true
func frame(dt):
 radio.tick(self,dt)
 if g.state in ["settings","keys","tuner","credits"]:return
 if ui=="pause" or (ui=="notes" and book.back=="pause"):return
 clock+=dt;ui_time+=dt;duration-=dt
 wait=maxf(.0,wait-dt)
 flash=maxf(.0,flash-dt)
 fade=maxf(.0,fade-dt*1.63)
 intro=maxf(.0,intro-dt)
 if ui=="":
  if not g.auto_test:g.axes(dt)
  g.use_input=false
  if not fight:nav.tick(self,dt)
  if armed:g.tick_fps(dt)
  else:
   g.elapsed+=dt;g.motion(dt)
  if fight:defend(dt)
  elif count>0.:
   count=maxf(.0,count-dt)
   if count<=0.:
    if nav.close(self):portrait()
    else:dialogue("again","小舟","只拍到一只袖子！这回站我旁边。",["帮我入镜","再跑一次"])
 elif ui=="hub":
  g.camera.position.x=sin(ui_time*.19)*1.44
 elif ui=="talk" and branch in ["waiting","seawait"] and wait<=0.:
  STORY.answer(self,branch,0)
 elif ui=="puzzle":
  puzzle.frame(g,dt)
  if puzzle.result!="":
   var text=puzzle.result
   flags[key]=text;puzzle=null
   next();toast(text)
 elif ui=="align":
  var d=Vector2(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP)))
  aim=(aim+d*dt*162.).clamp(Vector2(-380,-210),Vector2(380,210));aligned=aim.length()<=15.
 if key=="frost" and ui=="talk":
  var frost=b.get_node_or_null("HallFrost")
  if frost:frost.material_override.set_shader_parameter("trace",lerpf(.3,1.,smoothstep(1.6,3.27,ui_time)))
 if lvl==7:exhibit.tick(self,dt)
 book.tick(self)
 hand.dialogue=ui=="talk"
 hand.tick(dt,g.player_speed if ui=="" else .0)
 stroll.tick(self,dt)
 var speaker={"林夏":"lin","小舟":"zhou","赵原":"zhao","沈弦":"shen","许棠":"tang"}.get(by,"")
 for k in actors:
  var a=actors[k]
  if a.visible:
   var id="lin" if k=="date" else k
   var voiced=id==radio.who and radio.voice.playing
   var subtitles=ui=="talk" and id==speaker and dubbed=="" and ui_time*7.36<line.length()
   a.speech=radio.articulation() if voiced else radio.subtitle(line,ui_time) if subtitles else Vector2.ZERO
   a.question=subtitles and "？" in line
   if exhibit.studio and exhibit.reading!="":
    subtitles=exhibit.selected!=0 and exhibit.read_time*5.23<exhibit.reading.length()
    if subtitles:a.speech=radio.subtitle(exhibit.reading,exhibit.read_time*5.23/7.36)
    a.question="？" in exhibit.reading
   if id=="shen" and not voiced:
    var take=exhibit.reading if exhibit.studio and exhibit.selected==1 else line if ui=="talk" and id==speaker and dubbed=="" else ""
    if a.acting.diction.sync(take,exhibit.read_time if exhibit.studio else ui_time):
     subtitles=a.acting.diction.active
     a.speech=a.acting.diction.speech
   a.tick(dt,g.camera.position,voiced or subtitles,exhibit.speed if exhibit.studio else stroll.speed(k))
   if a.gait.footfall!=0 and (ui=="" or exhibit.studio) and g.camera.position.distance_squared_to(a.position)<72.:
    var clip="step"+str((a.peer+1+a.gait.footfall)%3)
    g.sound.at(clip,a.position,-27.+5.*a.gait.impact,1.03+.026*a.gait.footfall+.014*a.peer)
 weather.tick(b,g.position3,dt)
 var values={"pain":g.ouch,"critical":1. if g.health<31. else .0,"healing":g.heal_fx,"storm":.12 if night and not weather.indoor else 0.,"menu":0.,"veil":.0,"fl":0.}
 for k in values:g.screen_shader.set_shader_parameter(k,values[k])
func draw(h):
 if exhibit.pending:return
 painter.draw(h,self)
