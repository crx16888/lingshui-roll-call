extends RefCounted
# Marginalia from campus life. These are optional and independent of task progress.
const NOTES=[
 [0,Vector3(2.47,1.08,-5.15),"值班台","寄存的雨伞","伞柄上贴着一圈白胶布。\n「借走不用登记。哪天下雨了，再放一把回来。」","paper"],
 [0,Vector3(17.6,1.84,-15.69),"走廊尽头","加油站的反面","横幅的背面还有半句话。\n「也可以不背了。现在下楼，食堂还有红豆汤。」","paper"],
 [0,Vector3(24.22,1.24,-6.91),"201 讲台","最后一截粉笔","有两种字迹。一个写「离考试还有七天」。\n另一个把七描得很粗，旁边画了七个小太阳。","paper"],
 [1,Vector3(-9.56,1.45,-8.02),"01 号窗","汤罐边的记号","师傅拿粉笔在菜单边上画正字。\n每卖五罐，他就往炉子里添一把炭。","bag"],
 [1,Vector3(9.99,1.38,-8.02),"豆浆窗口","吸管的颜色","「蓝色那根，没加糖。」\n袋子里明明只有一杯，她还是给了两根吸管。","bag"],
 [1,Vector3(-11.42,1.27,1.31),"回收口","回来的勺子","去年丢在这里的那把小勺子，居然又出现了。\n柄上歪歪扭扭刻了一个舟字。","card"],
 [2,Vector3(4.02,1.95,5.18),"中庭导视","从前有一张票","艺文空间的旧票根，检票口撕掉了半边。\n片名没了，还看得清最后一排的两个连座。","paper"],
 [2,Vector3(-3.76,1.24,-6.21),"咖吧","多出来的杯套","有人在杯套上写了很长的推导。\n最后一行字很小。「算到这儿，咖啡凉了。」","bag"],
 [2,Vector3(1.31,1.12,-3.01),"电子书画台","橘子失踪案","小舟说画个圆，再咬掉一口，就能认出我们。\n赵原说那是一个画坏的月亮。","paper"],
 [3,Vector3(0.,1.82,.12),"西门","脚印朝哪儿去","雪里有两排反向的鞋印。\n一排跑向校门外，一排到了门口，想起没带底片。","crunch"],
 [3,Vector3(-227.08,1.21,225.43),"相馆工作桌","照片背后的算式","四个人，两次快门，印五张。\n多出来的那张给谁？老板说，贴墙上，明年认人。","snap"],
 [3,Vector3(-284.,1.22,242.04),"水果摊","装进兜里的太阳","一斤橘子，多称了一个。\n「拿着吧，放在兜里捂热了再吃。」","bag"],
 [4,Vector3(-9.94,1.47,2.46),"器材柜","电池的去向","电池上都用胶布贴着日期。\n最早的那颗上写着「大一，别用，漏液」。","card"],
 [4,Vector3(-4.23,1.13,-5.29),"话筒旁","试音","「一，二，三……」\n小舟忘了开录音键。于是大家又笑了一遍。","knock"],
 [4,Vector3(6.,1.57,1.53),"三脚架","十秒钟有多长","三秒跑过去，两秒把围巾理好。\n剩下五秒，正好够林夏想起那道题。","snap"],
 [6,Vector3(-12.,1.1,.55),"星海广场","录音笔的背面","贴了两小条胶带。写着「高数」的那条有些旧了。\n另一条还很新，写着「黄海」。","card"],
 [6,Vector3(0.,1.16,.55),"海滨步道","一道桥梁题","180 + 460 + 180 = 820。\n她在主桥的跨径下面，画了条很小的船。","paper"],
 [6,Vector3(15.,1.08,6.6),"三脚架","胶片袋","「毕业照不要都穿学士服。」\n后来冲洗出来，四个人穿着四件冬衣。","snap"],
 [7,Vector3(-17.85,1.25,.75),"灯塔","风向","沈弦的铅笔字。\n「四点半，南风。四点五十，风向变了，她的围巾往我这边飘。」","paper"],
 [7,Vector3(12.45,1.26,5.916),"咖啡屋","三只杯套","杯套上的名字都是她们自己写的。\n许棠画了台相机，林夏画了朵雪花，沈弦画了一条波浪。","bag"],
 [7,Vector3(1.99,1.46,11.52),"摄影展","留白","第十张照片的位置一直空着。\n「你拍了我们这么久，也该轮到你站进来了。」","snap"]
]
const INK=Color("0c2530")
const FILL=Color("f5edd7")
const RED=Color("ad4829")
var nearest=-1
var page=0
var back=""
var notebook=false
func pages(w):
 return w.flags.get("pages",[])
func tick(w):
 nearest=-1
 if w.fight or w.ui!="" or w.count>0.:return
 var p=w.g.position3
 var best=2.62
 for i in NOTES.size():
  var q=NOTES[i]
  if q[0]!=w.lvl:continue
  var d=w.b.xz(q[1]-p).length()
  if d<best:
   nearest=i;best=d
func hints(h,w):
 if w.fight or w.count>0:return
 var cam=w.g.camera
 for i in NOTES.size():
  var note=NOTES[i]
  if note[0]!=w.lvl:continue
  var p=note[1]
  if p.distance_to(cam.position)>5.7 or cam.is_position_behind(p) or i in pages(w):continue
  var v=cam.to_local(p)
  var at=Vector2(800,450)+Vector2(v.x,-v.y)*450./tan(deg_to_rad(cam.fov*.5))/maxf(.05,-v.z)
  if at.y<144. or at.y>760. or at.x<86. or at.x>1510.:continue
  var f=.5+.5*sin(h.time*2.34)
  h.draw_circle(at,9+4*f,Color(INK,.41))
  h.draw_circle(at,3.4,h.GOLD)
  h.ring(at.x,at.y,6.+f*3.,Color(h.GOLD,.65))
 if nearest>=0:
  var msg=NOTES[nearest][3]
  h.box(52,733,284,52,Color(INK,.92))
  h.keycap(h.g.bindings.token("R"),67,744,36,h.GOLD)
  h.word(msg,119,768,19,h.GOLD,h.bold)
func open(w,archive=false):
 notebook=archive
 if archive:
  page=pages(w).back() if pages(w).size()>0 else -1
 else:
  if nearest<0:return
  page=nearest
  if page not in pages(w):
   var data=pages(w).duplicate()
   data.append(page);w.flags.pages=data;w.store_game()
  w.fx(NOTES[page][5],-11.)
 back=w.ui
 w.panel("notes")
func action(w,id):
 if id=="close":
  w.panel(back);return
 if page<0:return
 var data=pages(w)
 page=data[posmod(data.find(page)+(1 if id=="right" else -1),data.size())]
 w.fx("paper",-17.)
func draw(h,w):
 h.draw_rect(h.BG,Color(INK,.61))
 h.box(376,151,868,606,Color(INK,.46))
 h.box(365,140,870,606,FILL)
 h.box(365,140,11,606,RED)
 h.box(1085,140,58,93,RED)
 h.word("%02d"%pages(w).size(),1114,192,23,h.IV,h.mono,1)
 h.word("/ 21",1114,217,14,h.IV,h.mono,1)
 h.word("凌水随手记   /   "+("还没有收集到字条" if page<0 else NOTES[page][2]),430,217,23,RED,h.bold)
 h.word("沿路留意金色光点" if page<0 else NOTES[page][3],428,317,46,INK,h.bold)
 var body="教学馆里先看看值班台和走廊的加油站。\n靠近金色光点按 R，读过的字条会夹在这里。" if page<0 else NOTES[page][4]
 for j in 4:h.stroke(433,411+j*53,1163,411+j*53,Color("405e6938"),1.)
 var n=0
 for line in body.split("\n"):
  h.word(line,435,399+n*53,23,INK)
  n+=1
 h.word("大四   ·   冬季学期",1154,558,17,RED,h.bold,2)
 var id=0
 for item in [["close","合上手记"],["left","上一张"],["right","下一张"]]:
  if id>0 and pages(w).size()<2:break
  var x=435+id*243
  var lit=h.hot(item[0],Rect2(x,626,225,58))
  h.box(x,626,225,58,RED if lit else INK)
  h.word(item[1],x+112,663,21,FILL,h.bold,1)
  id+=1
