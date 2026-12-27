extends Node
# Packaged-game smoke test. No profile writes or captures, works headless.
var g
var w
var checks=0
var failed=0
func expect(ok,what):
 checks+=1
 if not ok:
  failed+=1
  print("FAIL WINTER ",what)
func press(k):
 var ev=InputEventKey.new()
 ev.pressed=true;ev.physical_keycode=k
 g.handle(ev)
func walk():
 w.nav.follow=true
 for t in 1600:
  if w.nav.close(w) or not w.nav.follow:break
  g.wish=Vector2.ZERO
  w.frame(1./30.)
 g.wish=Vector2.ZERO;g.sprint_input=false
 expect(w.nav.close(w),"walk "+w.key)
func prepare(game):
 g=game
 seed(6161)
 if not g.auto_test or not g.qa_slot.is_empty():
  get_tree().quit(2);return
 g.sound.mute=true
 g.options.quality=0
 press(KEY_K)
 w=g.winter
 expect(w.ui=="hub","title")
 var cfg=ConfigFile.new()
 cfg.set_value("winter","choices",{"study":7,"invite":-6,"drink":"wrong","pages":[-4,99]})
 cfg.set_value("winter","steps",{"0":"7","4":17})
 w.read_saves(cfg)
 expect(w.saved.is_empty() and w.flags.get("pages",[]).is_empty() and not w.flags.has("study"),"invalid data")
 for i in 12:
  w.begin(i,true)
  expect(w.ui=="" and w.b.available(w.b.xz(g.position3)),"spawn "+str(i))
  walk()
  press(KEY_ESCAPE);expect(w.ui=="pause","pause")
  press(KEY_ESCAPE);expect(g.state=="play","resume")
  if i==0:
   w.warp(Vector3(2.47,0,-3.84))
   w.frame(.05)
   press(KEY_R)
   expect(w.ui=="notes" and 0 in w.book.pages(w),"read letter")
   press(KEY_ESCAPE)
  await get_tree().process_frame
 for entry in [[0,10],[1,9],[4,2],[4,4]]:
  var id=entry[0]
  w.saved[str(id)]=entry[1]
  w.begin(id)
  w.nav.nearby(w)
  press(KEY_E)
  expect(w.ui=="talk","briefing "+w.key)
  press(KEY_1)
  expect(w.fight and w.armed and g.gun.visible,"arm "+w.key)
  if id==0:
   g.guard=0.;g.take_hit(900.,Vector3.ZERO)
   w.frame(.05)
   expect(w.ui=="failed","defeat")
   w.choose("retry")
   expect(w.key=="relay" and g.health>=99.,"retry")
   w.nav.nearby(w)
   press(KEY_E);press(KEY_1)
  var total=0
  for t in 1100:
   if not w.fight:break
   g.guard=5.
   if t%5==0:
    for a in g.foes:
     if not a.down and w.b.clear_view(g.camera.position,a.chest_point()):
      w.look(a.chest_point());g.shot_pressed()
      break
   w.frame(1./30.)
   if t%5==2:g.shoot_input=false
   total=maxi(g.kills,total)
  expect(total>0 and g.shots>0,"weapon damage "+str(entry))
  expect(not w.fight and w.idx==entry[1]+1,"survive "+str(entry))
  print("WINTER fight ",entry," shots ",g.shots," defeated ",total)
  await get_tree().process_frame
 w.saved["4"]=7;w.begin(4)
 expect(g.position3.distance_to(w.b.marks.tripod)<2.6,"timer restart")
 walk()
 press(KEY_E)
 expect(w.ui=="album" and w.actors.self.visible,"group portrait")
 w.choose("pair")
 expect(w.actors.lin.visible and not w.actors.zhao.visible,"pair")
 w.choose("finish")
 expect(w.done.get("4",false),"finish")
 g.home()
 expect(g.state=="menu" and g.camera.environment==null and g.world==g.plaza,"return to main")
 press(KEY_K);w=g.winter;press(KEY_6)
 expect(w.slot==11 and w.lvl==6 and w.key=="waves","direct coast")
 expect(w.radio.at_sea and g.camera.far>1600.,"promenade")
 walk();press(KEY_E);press(KEY_1)
 expect(w.wait>4.5,"record on")
 w.frame(5.15);press(KEY_1)
 expect(w.key=="span","bridge after listening")
 w.portrait()
 w.choose("solo")
 expect(w.solo and w.actors.lin.visible and not w.actors.self.visible,"Lin portrait")
 press(KEY_Q);press(KEY_F)
 expect(w.lens==1 and w.pan<0. and g.camera.fov==26.,"portrait lens")
 w.choose("pair")
 expect(w.pair and w.actors.self.visible and not w.actors.zhao.visible,"couple")
 w.choose("pair")
 expect(w.actors.zhou.visible and w.actors.zhao.visible,"all four")
 w.choose("retake")
 expect(w.key=="shutter" and w.ui=="","retake on promenade")
 w.hub();press(KEY_7)
 expect(w.slot==12 and w.lvl==7,"direct lighthouse")
 for i in 3:
  walk();press(KEY_E);press(KEY_1+i)
  expect(w.ui=="album" and w.exhibit.selected==i,"enter shoot")
  press(KEY_F);press(KEY_Q);press(KEY_T);w.frame(.4)
  expect(w.exhibit.gesture==(i+1)%3,"pose")
  press(KEY_SPACE)
 walk();press(KEY_E);press(KEY_2);press(KEY_1)
 expect(w.flags.get("partner")==1,"invite Shen")
 walk();press(KEY_E)
 expect(w.pair and w.actors.shen.visible and w.actors.self.visible,"duo in wind")
 w.choose("type")
 expect(w.actors.tang.visible and w.actors.lin.visible,"all at lighthouse")
 press(KEY_SPACE)
 expect(w.ui=="summary" and w.done.get("12"),"gallery complete")
 w.hub()
 expect(not w.radio.at_sea and g.camera.far<500.,"return to snow")
 g.home()
 print("RESULT WINTER checks=",checks," failed=",failed)
 g.shutdown()
