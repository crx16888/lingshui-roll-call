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
# Test the same per-frame path and actor code used while exploring. The
# player stays still here so changes to the person cannot be camera bob.
func approach(k):
 var a=w.actors[k]
 var mark=w.b.marks[k]
 var start=a.position
 var peak=.0
 var facing=true
 var contacts=[]
 var walking=false
 var clear=true
 var alternating=true
 for i in 104:
  var prev=a.position
  w.frame(1./30.)
  var d=a.position-prev
  var speed=d.length()*30.
  peak=maxf(peak,speed)
  if speed>.88 and d.normalized().dot(-a.basis.z.normalized())<.77:facing=false
  clear=clear and w.b.available(w.b.xz(a.position))
  if a.gait.weight>.62 and absf(a.parts.leg1.rotation.x-a.parts["leg-1"].rotation.x)>.19:walking=true
  var foot=a.gait.footfall
  if foot!=0:
   if not contacts.is_empty() and contacts.back()==foot:alternating=false
   contacts.append(foot)
  if i==16 and k=="lin":
   var frozen=a.position
   var cycle=a.gait.phase
   press(KEY_ESCAPE);w.frame(.31)
   expect(w.ui=="pause" and a.position==frozen and a.gait.phase==cycle,"pause mid-stride")
   press(KEY_ESCAPE)
 expect(start.distance_to(a.position)>.71 and peak>1. and peak<1.32,"approach "+k)
 expect(clear and facing,"path and facing "+k)
 expect(walking and alternating and 1 in contacts and -1 in contacts,"alternating steps "+k)
 expect(a.position.distance_to(mark)<.02 and a.gait.weight<.03,"stop on mark "+k)
 expect(w.b.marks[k]==mark and w.nav.target==w.b.xz(mark),"fixed destination "+k)
 print("WINTER walk ",k," metres=",snappedf(start.distance_to(a.position),.01)," peak=",snappedf(peak,.01)," contacts=",contacts)
func shen_line(studio=false):
 var a=w.actors.shen
 var words=w.exhibit.reading if studio else w.line
 var cue=a.acting.diction
 var read=""
 var closures=""
 var gap=false
 var rounded=false
 var spread=false
 var accent=false
 var lip_peak=.0
 for frame in 520:
  w.frame(1./60.)
  if not cue.active:break
  if not read.ends_with(cue.syllable):read+=cue.syllable
  if cue.seal>.99 and a.lips<.004 and cue.syllable in "面没别波陪杯吧":closures+=cue.syllable
  if cue.pause>.92 and a.lips<.028:gap=true
  if cue.accent>.94 and a.acting.brows>.094:accent=true
  rounded=rounded or a.lip_curve>.36
  spread=spread or a.lip_curve<-.213
  lip_peak=maxf(lip_peak,a.lips)
 expect(read==words.replace("\n","") and not cue.active,"complete silent take "+w.branch)
 expect(gap and accent and lip_peak>.41 and rounded and spread,"rest, emphasis and vowel transitions")
 for c in "面没别波陪杯吧":
  if c in words:expect(c in closures,"bilabial "+c)
 w.frame(.19)
 expect(not a.acting.was_speaking and a.lips<.09,"release after silent take")
func gather():
 var cast=w.exhibit.PEOPLE
 var start={}
 for k in cast:start[k]=w.actors[k].position
 var separated=true
 for frame in 59:
  w.frame(1./30.)
  for i in 3:
   var a=w.actors[cast[i]]
   var other=w.actors[cast[(i+1)%3]]
   if a.position.distance_to(other.position)<.56:separated=false
 for k in cast:expect(start[k].distance_to(w.actors[k].position)>.61,"towards group "+k)
 expect(separated and w.goal=="tripod","independent approaches to tripod")
func expressions():
 var before=w.exhibit.expression
 var subject=w.exhibit.selected
 var pose=w.exhibit.gesture
 for n in 4:
  press(KEY_Y);w.frame(.05)
  var face=w.actors[w.exhibit.PEOPLE[subject]].expression
  expect(face==w.exhibit.expression and face==(before+n+1)%4,"expression "+str(n)+" subject "+str(subject))
 expect(w.ui=="album" and w.exhibit.selected==subject and w.exhibit.gesture==pose,"expression preserves portrait")
func mouth():
 var clip=load("res://winter/mix/lin0.ogg")
 var lo=Vector2.ONE
 var hi=Vector2(0.,-1.)
 var bounded=true
 var changes=0
 var prev=Vector2.ZERO
 for i in ceili(clip.get_length()*60.):
  var p=w.radio.mouth_at("lin0",i/60.)
  bounded=bounded and p.is_finite() and p.x>=.0 and p.x<=1. and absf(p.y)<=1.
  lo=lo.min(p);hi=hi.max(p)
  if prev.distance_to(p)>.015:changes+=1
  prev=p
 expect(bounded,"lin0 mouth range")
 expect(w.radio.mouth_at("lin0",-.1)==Vector2.ZERO and w.radio.mouth_at("lin0",clip.get_length()+1.)==Vector2.ZERO,"silent beyond lin0")
 expect(hi.x-lo.x>.18 and changes>16,"lin0 speech and rests")
 expect(hi.y-lo.y>.08,"lin0 lip rounding")
 print("WINTER lin0 range ",lo," to ",hi," changes=",changes)
func saved_faces():
 # Use the production serializer without touching user:// or profile files.
 var data=ConfigFile.new()
 var text=w.save_data().encode_to_text()
 expect(data.parse(text)==OK,"parse gallery save")
 w.flags.clear();w.saved.clear();w.done.clear()
 w.read_saves(data)
 expect(w.flags.get("face0")==1 and w.flags.get("face1")==2 and w.flags.get("face2")==3,"three saved expressions")
 w.begin(12,true)
 w.nav.nearby(w);press(KEY_E);press(KEY_1)
 expect(w.ui=="album" and w.exhibit.expression==1 and w.actors.lin.expression==1,"replay saved expression")
func resume_gallery():
 # Recreate a 0.8 mid-visit save in memory. There are no expression fields.
 var prior=ConfigFile.new()
 prior.set_value("winter","steps",{"12":2})
 prior.set_value("winter","choices",{"take0":1,"take1":2,"ocean":0})
 prior.set_value("winter","complete",{"11":true})
 w.flags.clear();w.saved.clear();w.done.clear()
 w.read_saves(prior)
 w.hub();press(KEY_7)
 expect(w.idx==2 and w.goal=="tang" and w.done.get("11",false),"legacy checkpoint")
 expect(w.flags.get("take0")==1 and w.flags.get("take1")==2,"legacy poses")
 w.nav.nearby(w);press(KEY_E);press(KEY_1)
 expect(w.ui=="album" and w.exhibit.selected==2 and w.exhibit.expression==0,"legacy portrait defaults to neutral")
 expect(w.actors.tang.position==w.b.marks.tang,"early arrival mark")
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
 cfg.set_value("winter","choices",{"study":7,"invite":-6,"drink":"wrong","pages":[-4,99],"face0":-1,"face1":4,"face2":"1"})
 cfg.set_value("winter","steps",{"0":"7","4":17})
 w.read_saves(cfg)
 expect(w.saved.is_empty() and w.flags.get("pages",[]).is_empty() and not w.flags.has("study"),"invalid data")
 expect(not w.flags.has("face0") and not w.flags.has("face1") and not w.flags.has("face2"),"invalid expressions")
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
 mouth()
 for i in 3:
  var k=w.exhibit.PEOPLE[i]
  approach(k)
  var before=g.position3
  walk()
  expect(before.distance_to(g.position3)>2. and w.goal==k,"walk to photographer "+k)
  press(KEY_E)
  expect(w.ui=="talk" and w.actors[k].position==w.b.marks[k],"portrait dialogue "+k)
  if k=="shen":shen_line()
  press(KEY_1+i)
  expect(w.ui=="album" and w.exhibit.selected==i,"enter shoot")
  press(KEY_F);press(KEY_Q);press(KEY_T);w.frame(.4)
  expect(w.exhibit.gesture==(i+1)%3,"pose")
  expressions()
  for n in i+1:press(KEY_Y)
  press(KEY_SPACE)
  expect(w.flags.get("face"+str(i))==i+1,"accept expression "+k)
 gather()
 walk();press(KEY_E);press(KEY_2)
 shen_line();press(KEY_1)
 expect(w.flags.get("partner")==1,"invite Shen")
 for i in 64:w.frame(1./30.)
 for k in w.exhibit.PEOPLE:
  expect(w.actors[k].position.distance_to(w.b.marks[k+"_photo"])<.02,"group mark "+k)
 walk();press(KEY_E)
 expect(w.pair and w.actors.shen.visible and w.actors.self.visible,"duo in wind")
 expressions()
 w.choose("type")
 expect(w.actors.tang.visible and w.actors.lin.visible,"all at lighthouse")
 press(KEY_SPACE)
 expect(w.ui=="summary" and w.done.get("12"),"gallery complete")
 saved_faces()
 resume_gallery()
 w.hub()
 expect(not w.radio.at_sea and g.camera.far<500.,"return to snow")
 var keep=w.saved.duplicate(true)
 var choices=w.flags.duplicate(true)
 press(KEY_8)
 expect(w.exhibit.studio and w.ui=="album" and w.lens==2 and w.actors.shen.visible,"direct close portrait")
 var a=w.actors.shen
 var at=a.position
 expect(a.parts.has("neck") and a.parts.neck.material_override==a.physiognomy,"cervical skin")
 # The automatic welcome uses the smile take, never the open laugh.
 var welcome=Vector3.ZERO
 for tick in 195:
  w.frame(1./30.)
  welcome=welcome.max(Vector3(a.acting.smile,a.lips,a.acting.cheeks))
 expect(welcome.x>.43 and welcome.y<.105 and welcome.z>.31,"gentle closed-lip welcome")
 expect(a.acting.reaction<.0 and not a.in_dress and w.lens==2,"welcome settles without changing shot")
 press(KEY_R)
 var act_peak=Vector4.ZERO
 var motion=0.
 var clips={}
 for i in 197:
  w.frame(1./30.)
  clips[a.acting.clip]=true
  act_peak=act_peak.max(Vector4(a.acting.smile,a.acting.cheeks,a.lips,a.acting.blink))
  motion=maxf(motion,a.acting.gaze.length())
 expect(clips.has("smile") and clips.has("laugh") and a.acting.reaction<.0,"capture transitions and completion")
 expect(act_peak.x>.72 and act_peak.y>.52 and act_peak.z>.36,"coordinated grin, cheek and jaw")
 expect(act_peak.w>.9 and motion>.095 and a.acting.convergence>.01,"captured blink, shift and convergence")
 expect(a.lips<.08 and a.acting.smile<.38,"release smile")
 press(KEY_G);w.frame(.1)
 expect(a.in_dress and a.fitted.visible and a.parts.coat.layers==0 and a.parts.face.layers!=0 and w.lens==0,"scanned costume with portrait")
 press(KEY_R);w.frame(.3)
 expect(a.acting.reaction>.2 and a.in_dress,"capture on fitted body")
 press(KEY_G);w.frame(.075)
 expect(not a.in_dress and not a.fitted.visible and a.parts.coat.layers!=0 and w.lens==2,"restore coat and close-up")
 press(KEY_V)
 expect(a.acting.reaction<.0,"line interrupts timed take")
 var peak=.0
 for tick in 26:
  w.frame(1./60.)
  peak=maxf(peak,a.lips)
 expect(peak>.34 and w.exhibit.reading!="","studio line drives jaw")
 press(KEY_V)
 expect(w.exhibit.reading=="" and w.radio.subtitle("风",.071).y>.35 and w.radio.subtitle("。",.047)==Vector2.ZERO,"pause and rounded lip")
 w.frame(.12)
 expect(not a.acting.diction.active and a.lips<.095,"manual line stop")
 press(KEY_V);shen_line(true)
 w.frame(.47)
 expect(w.exhibit.reading=="","studio take ended")
 press(KEY_E);press(KEY_Y);press(KEY_B);w.frame(.14)
 expect(not w.exhibit.focus and w.exhibit.expression==1,"rack focus and expression")
 press(KEY_B);press(KEY_G);press(KEY_SPACE)
 expect(not a.in_dress and w.exhibit.step_time>=.0,"walking restores the rigged outfit")
 var steps_made=0
 for j in 168:
  w.frame(1./30.)
  if a.gait.footfall!=0:steps_made+=1
 expect(steps_made>=5 and a.position.z>at.z+3.5 and w.exhibit.speed==.0 and a.posing,"walk the pier and settle")
 press(KEY_V);press(KEY_TAB);press(KEY_F);w.frame(.05)
 expect(w.exhibit.reading=="","interrupt speech on switching")
 expect(w.actors.tang.visible and not a.visible and w.lens==1,"switch studio subject")
 press(KEY_ESCAPE)
 expect(w.ui=="hub" and not w.exhibit.studio and w.flags==choices and w.saved==keep,"preview leaves save intact")
 g.home()
 print("RESULT WINTER checks=",checks," failed=",failed)
 g.shutdown()
