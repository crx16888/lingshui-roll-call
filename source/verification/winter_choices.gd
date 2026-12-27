extends SceneTree
# Launched by winter_qa.py. Refuse all unisolated runs before the game boots.
# The base suite covers alternate routes, pause, keyboard/mouse games and
# genuine ConfigFile write/read cycles using a new private QA profile.
func cases():
 return [[0,0],[0,1],[0,2],[1,0],[1,1],[2,0],[2,1],[2,2],[2,3],[4,0],[4,1],[5,0],[5,1],[6,1],[7,2],[8,1],[9,1],[10,1],[11,0],[11,1],[11,2],[12,0],[12,1],[12,2]]

func sandbox_valid():
 var base=OS.get_environment("WINTER_QA_HOME")
 if not base.is_absolute_path() or not base.get_file().begins_with("lingshui-qa-"):return false
 if OS.get_environment("HOME")!=base or OS.get_environment("CFFIXED_USER_HOME")!=base:return false
 for env in ["XDG_DATA_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME"]:
  if not OS.get_environment(env).begins_with(base+"/"):return false
 if not FileAccess.file_exists(base+"/.winter-qa"):return false
 return OS.get_user_data_dir().simplify_path().begins_with(base+"/") and ProjectSettings.globalize_path("user://winter_06.cfg").simplify_path().begins_with(base+"/")

var g
var w
var checked=0
var failed=0
var first=0
var path=""
var mode=0
var reloads=0
var track={}
var seen={}
func _initialize():call_deferred("test")
func report(cond,label):
 checked+=1
 if not cond:
  failed+=1
  print("FAIL ",label)
 return cond
func log_text():
 return str(w.slot)+"/"+str(w.idx)+" "+w.key+" "+w.ui+" "+w.branch+" "
func test():
 first=Time.get_ticks_msec()
 if not sandbox_valid():
  print("FAIL QA requires a temporary directory allocated by winter_qa.py")
  quit(3);return
 path=ProjectSettings.globalize_path("user://winter_06.cfg")
 if FileAccess.file_exists(path):
  print("FAIL refusing to reuse a profile")
  quit(3);return
 var scene=load("res://main.tscn")
 g=scene.instantiate();root.add_child(g)
 g.auto_test=true
 g.set_process(false);g.sound.mute=true
 g.enter_winter()
 w=g.winter
 report(w.ui=="hub","hub")
 await process_frame
 for suite in cases():
  mode=suite[1]
  var id=suite[0]
  var old=failed
  w.quiet=mode%2==0
  track.clear();seen.clear()
  w.begin(id,true)
  await process_frame
  var loops=0
  while w.ui!="summary" and loops<120:
   var t=log_text()
   var key=w.key
   if seen.get(t,0)>6:
    report(false,t+" repeated 6x");break
   seen[t]=seen.get(t,0)+1
   if "--trace" in OS.get_cmdline_user_args():print("QA ",mode," ",t)
   if w.ui=="" and not w.fight:
    if key in ["bonus","number","screen","cup","draw","invite","quiet","audio","transmit","tripod","portrait","stairs","ask","cards","walkout","reunion","seaframe","sit_shen","proof","lastshot"] and mode==1 and not track.get("restored_"+key,false):
     track["restored_"+key]=true
     await check_reload()
    if not travel():
     report(false,t+" nearby");break
    if key=="portrait" and mode==1:
     advance(10.56)
    else:
     w.interact()
    if not report(log_text()!=t,t+" interaction"):break
   elif w.fight:
    if not report(not w.armed,t+" quiet"):break
    advance(4.17)
   elif w.ui=="talk":
    if w.branch in ["waiting","seawait"]:
     var before=w.wait;advance(1.3)
     report(w.branch in ["waiting","seawait"] and w.wait<before,"waiting early")
     advance(4.1)
    else:
     var a=answer()
     if not report(a>=0 and a<w.prompt.size(),t+" invalid answer "+str(a)):break
     track[w.branch]=track.get(w.branch,0)+1
     if mode==1:hit(KEY_1+a)
     else:w.choose("a"+str(a))
     advance(.093)
   elif w.ui=="puzzle":
    var p=w.puzzle
    hit(KEY_ESCAPE);report(w.ui=="pause",t+" pause")
    hit(KEY_ESCAPE);report(w.ui=="puzzle",t+" resume")
    test_puzzle(p)
    if not report(w.ui!="puzzle",t+" completion"):break
   elif w.ui=="album":
    report(w.taken,"photo")
    if w.lvl==7:
     hit(KEY_F);advance(.127);hit(KEY_T);hit(KEY_Q);advance(.44)
     report(w.exhibit.target<.12 and w.lens==((mode if w.idx<3 else 1)+1)%3,"gallery portrait tools")
     hit(KEY_C)
     if w.idx==4:
      report(w.flags.partner==mode,"partner")
      for j in 3:w.choose("type")
      report(w.pair and w.actors.self.visible,"pair reprise")
      hit(KEY_TAB);report(w.solo and w.exhibit.selected!=mode,"switch")
     hit(KEY_SPACE)
     continue
    if w.actors.has("lin") and w.actors.has("self"):
     var was_pair=w.pair
     w.choose("pair");report(w.pair!=was_pair and w.actors.self.visible and w.actors.lin.visible,"pair")
     w.choose("pair");report(w.pair==was_pair,"group")
    if track.get("retake",0)==0 and id==4:
     track.retake=1;w.choose("retake")
    else:w.choose("finish")
   elif w.ui=="align":
    hit(KEY_SPACE);hit(KEY_ENTER)
   else:
    report(false,t+" unknown UI");break
   loops+=1
   if loops%5==0:
    g.hud.queue_redraw()
    await process_frame
  if report(w.ui=="summary",str(id)+" completion "+str(mode)):
   report(w.done.get(str(id),false),str(id)+" done")
   report(not w.saved.has(str(id)),str(id)+" cleared")
   if id==0:report(w.flags.study==mode,"study recorded")
   if id==2:report(w.flags.drink==mode,"drink recorded")
   if id==1:report(w.flags.egg==(mode==0),"egg recorded")
   if id==4:report(w.flags.audio.contains("快门"),"audio recorded")
   if mode==1 and id in [1,2,4]:
    await check_reload(true)
  if failed==old:print("QA-OK slot ",id," choice set ",mode," steps ",loops)
  await process_frame
 print("QA-END checks ",checked," failed ",failed," reloads ",reloads," ms ",Time.get_ticks_msec()-first)
 g.home();await process_frame
 g.queue_free();await process_frame;await process_frame
 quit(0 if failed==0 else 2)

func check_reload(finish=false):
 if not sandbox_valid() or ProjectSettings.globalize_path(w.SAVE)!=path:
  report(false,"userdir moved");quit(3);return
 var flags=w.flags.duplicate(true)
 var saved=w.saved.duplicate()
 var done=w.done.duplicate()
 var key=w.key;var id=w.slot;var idx=w.idx
 var dark=w.night;var peace=w.quiet
 g.auto_test=false;w.store_game();g.auto_test=true
 report(not w.save_issue,"sandbox save")
 g.home();await process_frame
 g.auto_test=false;g.enter_winter();g.auto_test=true
 w=g.winter
 await process_frame
 report(w.flags==flags and w.saved==saved and w.done==done and w.quiet==peace,"sandbox reload "+key)
 if not finish:
  w.begin(id)
  report(w.key==key and w.idx==idx and w.night==dark,"resume "+key)
  await process_frame
 reloads+=1
 print("SAVE ",id," ",idx," ",key," verified")
# Simulate the player using the assist function in the pause menu.
func travel():
 if w.nav.close(w):return true
 if mode==1:
  hit(KEY_ESCAPE)
  if not report(w.ui=="pause",log_text()+" pause nav"):return false
  w.choose("assist")
 else:w.nav.nearby(w)
 if not w.nav.close(w):
  print("dist ",w.nav.distance(w)," pos ",g.position3," target ",w.nav.target)
  return false
 if not w.hand.item.is_empty():
  hit(KEY_F)
  report(w.hand.using or w.hand.item=="",log_text()+" use hand")
  advance(1.81)
 return true


func answer():
 var k=w.branch
 match k:
  "wavepick","seaquiet":return mode%2
  "ocean","pose","date":return mode
  "study":return mode
  "cards":return mode
  "reply","chalk","charge","invite","quiet":return posmod(mode,3)
  "feed":return mode%2
  "signal":return int(mode==2 and not track.has(k))
  "ask":return mode%2
  "defend":return 1
  "second":return 2
  "order":return 2 if mode==1 and not track.has(k) else mode%2
  "egg":return 0 if mode==0 else 2
  "number":return mini(2,int(track.get(k,0))) if mode==1 else 2
  "coffee":return mini(2,mode)
  "tea":return 1 if mode==3 else 0
  "sip":return 0 if mode==3 else mini(2,mode)
  "pack","queue","fruit":return mode%2
  "tripod":return 1 if mode==0 else 0
 return 0


func test_puzzle(p):
 match p.key:
  "chess":
   if mode==0:
    hit(KEY_H);hit(KEY_ENTER);advance(1.78)
    report(p.result=="五子连珠","hint win")
   if mode==1:
    hit(KEY_Q);advance(.18)
    report(p.result=="棋留一手","leave")
   if mode==2:
    hit(KEY_LEFT);hit(KEY_ENTER);advance(.98)
    hit(KEY_Z)
    click(Vector2(331.,476.));advance(1.86)
    report(p.result=="五子连珠","mouse win")
   if mode==3:
    for j in 3:
     click(Vector2(269.+62.*j,228.));advance(.98)
    advance(1.8)
    report(not p.result.is_empty(),"three moves")
  "draw":
   if mode%2==0:
    hit(KEY_SPACE);advance(2.12);hit(KEY_ENTER);advance(.1)
    report(p.result=="缺角的橘子","template")
   else:
    hit(KEY_3);hit(KEY_T)
    var a=Vector2(394,476)
    click(a);motion(a+Vector2(44,58));click(a,false)
    hit(KEY_Z);report(p.strokes.is_empty(),"undo")
    click(a);motion(a+Vector2(51,63));motion(a+Vector2(69,30));click(a,false)
    hit(KEY_ENTER);advance(.1)
    report(p.result=="亲手画的暗号","manual")
  "audio":
   if mode==0:
    hit(KEY_1);hit(KEY_2);hit(KEY_3);hit(KEY_ENTER);advance(7.1)
   else:
    hit(KEY_2);hit(KEY_1);hit(KEY_Z);hit(KEY_3);hit(KEY_1)
    report(p.order==[1,2,0],"track reorder")
    hit(KEY_SPACE);advance(7.1)
    report(p.result.is_empty() and p.play_index==-1,"listen before save")
    hit(KEY_ENTER);advance(7.1)
   report(p.result.contains("快门"),"mix")
func advance(secs):
 var n=ceili(secs/.047)
 for i in n:w.frame(secs/n)
func hit(k):
 var e=InputEventKey.new();e.keycode=k;e.pressed=true
 g.handle(e)
func click(p,pressed=true):
 var e=InputEventMouseButton.new();e.position=p;e.pressed=pressed;e.button_index=MOUSE_BUTTON_LEFT
 g.handle(e)
func motion(p):
 var e=InputEventMouseMotion.new();e.position=p;e.button_mask=MOUSE_BUTTON_MASK_LEFT
 g.handle(e)
func _process(_dt):
 if first>0 and Time.get_ticks_msec()-first>120000:
  print("QA-TIMEOUT");quit(3)
 return false
