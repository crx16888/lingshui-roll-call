extends RefCounted

# Everything needed for timing has a visible cue as well as a sound cue.
func play(h):
 var g=h.g
 var r=g.coda
 var p=Vector2(g.position3.x,g.position3.z)
 if r.wind:
  var finished=g.people==3
  h.pin(r.destination(g),"接驳车" if finished else "录音机",h.SEA if finished else h.RUST,2.41)
  h.word("录音带   %02d / 03"%g.people,1542,80,23,h.IV,h.bold,2,4)
  if finished:return
  var go=r.going()
  var hue=h.SEA if go else h.GOLD
  var delta=(r.CLOSE-r.cycle) if go else r.wait_time()
  var frac=delta/(r.CLOSE-r.OPEN if go else r.PERIOD-r.CLOSE+r.OPEN)
  h.box(1298,107,249,75,h.NIGHT)
  h.wave(1315,137,11,hue,6.+16.*r.power,h.time*(1.92+r.power*4.))
  h.word(("风声掩护" if go else "距起风")+"   %.1f s"%maxf(delta,.0),1527,144,19,hue,h.bold,2)
  h.box(1316,161,212,3,Color(h.IV,.19))
  h.box(1316,161,212*frac,3,hue)
  if p.distance_to(r.destination(g))<2.93 and not go and g.freq<=0. and not g.hint:
   var label="已就位　等风起" if g.use_input else g.bindings.dynamic("提前按住 E　等风起")
   h.box(639,556,322,52,h.NIGHT)
   h.word(label+"   %.1f s"%delta,800,590,21,h.GOLD,h.bold,1)
  return
 var text="扩音器    %02d / 02"%g.people if r.part==0 else "广播    %02d / 02"%([0,1,1,2][r.part])
 if r.part==0 and g.people==2:text="扩音器已就绪"
 h.word(text,1542,78,24,h.IV,h.bold,2,4)
 if r.part==2:
  for i in 2:
   if r.broken[i]:continue
   var q=r.HISS[i]
   h.pin(q,"核心",h.RUST,2.94)
   if p.distance_to(q)<2.78:h.word(g.bindings.dynamic("V   震碎核心"),800,589,23,h.GOLD,h.bold,1,4)
 elif r.part==0:
  h.pin(r.destination(g),"扩音器" if g.people<2 else "中场",h.RUST if g.people<2 else h.SEA,2.93)
 else:
  h.box(1299,104,244,5,h.NIGHT)
  h.box(1299,104,244*(1.-r.time_left/r.HOLD),5,h.SEA)
  if not g.in_zone:h.pin(Vector2.ZERO,"信号圈",h.SEA,2.4)

func lane_map(h):
 var g=h.g
 h.panel();h.title_header("GINKGO    /    03")
 h.word("银杏路",109,215,49,h.IV,h.heavy)
 h.word("录音带　　%02d / 03"%g.people,112,271,22,h.SEA,h.bold)
 var points=g.coda.points
 var a=Vector2(g.position3.x,g.position3.z)
 var centre=Vector2(-98.,118.)
 var scl=minf(4.71,295./maxf(a.distance_to(centre),.5))
 var pos=Vector2(1068,463)
 var width=616.
 var half=width*.5/scl
 var unit=g.overview.atlas.get_width()/2048.
 var extent=Vector2.ONE*half
 var uv=Rect2((centre+Vector2.ONE*1024.-extent)*unit,extent*2.*unit)
 h.box(pos.x-310,pos.y-310,620,620,Color(.21,.34,.38))
 h.draw_texture_rect_region(g.overview.atlas,Rect2(pos-Vector2(308.,308.),Vector2(616.,616.)),uv,Color("93a7b2"))
 for i in 4:
  var place=pos+(points[i]-centre)*scl
  var name=["秋天一到","等我一下","一片叶子","接驳车"][i]
  var c=h.RUST if i==g.people else h.SEA if i<g.people else h.IV
  var y=363+53*i
  h.word("%02d"%(i+1),112,y,17,c,h.mono)
  h.word(name,170,y,22,c,h.bold)
  h.word("当前" if i==g.people else "已取回" if i<g.people else "待交接" if i==3 else "待取回",490,y,19,c,h.bold,2)
  h.draw_circle(place,12.,c)
  h.word(str(i+1),place.x,place.y+6,16,h.INK,h.mono,1)
  if i==g.people:h.ring(place.x,place.y,18.+sin(h.time*4.)*3.,h.GOLD)
 for i in g.world.supply_pos.size():
  if i in g.used:continue
  var loc=pos+(g.world.supply_pos[i]-centre)*scl
  h.box(loc.x-6,loc.y-1.5,12,3,h.SEA);h.box(loc.x-1.5,loc.y-6,3,12,h.SEA)
 var here=pos+(a-centre)*scl
 var dir=Vector2(-sin(g.yaw),-cos(g.yaw))
 h.draw_circle(here,16.,h.NIGHT)
 h.draw_colored_polygon(PackedVector2Array([here+dir*15,here+dir.rotated(2.36)*11,here-dir*4,here-dir.rotated(.78)*11]),h.IV)
 h.word(g.quest,113,637,25,h.IV,h.bold)
 h.word(g.bindings.dynamic(g.guide),113,681,19,h.DIM)
 h.word(g.bindings.dynamic("按 M 或 Tab 收起　·　游戏仍在运行"),113,817,18,h.DIM)
func stadium_map(h,origin,scale):
 var g=h.g;var r=g.coda
 for i in 3:
  var a=origin+r.SPEAKERS[i]*scale
  var c=h.RUST if i==g.people and i<2 else h.SEA if i<=g.people else h.FAINT
  h.draw_circle(a,7.,c)
  if i==mini(g.people,2):h.ring(a.x,a.y,16.,c)
 if g.people>=2:
  h.ring(origin.x,origin.y,r.RADIUS*scale,h.SEA)
 if r.part==2:
  for i in 2:
   if not r.broken[i]:h.draw_circle(origin+r.HISS[i]*scale,9.,h.RUST)
func ending(h):
 var g=h.g
 var r=g.coda
 h.word(("银杏路    /    叶落之前" if r.wind else "中心体育场    /    最后一次点名"),123,54,19,h.IV,h.bold)
 h.word("Esc  跳过",1519,54,18,h.DIM,h.regular,2)
 if r.wind:
  h.word("三盘留言已送达",800,855,22,h.SEA,h.bold,1)
 else:
  var t=g.end_clock
  if r.can_answer(g):
   h.word("广播站的同学，请回答。",800,357,47,h.IV,h.heavy,1,4)
   h.wave(707,406,47,h.RUST,15.,h.time*1.62)
   h.button("ack",g.bindings.dynamic("E     到！"),684,486,232,69,true)
  if g.player_ack:h.word("到。",800,426,64,h.IV,h.heavy,1,5)
  for i in 4:
   var x=410+218*i
   var received=(g.player_ack if i==3 else t>[4.84,9.29,14.55][i])
   var c=h.SEA if received else h.DIM
   h.word(["赵原","林夏","小舟","你"][i],x,852,21,c,h.bold)
   if received:h.wave(x+66,844,15,c,15.,h.time*2.36)
   else:h.stroke(x+66,844,x+119,844,Color(c,.42),1.43)
func result(h,won):
 var g=h.g;var r=g.coda
 h.title_header("DEBRIEF    /    03" if r.wind else "DEBRIEF    /    04")
 var name="留言已送达" if r.wind else "全员到齐"
 h.word(name if won else "信号中断",97,232,67,h.IV,h.heavy)
 var scope=("银杏路　　/　　取回 %d 盘录音带"%g.people if r.wind else "中心体育场　　/　　第 %d 遍广播"%([1,1,1,2][r.part]))
 h.word(scope,104,292,24,h.SEA if won else h.RUST,h.bold)
 var story="树叶夹进了书里。还有人在等下一张合照。" if r.wind else "广播站的同学，这次也有人替你点名。"
 var help="贴近录音机，提前按住 E，等风起再取出录音带。" if r.wind else "干扰核心发光时，射击或靠近按 V 就能击碎它。"
 h.word(story if won else g.bindings.dynamic(help),103,370,21,h.DIM)
 var all=[["消灭",str(g.kills)],["暴击",str(g.crits)],["命中率","%d%%"%roundi(g.hits*100./maxi(g.shots,1))],["用时",h.clocktime(g.elapsed)]]
 for i in 4:
  h.word(all[i][0],104+i*164,457,18,h.DIM,h.bold)
  h.word(all[i][1],104+i*164,514,43,h.IV,h.nums)
 if won:
  if r.wind:h.button("finale","终章　全员到齐" if g.coda.saves.finale.is_empty() else "继续　全员到齐",100,582,349,64,true)
  else:h.button("chapters","章节选择",100,582,349,64,true)
  h.button("restart","再来一次",100,661,349)
  h.button("home","返回标题",100,715,349)
  var note="已完成「"+("叶落之前" if r.wind else "全员到齐")+"」"
  if g.help_active:note+="　 ·　 减少追击"
  if g.perfect:note+="　 ·　 无伤"
  if g.debrief_best:note+="　 ·　 个人纪录"
  h.word(note,102,809,20,h.SEA,h.bold)
 else:
  var restore=not g.active_save().is_empty()
  h.button("retry" if restore else "restart","回到存档点" if restore else "再来一次",100,580,328,62,true)
  var y=652
  if restore and g.same_fail>=2 and not g.help_active:h.button("assist_retry","减少追击后重试",100,y,328);y+=52
  if restore:h.button("restart","从头开始",100,y,328);y+=52
  h.button("home","返回标题",100,y,328)
