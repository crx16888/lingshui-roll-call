extends RefCounted
const SHOT=preload("res://winter/shopfront.webp")
const S=preload("res://winter/story.gd")
const INK=Color("102632")
const BLUE=Color("0d242fef")
const NAVY=Color("0e2938")
const WHITE=Color("fff9eb")
const PAPER=Color("f5ecd5")
const GOLD=Color("ffd187")
const BRAND=Color("a53e26")
const MUTED=Color("aac2c9")
const ICE=Color("8ce3df")
const EDGE=Color("d0e9f236")
const RUST=Color("ff8859")
func draw(h,w):
 match w.ui:
  "hub":hub(h,w)
  "notes":w.book.draw(h,w)
  "pause":pause(h,w)
  "failed":failed(h,w)
  "summary":summary(h,w)
  "talk":talk(h,w)
  "puzzle":w.puzzle.draw(h)
  "album":album(h,w)
  "align":align_photo(h,w)
  "":play(h,w)
 if w.duration>0. and not w.free and w.ui in ["","align","album"]:
  var width=h.bold.get_string_size(w.tip,0,-1,20).x+54
  h.box(800-width*.5,157,width,48,BLUE)
  h.word(w.tip,800,189,20,GOLD,h.bold,1)
 if w.save_issue:h.word("自动存档未写入",804,39,17,RUST,h.bold,1,4)
 if h.g.options.fps and not w.free:h.word(str(int(Engine.get_frames_per_second()))+" FPS",1540,155,16,WHITE,h.mono,2,4)
 if w.fade>.0:h.draw_rect(h.BG,Color(INK,w.fade))
 if w.flash>.0:h.draw_rect(h.BG,Color(WHITE,w.flash*(2.8 if h.g.options.flash else .44)))
 if w.ui in ["","album"]:h.g.gallery.draw(h,h.g)
func chip(h,id,label,x,y,w,n=0,on=false,height=56):
 var hot=h.hot(id,Rect2(x,y,w,height))
 var a=GOLD if hot else PAPER if on else Color("223d49fa")
 var c=INK if hot or on else WHITE
 h.box(x,y,w,height,a)
 if n>0:
  h.word("%02d"%n,x+22,y+height*.5+6,16,BRAND if on or hot else ICE,h.mono)
  h.word(label,x+64,y+height*.5+8,21,c,h.bold)
 else:h.word(label,x+w*.5,y+height*.5+7,20,c,h.bold,1)
 if hot:h.box(x,y,4,height,RUST)
func shade(h,l=.55):
 h.draw_rect(h.BG,Color(.015,.052,.074,l))
func frame(h,x,y,width,height,arm=25.,c=WHITE):
 for d in [0,1]:
  for j in [0,1]:
   var a=x+d*width;var b=y+j*height
   h.stroke(a,b,a+(1-d*2)*arm,b,c,2.)
   h.stroke(a,b,a,b+(1-j*2)*arm,c,2.)
func hub(h,w):
 for i in 80:h.box(i*20,0,20,900,Color(INK,.88-.45*smoothstep(.0,58.,i)+.37*smoothstep(48.,70.,i)))
 h.word("凌 水   /   晚 点 名       +       冬 季 扩 展 篇",81,78,19,GOLD,h.bold)
 h.word("考完见",76,173,79,WHITE,h.heavy)
 h.word("两个冬天，同一张没拍清的照片。",83,221,23,WHITE)
 for i in 5:
  var y=269+i*91
  var hot=h.hot("slot"+str(i),Rect2(81,y,636,82))
  var lit=hot or (i==0 and h.mouse and h.hover=="")
  var c=INK if lit else WHITE
  h.box(81,y,636,82,PAPER if lit else Color("102631c7"))
  h.word("%02d"%(i+1),107,y+51,29,BRAND if lit else GOLD,h.mono)
  h.word(S.TITLES[i],184,y+35,26,c,h.bold)
  h.word(S.PLACES[i],185,y+63,17,Color("39535a") if lit else MUTED)
  var status="继续   %02d"%(w.saved[str(i)]+1) if w.saved.has(str(i)) else "已完成" if w.done.has(str(i)) else "开始"
  h.word(status,649,y+48,17,c,h.bold,2)
  h.arrow(679,y+41,BRAND if lit else GOLD)
 h.word("日常与番外",1124,198,32,WHITE,h.bold)
 h.word("6 听海    /    7 摄影展    /    8 人物近景",1126,236,17,MUTED)
 for j in 8:
  var y=248+j*56
  var id=str(j+5)
  var hot=h.hot("slot"+id,Rect2(1119,y,390,55))
  if j>=6 and not hot:h.box(1119,y,390,55,Color("873c24dd" if j==6 else "166367e6"))
  if hot:h.box(1119,y,390,55,Color("214553ec"))
  h.stroke(1127,y,1508,y,EDGE)
  h.word(("K6" if j==6 else "K7") if j>=6 else "%02d"%(j+1),1129,y+34,16,GOLD,h.bold if j>=6 else h.mono)
  h.word(S.SHORTS[j],1180,y+35,21,GOLD if hot else WHITE,h.bold)
  if w.done.has(id):h.word("留念",1493,y+34,16,ICE,h.bold,2)
  elif w.saved.has(id):h.word("继续",1493,y+34,16,GOLD,h.bold,2)
  else:h.arrow(1487,y+27,MUTED)
 h.word("同伴使用普通话  ·  部分对白仅字幕",1127,730,18,MUTED)
 h.stroke(81,755,1511,755,EDGE)
 chip(h,"peace","战斗    /    "+("安静收听" if w.quiet else "正常射击"),81,790,253)
 h.word("各章独立存档    ·    按 1 – 5 开始主线",374,825,18,WHITE)
 chip(h,"home","返回主菜单",1302,790,209)
func talk(h,w):
 if w.lvl==7 and w.branch=="date":w.exhibit.proof(h,w,self)
 h.box(0,0,1600,30,INK);h.box(0,870,1600,30,INK)
 var height=216
 h.box(0,654,1600,height,Color("0b202bed"))
 h.box(89,654,87,4,GOLD)
 h.word(w.by,91,705,21,GOLD,h.bold)
 var lines=w.line.split("\n")
 var i=0
 for s in lines:
  var fs=mini(29,floori(1370./maxi(s.length(),1)))
  h.word(s,90,750+i*37,fs,WHITE,h.regular)
  i+=1
 if w.special in ["card","answer","ticket","wave","menu","notice"]:
  var wave=w.special=="wave"
  var card=w.special in ["card","answer"]
  var x=88;var y=102
  var sheet=PAPER if not wave else BLUE
  h.box(x+4,y+6,440,173,Color(INK,.24))
  h.box(x,y,440,173,sheet)
  h.box(x,y,5,173,BRAND if not wave else ICE)
  if wave:
   h.word("REC   /   12. 21",x+25,y+40,18,ICE,h.mono)
   h.wave(x+27,y+89,96,GOLD,34.,h.time*3.)
   h.word("电台  92.6     ·     声音档案",x+27,y+146,18,WHITE,h.bold)
  elif card:
   h.word("高数   /   07      ·      罗尔定理",x+26,y+40,18,BRAND,h.bold)
   h.stroke(x+25,y+56,x+407,y+56,Color(INK,.3))
   h.word("闭区间连续，开区间可导",x+25,y+94,23,INK,h.bold)
   h.word("存在一点，导数为零" if w.special=="answer" else "两端的函数值 …………",x+25,y+138,21,INK)
  else:
   var txt={"ticket":["西山    /    中心食堂","取餐号     0 2 7","请保存好您的小票"],"notice":["第一教学馆     /     201","有声自习室","离开时请带好随身物品"],"menu":["中心食堂   /   热食","杂粮煎饼       6 元","可另外加蛋、加薄脆"] if w.lvl==1 else ["伯川 101   /   咖吧","今日暖饮","燕麦拿铁   ·   美式   ·   柚子茶"]}[w.special]
   for j in 3:h.word(txt[j],x+25,y+42+49*j,28 if j==1 else 18,BRAND if j==0 else INK,h.bold)
 if w.wait>0.:
  h.box(92,818,380,4,EDGE);h.box(92,818,380*(1.-w.wait/5.),4,GOLD)
  h.word("等一等     %.1f"%w.wait,502,828,20,GOLD,h.mono)
 else:
  for j in w.prompt.size():chip(h,"a"+str(j),w.prompt[j],90+457*j,802,438,j+1,j==0,50)
 h.word("ESC   暂停",1511,705,16,MUTED,h.mono,2)
func play(h,w):
 var g=h.g
 if w.free and not w.fight:return
 if w.armed:h.combat_display()
 w.book.hints(h,w)
 var dis=w.nav.distance(w)
 var close=w.nav.close(w)
 var top=52
 var label=w.steps[w.idx][2]
 var len=maxf(358.,h.bold.get_string_size(label,0,-1,23).x+66.)
 h.box(53,top,len,94,Color("0d2532de"))
 h.box(53,top,4,94,GOLD if not w.night else ICE)
 h.word(("番外 " if w.lvl>=6 else "日常 " if w.shorts else "冬季 ")+("%02d"%(w.lvl+1))+"    /    "+w.title,78,top+32,16,GOLD if not w.night else ICE,h.bold)
 h.word(" %02d / %02d"%[w.idx+1,w.steps.size()],len+31,top+32,15,MUTED,h.mono,2)
 h.word(label,77,top+72,23,WHITE,h.bold)
 h.box(53,top+92,len*(w.idx+1.)/w.steps.size(),2,ICE)
 if w.fight:
  h.box(631,53,338,74,BLUE)
  h.word("信号同步     %04.1f s"%maxf(.0,w.limit),800,98,25,GOLD,h.bold,1)
  h.box(631,123,338*(1.-fmod(w.limit,1.)),3,ICE)
  h.word(g.bindings.dynamic("左键  射击     右键  瞄准     R  换弹     Q  信标     V  推击") if w.armed else "正在安静收听",800,853,18,WHITE,h.bold,1,4)
 else:
  h.word(S.PLACES[w.lvl],1541,73,22,WHITE,h.bold,2,4)
  h.word(("交卷以后" if w.lvl>=6 else "明年秋天" if w.lvl==5 else "今冬" if w.night or w.lvl==4 else "去年冬天")+"   /   "+S.HOURS[w.lvl][int(w.night)],1541,105,17,WHITE,h.bold,2,4)
  if close:
   var key=g.bindings.token("E")
   var t=w.steps[w.idx][3]
   var width=h.bold.get_string_size(t,0,-1,23).x+119
   var x=800-width*.5
   h.box(x,557,width,62,BLUE);h.box(x,557,width,3,GOLD)
   h.keycap(key,x+20,574,42,GOLD);h.word(t,x+81,596,23,WHITE,h.bold)
  else:pin(h,w,dis)
  h.draw_circle(h.CENTRE,3.1,Color(INK,.55));h.draw_circle(h.CENTRE,1.8,WHITE)
  if w.count>0:
   h.box(702,88,196,68,BLUE);h.word("%04.1f"%w.count,800,135,33,GOLD,h.mono,1)
  var keys=g.bindings.token("WASD")+g.bindings.dynamic("  移动    Shift  快跑    E  互动")
  if w.nav.follow:keys="自动步行中    /    WASD 或 "+w.guide_label()+" 停下"
  h.box(52,804,553,49,Color("0a2331d0"))
  h.word(keys,73,836,17,WHITE,h.bold)
  h.word(w.guide_label()+"  引路    ESC  任务",583,836,16,GOLD,h.bold,2)
  if w.hand.item!="":
   var act={"pancake":"咬一口","coffee":"喝一口","recorder":"回放","print":"翻看背面","orange":"转一转","card":"翻面","ticket":"查看"}
   h.word(g.bindings.dynamic("F   ")+act.get(w.hand.item,"查看"),1541,841,18,WHITE,h.bold,2,4)
  if w.lvl==3:h.word("© OpenStreetMap contributors  /  ODbL",1542,872,13,WHITE,h.mono,2,3)
 if w.radio.remain>0. and g.options.subtitles:
  var text=w.radio.title+"    /    "+w.radio.caption
  var width=h.bold.get_string_size(text,0,-1,22).x+58.
  h.box(800-width*.5,683,width,59,BLUE)
  h.word(text,800,721,22,WHITE,h.bold,1)
 elif w.intro>0. and not w.fight and not w.shorts:
  var s=S.LEADS[w.lvl] if not w.night else "一年后   /   大雪"
  var a=clampf(minf(w.intro,4.65-w.intro)*1.45,0.,1.)
  h.box(447,674,706,68,Color(INK,a*.73))
  h.word(s,800,719,25,Color(WHITE,a),h.bold,1)
func pin(h,w,d):
 var g=h.g
 var mark=w.stroll.pin(w)
 var q=w.b.world_point(w.nav.hint,.55)
 var indirect=w.nav.hint.distance_to(w.nav.target)>2.45
 if not indirect:q=Vector3(mark.x,maxf(.84,mark.y+.22),mark.z)
 var p=g.camera.to_local(q)
 var v=Vector2(p.x,-p.y)*450./tan(deg_to_rad(g.camera.fov*.5))/maxf(.05,-p.z)
 if p.z>=0.:v=Vector2(910. if p.x>=0 else -910.,0)
 var edge=absf(v.x)>685 or absf(v.y)>228
 var pos=Vector2(800,450)+v/maxf(1.,maxf(absf(v.x)/685,absf(v.y)/228))
 var x=pos.x;var y=pos.y+sin(h.time*2.8)*2.3
 var c=ICE if w.night else GOLD
 h.draw_circle(Vector2(x,y),16,BLUE)
 if edge:
  var u=v.normalized()
  h.draw_colored_polygon(PackedVector2Array([pos+u*10.,pos-u*6+u.orthogonal()*7,pos-u*4,pos-u*6-u.orthogonal()*7]),c)
 else:
  h.ring(x,y,9,c);h.draw_circle(Vector2(x,y),3,c)
 h.box(x-44,y+22,88,29,BLUE)
 h.word("转弯" if indirect else "%d m"%ceili(d),x,y+43,16,WHITE,h.bold,1)
func pause(h,w):
 shade(h,.73)
 h.word("考完见",109,147,56,WHITE,h.heavy)
 h.word(S.PLACES[w.lvl]+"   /   "+w.title,112,203,23,GOLD,h.bold)
 h.word("当前任务     %02d / %02d"%[w.idx+1,w.steps.size()],112,310,19,ICE,h.bold)
 h.word(w.steps[w.idx][2],111,368,32,WHITE,h.bold)
 h.word("章节进度已记在这台设备上。",112,423,20,MUTED)
 var lit=h.hot("notes",Rect2(111,461,412,68))
 h.box(111,461,412,68,GOLD if lit else Color("25424d"))
 h.word("翻开凌水随手记     ·     %02d / 21"%w.book.pages(w).size(),143,504,22,INK if lit else WHITE,h.bold)
 h.arrow(489,496,INK if lit else GOLD)
 h.word(h.g.bindings.dynamic("E  互动      F  使用手中的物品      J  保存游戏画面"),111,605,19,WHITE)
 h.word(w.guide_label()+h.g.bindings.dynamic("  自动走向任务点      H  隐藏界面      R  阅读附近字条"),111,651,19,WHITE)
 h.word("数字键选对话      Esc  继续      未进入战斗时可以就近到达",111,697,19,WHITE)
 var ids=[["resume","继续"],["retry","从当前任务重来"],["restart","从本章开头重玩"],["opt","画面与声音"],["hub","冬季章节选择"],["home","返回主菜单"]]
 if w.before=="" and not w.fight:ids.insert(1,["assist","就近到达任务点"])
 if not OS.has_feature("web"):ids.insert(-2,["open","打开留影文件夹"])
 for i in ids.size():chip(h,ids[i][0],ids[i][1],1041,153+i*76,395,0,i==0,64)
func failed(h,w):
 shade(h,.65)
 h.word("信号中断",800,363,54,WHITE,h.bold,1)
 h.word("已保留本段开始前的进度。也可以在播出前选择安静收听。",800,442,22,GOLD,h.bold,1)
 chip(h,"retry","重新接收",484,535,300,0,true)
 chip(h,"hub","章节选择",816,535,300)
func summary(h,w):
 shade(h,.69)
 var d=w.flags
 var story=[
 ["等了整整五秒，她终于记起来了。","你只提示了两个字。她觉得这也算作弊。","题卡上的箭头，轮到你来背了。"][int(d.get("study",0))],
 "多出来的那颗煎蛋，最后一人分了一半。" if d.get("egg",false) else "那只纸袋里，除了早餐，还有送给电台的一节电池。",
 ["杯套上，悄悄写下了一次约会。","杯套上画着四个人，一人一瓣橘子。","杯套上写着，睡醒再出发。"][int(d.get("invite",1))],
 "相片背签    /    "+["四个人，一个都别少。","下一张，换我按快门。","明年，还是这里。"][int(d.get("inscription",0))],
 "照片清楚了。你也在里面。"]
 h.word("日常与番外   /   留念" if w.shorts else "考完见   /   第 %02d 章完成"%(w.lvl+1),141,169,22,GOLD,h.bold)
 h.word(w.title,135,290,82,WHITE,h.bold)
 h.word(w.exhibit.ENDINGS[int(d.get("partner",0))] if w.lvl==7 else "没按下录音键的那个下午，反而记得最清楚。" if w.lvl==6 and d.get("tide",0)==1 else "收进抽屉  ·  "+S.ITEMS[w.lvl] if w.shorts else story[w.lvl],143,381,30,WHITE,h.bold)
 h.word("已完成   %02d   /   13      ·      进度自动保存在本机"%w.done.size(),142,461,19,MUTED)
 h.stroke(143,529,1450,529,EDGE)
 chip(h,"next",("继续    /    "+(S.TITLES[w.slot+1] if w.slot<4 else S.SHORTS[w.slot-4] if w.slot<12 else S.TITLES[0])),142,641,390,0,true,66)
 chip(h,"hub","冬季章节",553,641,246,0,false,66)
 chip(h,"home","返回主菜单",821,641,246,0,false,66)
func album(h,w):
 if w.lvl==7:w.exhibit.hud(h,w,self);return
 frame(h,37,37,1526,826,36.)
 h.word(("星海湾   /   " if w.lvl==6 else "凌水   /   ")+("考完去看海" if w.lvl==6 else "明年秋天" if w.lvl==5 else "冬季特别节目")+"    ·    "+("林夏" if w.lvl==6 and w.solo else "两个人" if w.pair else "全员到齐"),76,85,22,WHITE,h.bold,0,5)
 var date=w.lvl==6 or w.flags.get("invite",1)==0
 var choices=[["save","保存  PNG"],["retake","再拍一张"],["finish","完成本章"]]
 if w.lvl==6:
  h.word("Q / E  转动机位      F  切镜头      J  保存",1515,85,18,WHITE,h.bold,2,4)
  var lens_name=["标准","中景","特写"][w.lens]
  choices=[["save","保存 PNG"],["pair","四人合照" if w.pair else "两人合照"],["pair" if w.solo else "solo","四人合照" if w.solo else "给林夏拍"],["lens","镜头  /  "+lens_name],["retake","重新摆机位"],["finish","完成番外"]]
  if w.solo:choices[2][0]="group"
  for j in choices.size():chip(h,choices[j][0],choices[j][1],87+j*239,769,228,0,j==0,59)
  return
 if date:choices.insert(1,["pair","四人合照" if w.pair else "和林夏单独拍"])
 var x=800-140*choices.size()
 for i in choices.size():chip(h,choices[i][0],choices[i][1],x+280*i,769,260,0,i==0,59)
func align_photo(h,w):
 var center=Vector2(800,450)+w.aim
 # Clip a real daytime viewport capture to the central field of the winter composition.
 var rect=Rect2(center.x-428,center.y-233,856,466)
 var crop=Rect2(Vector2(372.,217.)*Vector2(SHOT.get_size())/Vector2(1600,900),rect.size*Vector2(SHOT.get_size())/Vector2(1600,900))
 h.draw_texture_rect_region(SHOT,rect,crop,Color(1.,.94,.76,.61 if not w.aligned else .17))
 frame(h,370,215,860,470,49.,Color(INK,.6))
 frame(h,372,217,856,466,49.,WHITE)
 frame(h,center.x-428,center.y-248+15,856,466,55.,ICE if w.aligned else GOLD)
 h.box(385,58,830,61,BLUE)
 h.word("拖动金色取景框与白框重合    /    也可以用方向键校正",800,98,22,WHITE,h.bold,1)
 h.ring(center.x,center.y,16,ICE if w.aligned else GOLD)
 chip(h,"aim","空格    自动校正",470,759,320)
 chip(h,"snap","回车    按快门",815,759,320,0,true)
