extends RefCounted
# Session-local contact sheet. A thumbnail samples only the rendered game view.
# Saved poses reconstruct the selections when reloading in the middle of a visit.
const PEOPLE=["lin","shen","tang"]
const NAMES=["林夏","沈弦","许棠"]
const TITLE=["偏爱冬天的人","看桥的人","镜头后的人"]
const ROLE=["录音笔的主人","海洋工程研究生","校园摄影社"]
const ENDINGS=[
 "林夏往你口袋里塞了一只橘子。「明年还在这儿见。」",
 "沈弦圈出一班早车。「明早六点，看第一班船。别迟到。」",
 "许棠把相机递给你。「以后我的照片，交给你拍了。」"]
const TREAT=[
 "我那天在窗上画了半颗心，雾散得太快了。\n明天要不要早点来？咱俩再画一次。",
 "我算过潮位，没算到你会选我。\n陪我去喝杯热的吧，回来正好亮灯。",
 "以前合影，总是我站在镜头后面。\n这一张，我想跟你一起站在前面。"]
var prints={}
var selected=0
var final=false
var mode=0
var gesture=0
var expression=0
const FACES=["自然","浅笑","思索","开怀"]
var pending=false
var orbit=.0
var target=.0
var generation=0
const TAKES=["","你镜头歪了。看桥面，别跟着浪走。","原来镜头里的人，是这么紧张啊。"]
var reading=""
var read_time=.0
func perform(w):
 w.radio.say("-")
 if reading=="":
  if selected==0:w.radio.say("lin10")
  reading=w.radio.caption if selected==0 else TAKES[selected]
 else:reading=""
 read_time=.0
var studio=false
var speed=.0
var travelled=.0
var step_time=-1.
var focus_distance=1.
var focus=true
var glass:MeshInstance3D
var captions:Array[Label3D]=[]
var blurred=false
func preview(w):
 studio=true;selected=1;final=false;mode=0;gesture=0;expression=0
 target=.337;orbit=target
 w.pair=false;w.solo=true;w.lens=2;w.taken=true
 w.panel("album")
 compose(w)
 w.actors.shen.acting.replay(true)
func leave():
 reading="";read_time=.0
 captions.clear();blurred=false
 studio=false;step_time=-1.;speed=.0;travelled=.0;glass=null
 generation+=1;pending=false
func mount(w):
 leave()
 if w.idx==0 and w.key!="preview":prints.clear()
 glass=MeshInstance3D.new()
 glass.mesh=QuadMesh.new()
 glass.mesh.size=Vector2(2,2)
 glass.material_override=ShaderMaterial.new()
 glass.material_override.shader=preload("res://winter/focus.gdshader")
 glass.material_override.render_priority=-100
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 glass.extra_cull_margin=512.
 glass.visible=false
 w.b.add_child(glass)
 # Transparent exhibit labels would otherwise float above the depth pass.
 for child in w.b.find_children("*","Label3D",true,false):
  if child.visible:captions.append(child)
 for i in 3:
  var a=w.friend([0,5,6][i],PEOPLE[i])
  a.rotation.y=w.b.angles[PEOPLE[i]]
  a.wind=.76
 w.friend(3,"self_photo","self").visible=false
func prepare(w):
 for k in PEOPLE:w.actors[k].expression=0
 if w.idx==4:
  for k in PEOPLE:
   var a=w.actors[k]
   a.position=w.b.marks[k+"_photo"]
   a.rotation.y=w.b.angles[k+"_photo"]
   a.posing=true;a.relaxed=true
  w.look(w.b.marks.frame+Vector3.UP*1.13)
 else:
  for k in PEOPLE:
   var a=w.actors[k]
   a.position=w.b.marks[k]
   a.rotation.y=w.b.angles[k]
   a.posing=false;a.relaxed=false;a.gesture=0
   a.wave=false;a.visible=true
  w.actors.self.visible=false
func start(w):
 w.hand.show_item("")
 if w.idx<3:
  var k=PEOPLE[w.idx]
  var a=w.actors[k]
  var shot=w.kit.close_view(k)
  var eye=shot[0]
  var head=a.position+Vector3.UP*(a.scale.y*1.57)
  w.cut(eye,head-Vector3.UP*.108,shot[2]+2.)
  var toward=a.position-eye
  a.rotation.y=atan2(toward.x,toward.z)+[.21,-.24,.20][w.idx]
  a.gesture=0
  match w.idx:
   0:
    var quote="我听了你录的那五秒。最后，有人在偷偷笑。" if w.flags.get("tide",-1)==0 else "还记得我背不出来的那道题吗？"
    w.dialogue("pose",NAMES[0],quote+"\n风这么大，给我拍张能看见风的吧。",["拍围巾飘起来","拍你看灯塔","靠近一点，拍眼睛"])
   1:
    w.dialogue("pose",NAMES[1],"你镜头歪了。看桥面，别跟着浪走。\n我是沈弦，做波浪试验的。今天听你指挥。",["让桥从肩后穿过去","拍一张侧影","看镜头，别忍笑"])
   2:
    w.dialogue("pose",NAMES[2],"我叫许棠。这次展出了九张照片，都是我拍的。\n我翻了半天，里头一张我自己都没有。",["让我拍你和相机","看向咖啡屋","这张给你洗两份"])
 elif w.idx==3:
  w.cut.callv(w.kit.view("tripod"))
  w.dialogue("date","摄影展   /   最后一格","三幅作品都选好了。最后一格留给你。\n收摊以后，想约谁一起喝杯热饮？",["林夏  /  热可可","沈弦  /  美式","许棠  /  拿铁"])
 else:
  selected=int(w.flags.get("partner",0))
  open(w,true)
func answer(w,k,i):
 if k=="pose":
  selected=w.idx
  w.flags["take"+str(selected)]=i
  w.store_game()
  open(w,false)
 elif k=="date":
  selected=i;w.flags.partner=i
  w.cut.callv(w.kit.close_view(PEOPLE[i]))
  var sub=w.actors[PEOPLE[i]]
  var v=sub.position-w.g.camera.position
  sub.rotation.y=atan2(v.x,v.z)-.23
  w.dialogue("date_yes",NAMES[i],TREAT[i],["把最后一张留给我们"])
 elif k=="date_yes":w.next()
func open(w,is_final):
 expression=1 if is_final else int(w.flags.get("face"+str(selected),0))%4
 final=is_final;mode=1 if final else 0
 w.pair=final;w.solo=not final;w.taken=true;w.image_saved=false;w.fade=0.
 w.panel("album")
 gesture=int(w.flags.get("take"+str(selected),0))
 w.lens=[0,1,2][gesture] if not final else 1
 target=-.59 if gesture==1 else .12 if selected!=1 else -.13
 if final:target=-.19
 orbit=target
 compose(w)
 if final:w.fx("snap",-10.);w.flash=.195
func compose(w):
 var name_key=PEOPLE[selected]
 var a=w.actors[name_key]
 var middle=Vector3(-4.57,0.,2.5) if final else w.b.marks[name_key]
 if studio:middle=Vector3(-5.65,0.,2.52+travelled)
 var eye_delta=Vector3(0,0,1)
 if not final and not studio:eye_delta=(w.kit.view(name_key)[0]-middle)*Vector3(1.,0.,1.)
 eye_delta=eye_delta.normalized().rotated(Vector3.UP,orbit)
 var group=mode==2
 var pair=mode==1
 var h=a.scale.y
 var height=[.924,1.315,1.512][w.lens]*h
 var distance=[3.48,2.24,.926][w.lens]
 var angle=[35.,32.,27.][w.lens]
 var elevation=[1.158,1.46,1.562][w.lens]*h
 if group or pair:
  height=[.955,1.276,1.471][w.lens]
  distance=([4.47,3.86,3.72] if group else [3.92,2.72,1.98])[w.lens]
  angle=([34.,29.,25.] if group else [32.,30.,25.])[w.lens]
  elevation=[1.2,1.43,1.553][w.lens]
 if studio:
  height=[.918,1.358,1.533][w.lens]*h
  elevation=[1.15,1.565,1.613][w.lens]*h
  distance=[3.96,2.05,1.231][w.lens]
  angle=[30.4,25.7,18.98][w.lens]
 var pt=middle+eye_delta*distance+Vector3.UP*elevation
 var right=Vector3.UP.cross(eye_delta).normalized()
 w.cut(pt,middle+Vector3.UP*height,angle)
 for k in w.actors:
  var person=w.actors[k]
  person.visible=group or k==name_key or (pair and k=="self")
  if not person.visible:continue
  person.frozen=false;person.posing=true;person.relaxed=true;person.wave=false
  if group:
   person.position=middle+right*([-.945,-.315,.315,.945][["lin","shen","tang","self"].find(k)])
  elif pair:person.position=middle+right*(.267 if k=="self" else -.267)
  else:person.position=middle
  var delta=person.position-pt
  var face=atan2(delta.x,delta.z)
  var yaw0=(.26 if k=="self" else -.29) if pair else -.06
  if not final:
   # The tripod can orbit around a planted subject. No spinning the character with it.
   face-=orbit
   yaw0=[.30,-.24,.36][selected]
  if studio:
   face=PI;yaw0=.0;person.posing=step_time<0.
  person.rotation.y=face+yaw0
  person.expression=expression if k==name_key else 1 if pair else 0
  person.gesture=gesture if k==name_key else 0
  person.attention=.35 if gesture==1 else .97
  person.candid=studio
  if studio:person.attention=.405 if step_time<0. else .06
  if not studio:person.tick(.24 if w.ui_time<.09 else .0,pt)
func tick(w,dt):
 if is_instance_valid(glass):
  glass.visible=focus and w.ui in ["album","talk"] and w.g.options.quality>0
  if blurred!=glass.visible:
   blurred=glass.visible
   for label in captions:label.visible=not blurred
  if glass.visible:glass.material_override.set_shader_parameter("plane",focus_distance)
 if w.ui!="album" or pending:return
 if studio and reading!="":
  read_time+=dt
  if read_time>(w.radio.voice.stream.get_length()+.44 if selected==0 else len(reading)/5.23+.38):reading=""
 if studio and step_time>=.0:
  step_time+=dt
  speed=1.153*smoothstep(.0,.49,step_time)*(1.-smoothstep(3.51,4.27,step_time))
  travelled+=dt*speed
  if step_time>4.76:step_time=-1.;speed=.0
  compose(w)
 var held=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
 if not w.g.auto_test:target=clampf(target+held*dt*1.25,-1.19 if final else -3.14,1.19 if final else 3.14)
 if absf(target-orbit)>.0001:
  orbit=lerpf(orbit,target,1.-exp(-dt*13.))
  compose(w)
func handle(w,k):
 if k==KEY_Q or k==KEY_E:
  target=clampf(target+(.134 if k==KEY_E else -.134),-1.19 if final else -3.14,1.19 if final else 3.14)
 elif k==KEY_R and studio:action(w,"replay")
 elif k==KEY_G and studio and selected==1:action(w,"gown")
 elif k==KEY_V and studio:action(w,"perform")
 elif k==KEY_B:action(w,"focus")
 elif k==KEY_F:action(w,"lens")
 elif k==KEY_Y:action(w,"feeling")
 elif k==KEY_T:action(w,"stance")
 elif k==KEY_J:w.choose("save")
 elif k==KEY_C:action(w,"center")
 elif k==KEY_SPACE:action(w,"print")
 elif k==KEY_TAB and (final or studio):action(w,"model")
 else:return false
 return true
func action(w,id):
 if pending or w.g.gallery.writing:return
 var actor=w.actors[PEOPLE[selected]]
 if studio and id in ["walk","model","feeling","perform","stance"]:actor.acting.reset()
 if studio and id in ["walk","model","stance"]:actor.costume(w.g.models,false)
 match id:
  "replay":
   if not studio:return
   if reading!="":perform(w)
   step_time=-1.;speed=.0;gesture=0;expression=0
   actor.acting.replay()
  "gown":
   if not studio or selected!=1:return
   step_time=-1.;speed=.0;gesture=0
   actor.costume(w.g.models,not actor.in_dress)
   w.lens=0 if actor.in_dress else 2
  "perform":perform(w);return
  "focus":focus=not focus
  "walk":
   if step_time<0.:
    w.lens=0;step_time=.0;travelled=.0
   elif step_time<3.51:step_time=3.51
  "lens":w.lens=(w.lens+1)%3
  "feeling":expression=(expression+1)%4
  "stance":gesture=(gesture+1)%3
  "center":target=.0;orbit=.0
  "model":
   if studio and reading!="":perform(w)
   selected=(selected+1)%3;mode=0
   gesture=0 if studio else int(w.flags.get("take"+str(selected),0))
  "type":mode=(mode+1)%3
  "pair":mode=1 if mode!=1 else 2
  "print":
   if studio:action(w,"walk");return
   if final:w.finish()
   else:develop(w)
   return
  _:return
 w.pair=mode==1;w.solo=mode==0
 w.fx("clack",-18.);compose(w)
func develop(w):
 if w.g.auto_test or DisplayServer.get_name()=="headless":
  accept(w);return
 var serial=generation
 pending=true
 w.g.hud.queue_redraw()
 await RenderingServer.frame_post_draw
 if not is_instance_valid(w) or serial!=generation:return
 if w.ui!="album" or w.lvl!=7:pending=false;return
 var image=w.g.get_viewport().get_texture().get_image()
 if image!=null and not image.is_empty():
  var width=mini(image.get_width(),roundi(image.get_height()*16./9.))
  var height=mini(image.get_height(),roundi(image.get_width()*9./16.))
  image=image.get_region(Rect2i((image.get_width()-width)/2,(image.get_height()-height)/2,width,height))
  image.resize(480,270,Image.INTERPOLATE_BILINEAR)
  prints[selected]=ImageTexture.create_from_image(image)
 pending=false
 accept(w)
func accept(w):
 w.fx("snap",-7.);w.flash=.24
 w.flags["face"+str(selected)]=expression
 w.flags["take"+str(selected)]=gesture
 for k in PEOPLE:w.actors[k].visible=true;w.actors[k].attention=1.
 w.next()
 w.toast("入选  %02d / 03     《"%w.idx+TITLE[selected]+"》")
func proof(h,w,u):
 h.box(0,0,1600,654,Color("081b27ed"))
 h.word("风从海上来    /    入选作品",86,111,36,u.WHITE,h.bold)
 h.word("摄影展    03   /   03",1515,109,20,u.GOLD,h.bold,2)
 for i in 3:
  var x=86+486*i
  h.box(x,166,458,349,u.PAPER)
  if prints.has(i):
   h.draw_texture_rect(prints[i],Rect2(x+10,176,438,246),false)
  else:
   h.box(x+10,176,438,246,u.NAVY)
   h.word(NAMES[i],x+229,307,33,u.WHITE,h.bold,1)
   h.word("已选片  /  上次拍摄",x+229,358,17,u.MUTED,h.bold,1)
  h.word("%02d"%(i+1),x+24,476,18,u.BRAND,h.mono)
  h.word(TITLE[i],x+78,476,23,u.INK,h.bold)
  h.word(NAMES[i],x+430,476,18,u.BRAND,h.bold,2)
 h.word("关闭游戏后只保留选片记录。拍摄时按 J，可以单独保存照片。",87,581,19,u.MUTED)
func hud(h,w,u):
 u.frame(h,42,40,1516,822,28.)
 h.word(("潮声入眸    /    人物近景" if studio else "最后一张" if final else "第 %02d 幅   /   "%(selected+1)+TITLE[selected]),78,88,24,u.WHITE,h.bold,0,4)
 h.word("Q / E  环绕     C  回正     F  焦距     T  姿势     Y  表情     B  景深     J  存照片",1516,88,18,u.WHITE,h.bold,2,4)
 h.word("全员" if mode==2 else NAMES[selected]+"    /    "+ROLE[selected],78,739,20,u.WHITE,h.bold,0,4)
 var opts=[["save","保存 PNG"],["lens","镜头  /  "+["全身","中景","特写"][w.lens]],["stance","姿势  /  "+["自然","抬手","迎风"][gesture]],["center","机位回正"]]
 if final:
  opts[3]=["model","换人  /  "+NAMES[(selected+1)%3]]
  opts.append(["type",["双人照","四人合照","单人照"][mode]])
 opts.insert(3,["feeling","表情  /  "+FACES[expression]])
 if studio:
  if reading!="":
   h.word(reading,800,672,27,u.WHITE,h.bold,1,5)
  h.word(("G  风衣或长裙      " if selected==1 else "")+"R  回眸      V  台词      Tab  换人      空格  走动      Esc  章节",1516,739,18,u.WHITE,h.bold,2,4)
  opts[1]=["lens",["全身","中景","特写"][w.lens]+"  /  F"]
  opts[2]=["gown","换风衣" if w.actors.shen.in_dress else "换长裙"] if selected==1 else ["stance","换姿势"]
  opts[3]=["feeling",FACES[expression]+"  /  Y"]
  opts[4]=["model","换"+NAMES[(selected+1)%3]]
  opts.append(["replay","回眸  /  R"])
  opts.append(["perform","结束台词" if reading!="" else "听原声" if selected==0 else "读台词"])
  opts.append(["walk","走一段" if step_time<0. else "停下"])
 else:opts.append(["print","完成番外" if final else "选入摄影展"])
 var gap=1434./opts.size()
 for i in opts.size():
  u.chip(h,opts[i][0],opts[i][1],83+gap*i,767,gap-13,0,i==opts.size()-1,62)
