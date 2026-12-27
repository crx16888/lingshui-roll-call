extends Control
const IV=Color("f1f1e7")
const DIM=Color("acbec4")
const FAINT=Color("8298a2")
const RUST=Color("ff7f45")
const GOLD=Color("ffd49c")
const SEA=Color("67eed0")
const RED=Color("ff634e")
const INK=Color("07151b")
const NIGHT=Color(.017,.053,.075,.87)
const SHADE=Color(.0,.013,.032,.53)
const CENTRE=Vector2(800,450)
const BG=Rect2(0,0,1600,900)
var g
var ending_ui=preload('res://code/coda_hud.gd').new()
var regular:Font
var bold:Font
var nums:Font
var mono:Font
var heavy:Font
var art=preload("res://art/title.png")
var pin_sides=[0,0]
var labels=[]
var spots=[]
var hover=""
var kb=0
var time=0.
var mouse=true
var active=""
var cache={}
var font_scale=1.
var chalk=Color("d3dde0")
func system(names,w):
 if OS.has_feature("web") or OS.get_name()=="Linux":return preload("res://art/type/bold.otf")
 var f=SystemFont.new()
 f.font_names=PackedStringArray(names)
 f.font_weight=w
 f.fallbacks=[preload("res://art/type/bold.otf") if w>500 else preload("res://art/type/regular.otf")]
 f.allow_system_fallback=true
 return f
func start(game):
 g=game
 size=Vector2(1600,900)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 regular=preload("res://art/type/regular.otf")
 bold=preload("res://art/type/bold.otf")
 heavy=bold
 nums=system(["DIN Condensed","Arial Narrow","Helvetica Neue","Roboto Condensed","Liberation Sans Narrow"],700)
 mono=system(["Menlo","Monaco","Consolas","DejaVu Sans Mono","Courier New"],600)
func word(s,x,y,sz=21,c=IV,f=null,align=0,shadow=0):
 if f==null:f=regular
 var p=Vector2(x,y)
 if align!=0:
  var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
  p.x-=w*(.5 if align==1 else 1.)
 if shadow>0:draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,shadow,Color(.01,.025,.031,.83))
 draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func box(x,y,w,h,c):
 draw_rect(Rect2(x,y,w,h),c)
func stroke(x1,y1,x2,y2,c,w=1.):
 draw_line(Vector2(x1,y1),Vector2(x2,y2),c,w,true)
func wave(x,y,n,color,amp=1.,phase=0.):
 for i in n:
  var r=sin(i*.171+phase)*sin(i*.639-.76*phase)
  var h=(.18+.76*absf(r))*(.31+.69*absf(cos(i*.173+phase*.71)))*amp
  box(x+4*i,y-h,2.,maxf(h*2,1.65),color)
func keycap(s,x,y,w=34.,col=IV):
 draw_rect(Rect2(x,y,w,29),Color(.057,.101,.122,.85))
 draw_rect(Rect2(x,y,w,29),Color(col,.55),false,1.)
 word(s,x+w*.5,y+21.,15,col,mono,1)
func arrow(x,y,col,dir=1):
 stroke(x-5*dir,y-6,x+1*dir,y,col,2.3)
 stroke(x-5*dir,y+6,x+1*dir,y,col,2.3)
func ring(x,y,r,c):
 draw_arc(Vector2(x,y),r,0.,TAU,32,c,1.6,true)
func radio_icon(x,y,c,scale=1.):
 var o=Vector2(x,y)
 draw_circle(o,3.15*scale,c)
 for i in [7.,12.,17.]:
  for j in [0.,PI]:
   draw_arc(o,i*scale,j-.77,j+.77,16,c,1.9*scale,true)
 stroke(x,y+4*scale,x-4.9*scale,y+16*scale,c,1.8*scale)
 stroke(x,y+4*scale,x+4.9*scale,y+16*scale,c,1.8*scale)
func signalbars(x,y,power,c):
 for i in 8:
  var h=4+i*2
  box(x+5*i,y-h,3,h,c if power*8>i else Color(c,.2))
func button(id,label,x,y,w=304,h=49,primary=false,small=false):
 var r=Rect2(x,y,w,h)
 var lit=hot(id,r)
 if primary:
  box(x,y,w,h,GOLD if lit else RUST)
  word(label,x+24,y+h*.5+9,25,INK,heavy)
  for p in (2 if lit else 1):arrow(x+w-23-p*8,y+h*.5,INK)
 elif small:
  box(x,y,w,h,Color(1.,1.,1.,.144 if lit else .053))
  word(label,x+w*.5,y+h*.5+7,19,RUST if lit else IV,bold,1)
 else:
  if lit:
   box(x,y,w,h,Color(.88,.94,1.,.103))
   box(x,y,3,h,RUST)
  word(label,x+24,y+h*.5+8,22 if not lit else 23,RUST if lit else IV,bold)
  if lit:arrow(x+w-23,y+h*.5,RUST)
func hot(id,r):
 var n=spots.size()
 var lit=r.has_point(get_local_mouse_position()) if mouse else kb==n
 if lit:hover=id
 spots.append([id,r])
 return lit
func move_select(i):
 if spots.is_empty():return
 mouse=false
 kb=posmod(kb+i,spots.size())
 g.sound.fx("clack",-25.,1.42)
func clicked(p):
 for item in spots:
  if item[1].has_point(p):return item[0]
 return ""
func focused():
 if spots.is_empty():return ""
 return spots[clampi(kb,0,spots.size()-1)][0]
func title_header(label):
 radio_icon(86,75,RUST,1.06)
 word("LINGSHUI    /    ROLL CALL",122,82,18,IV,mono)
 word(label,1521,81,17,DIM,mono,2)
 line_across(113)
func line_across(y):
 stroke(75,y,1525,y,Color(DIM,.33),1.)
func _draw():
 spots.clear();hover=""
 if not g or g.gallery.writing:return
 time=g.scene_time
 if g.winter!=null and g.state not in ["settings","keys","tuner","credits"]:
  g.winter.draw(self);return
 match g.state:
  "menu":menu()
  "site":site_picker()
  "chapters":chapter_page()
  "archive":g.archive.draw(self)
  "tuner":g.tuner.draw(self)
  "streaming":g.webmaps.draw(self)
  "district":district()
  "loading":loading()
  "play":
   if not g.free_hide or g.mappressed:play()
  "settings":settings()
  "keys":key_settings()
  "pause":pause_screen()
  "help":help_page()
  "credits":credits()
  "dead","victory","ending":results()
  "confirm":confirm()
 if g.state=="play" and g.intro_flash>0.:
  draw_rect(BG,Color(.012,.039,.057,g.intro_flash))
 if g.state in ["play","ending"] and g.options.subtitles and not g.sound.caption.is_empty() and not g.mappressed:subtitles()
 if g.gallery.can_capture(g):g.gallery.draw(self,g)
 if g.options.fps and g.state=="play" and not g.free_hide:
  word(str(int(Engine.get_frames_per_second()))+" FPS",1548,111,16,IV,mono,2,4)
func menu():
 radio_icon(98,84,RUST,1.17)
 word("凌水主校区     /     18:47",137,91,19,IV,bold)
 stroke(94,129,540,129,Color(IV,.34))
 draw_texture_rect(art,Rect2(87,164,550,110.45),false,IV)
 word("L I N G S H U I   /   R O L L   C A L L",96,322,18,RUST,mono)
 word("“点到名字的同学，请回答。”",89,382,25,IV,regular)
 var y=414
 var w=327
 var n=g.main_chapter()
 var record=g.save_at(g.STORY_ORDER[n])
 var has=not record.is_empty()
 button("campaign","继续行动" if has else "下一章" if n>0 else "开始行动",96,y,w,64,true)
 var yy=y+69.
 var gap=41.
 var height=40
 button("chapters","章节选择",96,yy,w,height)
 word("01–04",296,yy+height*.5+6,16,RUST,mono)
 button("line","末班车",96,yy+gap,w,height)
 word("全校" if g.lastbus.saved.is_empty() else "继续",331,yy+gap+height*.5+6,16,SEA,bold)
 button("lap","最后一圈",96,yy+2*gap,w,height)
 word("计时",331,yy+gap*2+height*.5+6,16,RUST,bold)
 button("arena","无尽守台",96,yy+3*gap,w,height)
 button("walk","地标漫游",96,yy+4*gap,w,height)
 button("sky","校园漫游",96,yy+5*gap,w,height)
 button("settings","设置",96,yy+6*gap,w,height)
 var d=["轻松","标准","险境"][g.difficulty]
 var hn=hot("difficulty",Rect2(450,y+5,150,52))
 word("新局难度" if has or not g.relay.saved.is_empty() else "难度",468,y+25,16,FAINT,regular)
 word(d,468,y+52,21,GOLD if hn else IV,bold)
 arrow(550,y+43,RUST)
 if has:
  word("存档  /  "+["轻松","标准","险境"][record.difficulty]+"    "+g.STORY_TITLES[n],467,y+95,16,DIM)
 var open_winter=hot("winter",Rect2(1134,412,393,186))
 box(1134,412,393,186,Color("ffdaa0") if open_winter else Color("f7ecd9"))
 box(1134,412,7,186,Color("d4552e"))
 word("冬季扩展篇    /    WINTER",1166,455,17,Color("97502d"),bold)
 word("考完见",1164,520,52,INK,bold)
 word("五章故事    ·    六段校园日常",1168,570,19,Color("274347"),bold)
 keycap("K",1452,438,39)
 arrow(1476,510,INK)
 box(1184,696,343,103,Color(.023,.063,.082,.79))
 box(1184,696,3,103,RUST)
 var trial=hover=="lap"
 var commute=hover=="line"
 word("06" if commute else "10" if trial else "%02d"%(n+1),1207,765,51,IV,nums)
 word("末班车" if commute else "最后一圈" if trial else g.STORY_TITLES[n],1274,740,23,IV,bold)
 word("信号灯   /   约 2 km" if commute else "中心体育场   /   检查点" if trial else g.STORY_PLACES[n]+"   /   "+g.STORY_HOURS[n],1274,774,17,DIM)
 wave(1398,727,23,RUST,14.,time*1.31)
 if commute:
  var best=g.profile[g.lastbus.best_key(g)]
  if not g.lastbus.saved.is_empty():word("上次到达　"+g.lastbus.NAMES[g.lastbus.saved.leg],1526,669,17,SEA,bold,2,4)
  elif best>.0:word("最快到站　"+clocktime(best),1526,669,17,IV,bold,2,4)
 elif trial:
  var trial_best=g.profile["lap"+str(g.difficulty)]
  if trial_best>0.:word("个人纪录　"+g.lap.timecode(trial_best),1526,669,17,IV,bold,2,4)
 elif g.has_finished(0):
  var count=0
  for i in 4:
   if g.has_finished(i):count+=1
  word("已完成   %d / 4 章"%count,1526,669,17,IV,bold,2,4)
 var item=hover if not hover.is_empty() else "campaign"
 var action="回到「"+g.STORY_TITLES[n]+"」的存档点，恢复生命和基础弹药。" if has else ["单人剧情　·　接通电台，找回失联的同学。","天将亮了。听清三下敲击，收回真正的录音。","趁风起，去银杏路收集同学的留言。","在中央草坪完成两次广播，等候最后的回答。"][n]
 var desc={"campaign":action,"line":"从令希图书馆一路跑到体育场。守住六盏信号灯，赶上末班车。","lap":"体育场计时挑战　·　击碎干扰核心，通过十个检查点。","chapters":"四章单人剧情，进度分别保存，可直接选择任意一章。","sky":"飞越校园或落地步行，切换晴日、晚霞与月夜。","arena":"四张精细地图或全域生存，抵御不断增强的丧尸潮。","walk":"走进伯川中庭，也可逛广场、桥面和体育场。","difficulty":["更慢的敌人，更多补给，适合首次体验。","标准模式，平衡探索与战斗。","更快的追击，更少的弹药。"][g.difficulty]}
 if desc.has(item):word(desc[item],96,805,17,DIM)
 stroke(93,824,1526,824,Color(IV,.32))
 word("非官方独立游戏　 ·　 剧情与角色均属虚构",96,860,16,FAINT)
 button("archive","广播档案  %02d / 16"%g.archive.count(g),651,834,224,45,false,true)
 button("help","操作说明",1000,834,134,45,false,true)
 button("exit","退出游戏",1311,834,215,45,false,true)
 button("credits","制作与来源",1145,834,153,45,false,true)
 word("v0.6",939,864,16,DIM,mono,2)
 var tuning=hot("tuner",Rect2(1205,51,322,61))
 box(1205,51,322,61,Color(.023,.063,.082,.93 if tuning else .75))
 wave(1229,82,8,RUST,14.,time*2.)
 word("广播语言",1286,89,19,IV,bold)
 word(g.tuner.TITLES[g.options.language],1482,89,19,GOLD if tuning else SEA,bold,2)
 arrow(1504,82,RUST)
 if tuning:word("按 L 切换配音与字幕",1526,144,17,IV,regular,2,4)
func chapter_page():
 panel()
 title_header("CAMPAIGN    /    04")
 word("章节选择",91,196,48,IV,heavy)
 word("各章独立存档　·　按数字键 1–4 或点选画面进入",95,246,20,DIM)
 var notes=["接通信号，等一个人的回应。","桥两头传来同样的敲击。","回收风里藏着的三盘留言。","请再念一遍名单。"]
 var bests=[g.profile.best_time,g.profile.relay_best,g.profile.wind_best,g.profile.finale_best]
 for i in 4:
  var x=93+i*359
  var control=["resume_save","relay","wind","finale"][i]
  var lit=hot(control,Rect2(x,289,339,439))
  var color=RUST if lit else IV
  var path="res://art/ch"+str(i)+".jpg"
  box(x,289,339,439,Color(.061,.109,.133,.95))
  if ResourceLoader.exists(path):
   if not cache.has(path):cache[path]=load(path)
   draw_texture_rect(cache[path],Rect2(x,289,339,278),false,IV if lit else Color("bfced6"))
  box(x,289,63,41,color)
  word("0"+str(i+1),x+32,318,21,INK,mono,1)
  box(x,523,339,44,Color(INK,.76))
  word(g.STORY_PLACES[i],x+22,552,19,IV,bold)
  word(g.STORY_HOURS[i],x+317,552,18,IV,mono,2)
  word(g.STORY_TITLES[i],x+20,614,29,color,heavy)
  word(notes[i],x+20,657,18,DIM)
  var save=g.save_at(g.STORY_ORDER[i])
  var line="开始本章"
  if g.has_finished(i):line="已完成"+("   /   "+clocktime(bests[i]) if bests[i]>0. else "")
  if not save.is_empty():
   line="继续    "+["轻松","标准","险境"][save.difficulty]+"    /    "
   if i==3:line+=["接通 "+str(save.people)+"/2","第一遍广播","干扰中断","第二遍广播"][save.phase]
   else:line+=["已应答 ","已接收 ","已取回 "][i]+str(save.people)+"/3"
  word(line,x+21,702,17,SEA if not save.is_empty() or g.has_finished(i) else color,bold)
  if lit:draw_rect(Rect2(x,289,339,439),color,false,2.4)
  arrow(x+306,696,RUST)
 line_across(773)
 word("新局难度　"+["轻松","标准","险境"][g.difficulty]+"　　　读档沿用原难度。想从头开始，进入该章后暂停并选择「本局重新开始」。",94,828,18,DIM)
 button("back","返回",1299,795,187,58,true)
func site_picker():
 panel()
 title_header("LOCATIONS   /   04")
 var survival=g.site_mode=="survival"
 word("无尽守台" if survival else "地标漫游",93,196,48,IV,heavy)
 word("选择作战区域" if survival else "选择起点，随时切换光线",94,245,21,DIM)
 word("1 – 4   快速进入",1506,245,19,DIM,bold,2)
 for i in 4:
  var x=94.+i*358.
  var hi=hot(["site_a","site_b","site_c","site_d"][i],Rect2(x,294,338,407))
  var hue=RUST if hi else IV
  var path="res://art/field"+str(([0,1,4,6] if survival else [2,3,5,7])[i])+".jpg"
  box(x,294,338,407,Color(.059,.104,.131,.98))
  if ResourceLoader.exists(path):
   if not cache.has(path):cache[path]=load(path)
   var tex=cache[path]
   var h=tex.get_height()
   var w=h*338./242.
   draw_texture_rect_region(tex,Rect2(x,294,338,242),Rect2((tex.get_width()-w)*.5,0.,w,h),IV if hi else Color("c7d4dd"))
  if hi:draw_rect(Rect2(x,294,338,407),RUST,false,2.3)
  box(x,294,65,42,hue)
  word("0"+str(i+1),x+32,323,21,INK,mono,1)
  word(["主楼广场","彩虹桥","中心体育场","伯川图书馆"][i],x+23,591,28,hue,heavy)
  var copy=["绕开花坛，留意侧翼。","桥面狭长，守住两端。","利用弯道，拉开距离。","穿过书架，小心转角。"][i]
  if not survival:copy=["从主楼走到伯川北侧。","沿钢拱俯瞰河岸。","蓝色跑道与看台。","从南池上台阶，走进中庭。"][i]
  word(copy,x+23,644,18,DIM)
  if survival:
   var best=[g.profile.best,g.profile.bridge_best,g.profile.stadium_best,g.profile.library_best][i]
   if best>0:word("纪录   %02d 波"%best,x+23,677,16,SEA,bold)
  arrow(x+300,637,RUST)
 if survival:
  var c=hot("site_open",Rect2(94,729,1133,113))
  box(94,729,1133,113,Color(SEA,.20 if c else .09))
  box(94,729,4,113,SEA)
  word("全域生存",125,775,25,SEA,heavy)
  word("从九个地点之一出发，在更大的校园外景中穿行。此模式采用简化地形与建筑。",126,817,18,IV)
  arrow(1183,786,SEA)
 else:
  line_across(759)
  word("鼠标选择地点　·　方向键切换　·　回车进入",98,825,19,DIM)
 button("back","返回",1299,797,179,54,true)
func district():
 panel()
 title_header("SURVIVAL   /   OPEN CAMPUS")
 word("全域生存",95,194,48,IV,heavy)
 word("选择一个起点　·　数字键 1–9 直接出发",96,240,21,DIM)
 var mid=Vector2(1092,484)
 draw_texture_rect(preload("res://art/atlas.png"),Rect2(mid-Vector2(338,338),Vector2(676,676)),false)
 var active=-1
 for j in 9:
  var y=267+j*53
  var lit=hot("district_"+str(j),Rect2(94,y,552,49))
  var color=RUST if lit else IV
  if lit:
   active=j
   box(94,y,552,49,Color(IV,.124))
   arrow(610,y+24,RUST)
  word(str(j+1),123,y+32,20,color,mono)
  word(preload("res://code/overview.gd").SCENES[j],179,y+33,22,color,bold)
 for j in 9:
  var a=mid+preload("res://code/overview.gd").STOPS[j][0]*.33
  var enabled=j==active
  draw_circle(a,16. if enabled else 12.3,RUST if enabled else IV)
  word(str(j+1),a.x,a.y+6,17,INK,mono,1)
 if g.profile.open_best>0:word("纪录    %d 波"%g.profile.open_best,101,789,19,SEA,bold)
 word("生存期间不可传送，按 M 查看位置。",96,833,18,DIM)
 button("back","返回",466,772,179,56,true)
func pause_screen():
 title_header("PAUSED")
 word("已暂停",97,218,59,IV,heavy)
 word(("末班车   /   校园穿越" if g.playmode=="line" else "第三章   /   叶落之前" if g.playmode=="wind" else "终章   /   全员到齐" if g.playmode=="finale" else "最后一圈   /   计时挑战" if g.playmode=="lap" else "校园漫游" if g.playmode=="sky" else "地标漫游" if g.playmode=="photo" else "全域生存" if g.world.site==3 else "无尽守台" if g.playmode=="survival" else "第二章   /   桥上回声" if g.playmode=="relay" else "第一章   /   再喊一遍")+"      "+clocktime(g.elapsed),100,265,22,DIM,bold)
 button("back","继续",98,326,329,60,true)
 button("settings","设置",98,405,329)
 button("help","操作说明",98,458,329)
 var tail_y=511
 if not g.active_save().is_empty():
  button("retry","回到存档点",98,tail_y,329)
  tail_y+=53
 button("restart","本局重新开始",98,tail_y,329)
 button("home","返回标题",98,tail_y+53,329)
 button("exit","退出游戏",98,tail_y+(169 if g.playmode in ["sky","photo"] and g.profile.photos>0 and not OS.has_feature("web") else 106),329)
 if g.playmode in ["sky","photo"]:
  if not OS.has_feature("web") and g.profile.photos>0:button("photos","查看照片   /   "+str(g.profile.photos),98,tail_y+106,329)
  word(g.bindings.dynamic("左键或 J 留影　·　右键或 C 拉近　·　只保存游戏画面"),98,807,19,DIM)
 if g.playmode in ["relay","wind"]:word("每取回一段录音自动保存，各章进度独立",98,797,18,DIM)
 if g.playmode=="finale":word("接通设备和广播转换阶段时自动保存",98,797,18,DIM)
 if g.playmode=="line":word("每次点亮信号灯后自动保存，已接通  %d / 6"%g.lastbus.leg,98,797,18,DIM)
 if g.playmode=="story":word("获得电芯和收到每次应答后自动保存",98,797,18,DIM)
 word("按 Esc 返回游戏",1513,843,17,DIM,bold,2)
func confirm():
 panel()
 word("重新开始这一局？",800,362,47,IV,heavy,1)
 word("这会替换「"+("末班车" if g.confirm_mode=="line" else g.STORY_TITLES[g.STORY_ORDER.find(g.confirm_mode)])+"」的存档。其他章节的进度会保留。",800,430,24,DIM,regular,1)
 button("cancel","返回",564,513,212,59,false,true)
 button("yes","重新开始",803,513,235,59,true)
func clocktime(s):
 return "%02d:%02d"%[int(s)/60,int(s)%60]
func panel():
 box(0,0,1600,900,Color(.018,.047,.065,.83))
func setting(key,name,v,x,y,minval,maxval,unit):
 var w=582.
 var lit=hot("opt_"+key,Rect2(x,y-34,w,63))
 if lit:box(x-9,y-37,w+18,65,Color(1.,1.,1.,.059))
 word(name,x,y+3,21,IV,bold)
 if maxval>minval:
  var t=(float(v)-minval)/(maxval-minval)
  box(x+198,y-7,263,4,Color(DIM,.35))
  box(x+198,y-7,263*t,4,RUST)
  draw_circle(Vector2(x+198+t*263,y-5),7 if lit else 5,IV)
  word(unit,x+w-12,y+2,20,IV,mono,2)
 else:
  word(unit,x+w-37,y+2,20,RUST if lit else IV,bold,2)
  arrow(x+w-11,y-6,IV)
func settings():
 panel();title_header("OPTIONS")
 word("设置",83,197,49,IV,heavy)
 var o=g.options
 var x=107.;var y=283.;var step=64.
 word("操作与音量",x,234,18,RUST,bold)
 setting("sensitivity","鼠标灵敏度",o.sensitivity,x,y,.2,2.6,"%.2f"%o.sensitivity)
 setting("fov","视野角度",o.fov,x,y+step,53,87,str(int(o.fov))+"°")
 setting("shake","镜头晃动",o.shake,x,y+step*2,0.,1.,str(roundi(o.shake*100))+"%")
 setting("volume","总音量",o.volume,x,y+step*3,0.,1.,str(roundi(o.volume*100))+"%")
 setting("music","音乐",o.music,x,y+step*4,0.,1.,str(roundi(o.music*100))+"%")
 setting("ads_toggle","瞄准方式",0,x,y+step*5,0,0,"切换" if o.ads_toggle else "按住")
 setting("auto","自动装填",0,x,y+step*6,0,0,"开" if o.auto else "关")
 setting("assist","瞄准辅助",0,x,y+step*7,0,0,"轻度" if o.assist else "关")
 x=874.
 word("画面与辅助",x,234,18,RUST,bold)
 setting("quality","画质",0,x,y,0,0,["流畅","均衡","精细"][o.quality])
 setting("full","显示模式",0,x,y+step,0,0,"全屏" if g.full() else "窗口")
 setting("subtitles","剧情字幕",0,x,y+step*2,0,0,"开" if o.subtitles else "关")
 setting("flash","闪电与枪口强光",0,x,y+step*3,0,0,"开" if o.flash else "弱化")
 setting("fps","显示帧率",0,x,y+step*4,0,0,"开" if o.fps else "关")
 setting("invert","垂直视角反转",0,x,y+step*5,0,0,"开" if o.invert else "关")
 setting("brightness","画面亮度",o.brightness,x,y+step*6,.64,1.57,"%d%%"%roundi(o.brightness*100))
 button("keys","自定义键位",x,y+step*7-29,218,49,false,true)
 button("tuner","广播语言    /    "+g.tuner.TITLES[g.options.language],x+232,y+step*7-29,336,49,false,true)
 line_across(774)
 button("back","保存并返回",1238,804,245,56,true)
 button("default","恢复默认",1014,804,187,56,false,true)
 word("拖动滑杆或使用方向键调整　 ·　 Esc 保存并返回",107,840,18,DIM)
func key_settings():
 panel();title_header("KEY BINDINGS")
 word("自定义键位",83,192,46,IV,heavy)
 var b=g.bindings
 var seq=b.LABELS.keys()
 for i in seq.size():
  var act=seq[i]
  var col=int(i/11)
  var row=i%11
  var x=100+col*760
  var y=218+row*48
  var lit=hot("bind_"+str(act),Rect2(x,y,618,47))
  var listen=act==b.listening
  box(x,y,618,47,Color(RUST,.19) if listen else Color(IV,.125 if lit else .046))
  word(b.LABELS[act],x+17,y+32,20,RUST if lit else IV,bold)
  var text="请按新键" if listen else b.name_of(act)
  word(text,x+590,y+32,20,GOLD if listen else SEA,bold,2)
 line_across(763)
 var help="点击动作，按下新键。重复的键位会自动对调。"
 if b.listening:help="正在修改「"+b.LABELS[b.listening]+"」　Esc 可取消"
 if b.feedback:help=b.feedback
 word(help,102,817,19,GOLD if b.feedback else IV,bold)
 word("鼠标与方向键保留原有功能。切换武器也可使用滚轮。",102,854,18,DIM)
 button("reset_keys","恢复默认键位",960,804,249,56,false,true)
 button("back","保存并返回",1238,804,245,56,true)
func loading():
 panel()
 word("末班车　/　校园穿越" if g.loading_mode=="line" else "第三章　/　叶落之前" if g.loading_mode=="wind" else "凌水　/　全域生存" if g.loading_mode=="survival" else "凌水　/　校园漫游",800,383,47,IV,heavy,1)
 word("正在载入校园模型",800,446,23,DIM,bold,1)
 box(578,497,444,4,Color(IV,.19))
 box(578,497,444*g.overview.progress,4,RUST)
 word("%02d %%"%roundi(g.overview.progress*100.),800,554,20,RUST,mono,1)
 word("Esc 返回标题",800,824,18,DIM,regular,1)
func campus_atlas(t):
 if g.playmode=="line":g.lastbus.atlas(self,g,t);return
 panel();title_header("LINGSHUI   /   FREE ROAM")
 var fight=g.world.site==3
 word("全域生存" if fight else "校园漫游",96,194,45,IV,heavy)
 word("所在区域　/　"+g.location if fight else "数字键切换地点",96,242,20,DIM)
 var pos=Vector2(1087,491)
 var scale=.337
 box(pos.x-346,pos.y-346,692,692,Color(.34,.52,.58,.96))
 draw_texture_rect(t.atlas,Rect2(pos.x-345,pos.y-345,690,690),false)
 for k in 9:
  var y=304+k*47
  var current=t.index==k and not fight
  var color=RUST if current else IV
  word(str(k+1),102,y,20,color,mono)
  word(t.SCENES[k] if t.walking else t.VIEWS[k][0],158,y,23,color,bold)
  if k<8 or t.walking:
   var a=pos+t.STOPS[k][0]*scale
   if k==1:a.y+=6
   draw_circle(a,13.,color)
   word(str(k+1),a.x,a.y+7,18,INK,mono,1)
 var p=g.camera.position
 var loc=pos+Vector2(p.x,p.z).limit_length(1430.)*scale
 loc=loc.clamp(pos-Vector2(340,340),pos+Vector2(340,340))
 var dir=Vector2(-sin(g.yaw),-cos(g.yaw))
 draw_circle(loc,13.,Color(INK,.69))
 draw_colored_polygon(PackedVector2Array([loc+dir*15,loc+dir.rotated(2.36)*11,loc-dir*4,loc-dir.rotated(2.36)*11]),SEA)
 word(g.bindings.dynamic("M  收起地图　·　游戏仍在运行" if fight else "M  收起地图　　Tab  起飞 / 落地"),98,785,21,IV,bold)
 word("按游戏模型绘制，部分地形与建筑经过简化。",98,827,18,DIM)
func flight():
 var t=g.overview
 if g.mappressed:campus_atlas(t);return
 var p=g.camera.position
 word("步行漫游" if t.walking else "空中漫游",63,78,29,IV,heavy,0,4)
 stroke(217,51,217,78,Color(IV,.8))
 word((t.SCENES[t.where] if t.where>=0 else "自由探索") if t.walking else t.VIEWS[t.index][0] if t.autopilot else "自由飞行",242,77,25,GOLD,bold,0,4)
 word(t.HOURS[t.hour]+"    /    建筑与地形简化模型",64,116,18,IV,regular,0,3)
 var h=maxi(0,roundi(p.y))
 word("步行   %d m"%roundi(t.miles) if t.walking else "模型高度   %d m"%h,1534,77,21,IV,bold,2,4)
 if t.highlight>0.:
  var total=0.
  for v in t.VIEWS:total+=bold.get_string_size("1 "+v[0],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36.
  var x=800.-total*.5
  for i in t.VIEWS.size():
   var s=str(i)+" "+(t.SCENES[i] if t.walking else t.VIEWS[i][0])
   var w=bold.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+31.
   var current=i==t.index and (t.autopilot or t.walking)
   box(x,742,w,42,RUST if current else Color(INK,.72))
   word(str(i+1)+"  "+(t.SCENES[i] if t.walking else t.VIEWS[i][0]),x+w*.5,770,17,INK if current else IV,bold,1)
   x+=w+5.
 var keys=g.bindings
 var ctrl="Tab  起飞    空格  跳跃    F  原地生存" if t.walking else "Tab  落地    Q / E  降低 / 升高"
 var desc=keys.token("WASD")+("  步行    " if t.walking else "  飞行    ")+keys.dynamic(ctrl+"    Shift  加速    左键  留影    右键  拉近    1–9  选景    T  光线    M  地图    H  界面    Esc  暂停")
 var gate=g.scenic_gate()
 if gate>=0 and not g.mappressed:
  var tag=keys.dynamic("E   进入地标漫游   /   ")+["主楼广场","彩虹桥","中心体育场","","伯川图书馆"][gate]
  box(627,617,346,44,Color(INK,.79))
  word(tag,800,646,19,GOLD,bold,1)
 if t.walking and t.stalled>.41:word(keys.dynamic("前方不可通行　按 Tab 可起飞"),800,688,21,GOLD,bold,1,4)
 if g.note_time>.0:word(g.notice,800,200,21,GOLD,bold,1,4)
 var sw=regular.get_string_size(desc,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+52.
 box(800-sw*.5,805,sw,51,Color(INK,.79))
 word(desc,800,837,18,IV,regular,1)
 if t.fade>0.:box(0,0,1600,900,Color(INK,t.fade*2.2))
func help_page():
 panel();title_header("CONTROLS")
 if g.mode_before=="pause" and g.playmode=="sky":
  word("校园漫游",84,198,48,IV,heavy)
  word(g.bindings.token("WASD")+g.bindings.dynamic(" 移动，鼠标调整方向，Q 降低，E 升高，Shift 加速，右键拉近，H 隐藏界面。"),101,278,22,IV)
  word(g.bindings.dynamic("按 Tab 落地或起飞，M 查看地图。数字键或滚轮选景，Enter 返回取景位，T 切换晴日、晚霞与月夜。"),101,334,22,DIM)
  word(g.bindings.dynamic("左键或 J 拍下画面，右键或 C 拉近。照片隐藏所有界面，"+("保存到浏览器下载。" if OS.has_feature("web") else "在暂停页中查看。")),101,389,21,DIM)
  for i in 9:word("0%d    "%(i+1)+(g.overview.SCENES[i] if g.overview.walking else g.overview.VIEWS[i][0]),107+(i%3)*458,473+int(i/3)*80,26,IV,bold)
  line_across(711)
  word(g.bindings.dynamic("落地后按 F 原地生存。靠近标有提示的地标，按 E 切换场景，探索后可原路返回。"),101,800,20,DIM)
  button("back","返回",1290,790,188,58,true)
  return
 word("操作说明",84,198,48,IV,heavy)
 var left=[["WASD","移动"],["鼠标","转动视角"],["左键","射击，可按住连续开火"],["右键 / C","瞄准"],["R","装填　·　霰弹枪可中途开火"],["1 / 2 / 3","手枪、霰弹枪、冲锋枪"],["V","近身推击"],["Shift","奔跑"]]
 var right=[["E","按住交互，呼叫需要连续 6 秒"],["Q","投放录音信标，引开附近丧尸"],["F","手电筒"],["空格","跳跃"],["Tab / M","查看任务地图"],["Esc","暂停 / 返回"],["F11","全屏 / 窗口"],["H / T","漫游时隐藏界面 / 切换光线"]]
 for j in 2:
  var x=106+j*748
  for i in 8:
   var row=(left if j==0 else right)[i]
   var y=250+i*57
   var label=g.bindings.dynamic(row[0])
   if label=="WASD":label=g.bindings.token("WASD")
   if row[0]=="1 / 2 / 3":label=g.bindings.token("1")+" / "+g.bindings.token("2")+" / "+g.bindings.token("3")
   box(x,y-15,170,39,Color(IV,.1));word(label,x+85,y+13,18 if label.length()<14 else 13,RUST,bold,1)
   word(row[1],x+192,y+13,21,IV)
 line_across(711)
 word(g.bindings.dynamic("触控板可用 C 瞄准、J 射击。方向键转动视角，G 快速转身。"),105,757,20,IV,bold)
 var tip="广场可以提前撤离。在桥上比较 A、B 两台的亮灯次数，选闪三下的那台。"
 if g.mode_before=="pause" and g.playmode=="line":tip="沿路面箭头前进。留在信号灯光圈内，等它充好电，再靠近灯长按 E。"
 if g.mode_before=="pause" and g.playmode=="lap":tip="通过十道计时门。橙色干扰核心可以射击，也可贴近后按 V 击碎。"
 if g.mode_before=="pause" and g.playmode=="survival":tip="抵御丧尸，换波时自动补给。遇到围堵，可以按 Q 引开追兵。"
 if g.mode_before=="pause" and g.playmode=="wind":tip="靠近录音机，风起时按住 E。风停时也可提前按住，等风起自动开始。"
 if g.mode_before=="pause" and g.playmode=="finale":tip="接通两侧扩音器，在中场守住两遍广播。干扰核心可用枪射击或靠近按 V 击碎。"
 word(g.bindings.dynamic(tip),105,798,18,DIM)
 button("back","返回",1290,790,188,58,true)
func credits():
 panel();title_header("CREDITS   /   SOURCES")
 word("制作与来源",84,194,47,IV,heavy)
 word("凌水 · 晚点名　/　再喊一遍　·　桥上回声　·　叶落之前　·　全员到齐",96,250,24,RUST,bold)
 var t=[
 "独立虚构作品，非大连理工大学官方项目。角色、广播、临时设施与事件为游戏创作。",
 "原创建模与制作　·　武器、变异体、交互道具、灯光、动作及关卡由本项目制作。原创声音由 Sound 合成并混音。",
 "校园模型　·　《DUT-Modeling · 大连理工大学凌水主校区》  © 2026 DUT-Modeling contributors",
 "https://github.com/ruihong1109-ctrl/DUT-Modeling　　CC BY 4.0   /   https://creativecommons.org/licenses/by/4.0/",
 "改编内容包含局部提取、网格精简、植被替换、光照、材质重制和游戏碰撞。建筑比例与细节含估算。",
 "地图数据 © OpenStreetMap contributors    ·    ODbL 1.0    ·    https://www.openstreetmap.org/copyright",
 "地形采用 Mapzen Terrain Tiles    ·    https://registry.opendata.aws/terrain-tiles/",
 "开发工具　·　Godot Engine 4.8     /     Blender 4.5 LTS     /     Python",
 "独立合成配音　·　普通话与三组地方口语演绎。字体子集源自 Noto Sans CJK SC。完整许可随游戏提供。"
 ]
 for i in t.size():word(t[i],98,319+i*49,18,IV if i%3==2 else DIM,regular)
 button("back","返回",1290,778,188,58,true)
func lap_result():
 var won=g.state=="victory"
 var lap=g.lap
 title_header("LAST LAP   /   "+["轻松","标准","险境"][g.difficulty])
 word("冲过终点" if won else "接力中断",97,223,67,IV,heavy)
 word(lap.timecode(lap.elapsed),99,326,87,SEA if won else GOLD,nums)
 word("刷新个人纪录" if won and lap.new_best else "个人纪录    "+lap.timecode(lap.best) if lap.best>0. else "完成一圈，写下第一个纪录",106,372,21,GOLD,bold)
 var arr=[["检查点","%02d / 10"%lap.gate],["核心","%d / 5"%lap.jam_count],["消灭",str(g.kills)],["命中率","%d%%"%roundi(g.hits*100./maxi(g.shots,1))]]
 for i in arr.size():
  word(arr[i][0],105+i*166,461,19,DIM,bold)
  word(arr[i][1],105+i*166,515,40,IV,nums)
 box(939,177,535,544,Color(INK,.76))
 word("分段用时",971,226,26,IV,bold)
 word("累计时间",1441,226,17,DIM,regular,2)
 for j in 10:
  var y=275+j*44
  var reached=j<lap.splits.size()
  var col=SEA if reached else FAINT
  var start=lap.splits[j-1] if j>0 and reached else 0.
  word("%02d"%int(j+1),976,y,21,col,mono)
  word("干扰核心" if j%2==1 else "检查点",1035,y,18,IV if reached else FAINT)
  word("+ %.1f s"%(lap.splits[j]-start) if reached else "—",1202,y,18,DIM,mono)
  word(lap.timecode(lap.splits[j]) if reached else "—",1441,y,20,col,mono,2)
 button("restart","再跑一圈",102,605,314,62,true)
 button("home","返回标题",102,683,314,50)
 word(g.bindings.dynamic("核心被击碎时会震退附近的丧尸。遇到围堵，可以试试 Q 信标。"),104,817,19,DIM)
func results():
 if g.playmode=="lap":lap_result();return
 if g.playmode=="line":g.lastbus.results(self,g);return
 if g.state=="ending":
  if g.final_transition>0.:box(0,0,1600,900,Color(INK,g.final_transition))
  box(0,0,1600,93,Color(INK,.91));box(0,793,1600,107,Color(INK,.92))
  radio_icon(84,46,RUST)
  if g.coda.is_late(g.playmode):ending_ui.ending(self);return
  if g.playmode=="relay":
   word("桥上回声     /     05:18",123,54,19,IV,bold)
   word("Esc  跳过",1519,54,18,DIM,regular,2)
   word("录音已送达　　／　　对岸收到应答" if g.end_clock>5.8 else "录音已送达",800,856,23,SEA,bold,1)
   return
  word("凌水广播站     /     录音回放" if g.people==3 else "凌水广播站     /     撤离确认",123,54,19,IV,bold)
  word("Esc  跳过",1519,54,18,DIM,regular,2)
  if g.people==3:
   for i in 3:
    var tt=g.end_clock-[.12,3.51,6.97][i]
    var x=488+229*i
    var color=SEA if tt>0 else DIM
    word(g.NAMES[i],x,854,21,color,bold)
    if tt>0.:
     if tt<(1.67 if i==2 else 2.76):wave(x+70,846,18,color,21.,time*4.)
     else:word("已应答",x+69,854,17,color)
    else:stroke(x+70,846,x+127,846,Color(DIM,.36))
   if not g.player_ack and g.end_timer>g.ROLL_WAIT:
    word("最后一次点名",800,361,52,IV,heavy,1,4)
    wave(700,411,50,RUST,14.,time*2.)
    button("ack",g.bindings.dynamic("E     到！"),681,482,238,68,true)
   elif g.player_ack:
    word("到。",800,421,66,IV,heavy,1,5)
  return
 var won=g.state=="victory"
 if g.coda.is_late(g.playmode):ending_ui.result(self,won);return
 var survival=g.playmode=="survival"
 var echo=g.playmode=="relay"
 title_header("DEBRIEF   /   02" if echo else "DEBRIEF   /   01")
 word("录音已送达" if echo and won else "行动结束" if survival else "全员到齐" if won and g.people==3 else "撤离成功" if won else "信号中断",97,234,70,IV,heavy)
 var s="第 %d 波   /   最高纪录 %d 波"%[g.wave,g.record_best()] if survival else "已确认 %d 人   /   失联 %d 人"%[g.people,3-g.people]
 if echo:s="已接收 %d / 3 段录音   /   误收 %d 次"%[g.people,g.relay.mistakes]
 word(s,101,294,25,SEA if won else RUST,bold)
 if won:
  for i in 3:
   var x=102+i*190
   word(("录音 0"+str(i+1)) if echo else ["赵原","林夏","小舟"][i],x,359,21,IV,bold)
   word("已送达" if echo else "已应答" if i<g.people else "未接通",x,395,18,SEA if i<g.people else DIM)
 else:
  word(g.bindings.dynamic("提示　近身时按 V 推开丧尸，Q 信标能为呼叫争取时间。"),101,377,20,DIM)
 var arr=[["消灭",str(g.kills)],["暴击",str(g.crits)],["命中率",("%d%%"%roundi(g.hits*100./maxi(g.shots,1)))],["用时",clocktime(g.elapsed)]]
 for i in arr.size():
  word(arr[i][0],104+i*163,463,18,DIM,bold)
  word(arr[i][1],104+i*163,516,44,IV,nums)
 if not won and not survival and not g.active_save().is_empty():
  button("retry","回到存档点",101,594,327,61,true)
  var yb=669
  if g.same_fail>=2 and not g.help_active:
   button("assist_retry","减少追击后重试",101,yb,327)
   yb+=52
  button("restart","从头开始",101,yb,327)
  button("home","返回标题",101,yb+52,327)
 else:
  if won:
   if echo:button("wind","第三章　叶落之前" if g.coda.saves.wind.is_empty() else "继续　叶落之前",101,594,327,61,true)
   else:button("relay","第二章　桥上回声" if g.relay.saved.is_empty() else "继续　桥上回声",101,594,327,61,true)
   button("restart","再来一次",101,661,327)
   button("home","返回标题",101,715,327)
  else:
   button("restart","再来一次",101,594,327,61,true)
   button("home","返回标题",101,670,327)
 if won:
  var extra="已中途撤离　接通三人可听到最后一次点名" if g.people<3 else "全频段已接通"
  if g.people==2:extra="小舟无法说话。下次，试着听那三下敲击声。"
  if echo:extra="全程辨认正确" if g.relay.mistakes==0 else "三段录音已全部送回"
  if g.help_active:extra+="　 ·　 减少追击"
  if g.perfect:extra+="　 ·　 无伤撤离"
  if g.debrief_best:extra+="　 ·　 最快送达" if echo else "　 ·　 最快完整撤离"
  word(extra,103,807,20,SEA if g.people==3 else GOLD,bold,0,4)
func pin(v:Vector2,subtitle:String,color:Color,adjust:float=1.65,small=false):
 var dist=Vector2(g.position3.x,g.position3.z).distance_to(v)
 if dist<(2.42 if small else 2.72 if v==g.world.cell_pos else 2.88):return
 var q=g.world.world_point(v,adjust)
 var diff=q-g.camera.position
 var on=g.camera.global_basis.inverse()*diff
 var in_front=on.z<-.35
 var p=Vector2.ZERO
 if in_front:p=g.camera.unproject_position(q)
 if not in_front or p.x<67 or p.x>1533 or p.y<139 or p.y>752:
  if small:return
  var side=1 if on.x>=0. else 0
  p=Vector2(1519 if side==1 else 81,396.+pin_sides[side]*119.)
  pin_sides[side]+=1
  draw_circle(p,22.,SHADE)
  arrow(p.x+2 if on.x>=0 else p.x-2,p.y,color,1 if on.x>=0 else -1)
  word("%dm"%ceili(dist),p.x,p.y+45,17,color,bold,1,4)
  word(subtitle,p.x,p.y-35,17,color,bold,1,4)
  return
 if small and dist>19.:return
 if g.ads and dist>4. and p.distance_to(CENTRE)<120:return
 if p.distance_to(CENTRE)<68 and (dist<4. or small):return
 var x=p.x
 var y=p.y+sin(time*2.7)*3.
 var near_reticle=absf(x-800)<99. and y>401. and y<541.
 if not small and near_reticle:
  y=383. if p.y<481. else 557.
 if not small:
  for pos in labels:
   if absf(pos.x-x)<159 and absf(pos.y-y)<84:y=pos.y-88. if pos.y>268. else pos.y+88.
  labels.append(Vector2(x,y))
 var rad=10 if small else 14
 draw_circle(Vector2(x,y),rad+2.,SHADE)
 for j in 4:
  var a=j*PI/2.
  stroke(x+cos(a)*rad,y+sin(a)*rad,x+cos(a+PI/2)*rad,y+sin(a+PI/2)*rad,color,2.)
 if small:
  stroke(x-4,y,x+4,y,color,2.)
  stroke(x,y-4,x,y+4,color,2.)
 else:
  draw_circle(Vector2(x,y),3.,color)
  var s=subtitle+"   "+str(ceili(Vector2(diff.x,diff.z).length()))+" m"
  var w=bold.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
  var tx=clampf(x,16+w*.5,1584-w*.5)
  box(tx-w*.5-9,y-53,w+18,28,Color(INK,.76))
  word(s,tx,y-33,17,color,bold,1)
func map_view():
 if g.playmode=="wind":ending_ui.lane_map(self);return
 if g.world.site==3:campus_atlas(g.overview);return
 panel()
 title_header("SIGNAL   /   MAP")
 word("行动地图",114,222,47,IV,heavy)
 word("凌水　 /　 "+["主楼广场","彩虹桥","中心体育场","凌水主校区","伯川图书馆"][g.world.site],115,269,21,DIM)
 var list=[["当前位置",IV],["当前呼叫目标",RUST],["撤离点",SEA],["未用补给",Color("98cec2")]]
 if g.playmode=="relay":
  list=[list[0],["当前电台",RUST],["已接收 / 发送点",SEA],list[3]]
 elif g.playmode=="lap":
  list=[list[0],["干扰核心",RUST],["检查点",SEA],list[3]]
 elif g.playmode=="finale":
  list=[list[0],["目标 / 干扰核心",RUST],["已连接 / 信号圈",SEA],list[3]]
 elif g.playmode!="story":
  list=[list[0],list[-1]] if g.playmode=="survival" else [list[0]]
 for i in list.size():
  var y=350+54*i
  draw_circle(Vector2(120,y),6,list[i][1])
  word(list[i][0],147,y+7,21,IV)
 word("目标",115,625,19,RUST)
 word(g.quest,115,669,24,IV,bold)
 word(g.bindings.dynamic("按 M 或 Tab 收起　·　此时游戏仍在运行"),115,801,18,DIM)
 var origin=Vector2(1050.,460.)
 if g.world.site==4:origin=Vector2(1050.,420.)
 var scale=7.68 if g.world.site==4 else 3.35 if g.world.is_stadium else 4.24
 box(738,127,625,685,Color(.05,.11,.135,.87))
 draw_texture_rect(g.world.map_texture,Rect2(origin-Vector2(64.,96.)*scale,Vector2(128.,192.)*scale),false,Color("638591"))
 if g.world.site!=4:
  for x in range(-5,6):stroke(origin.x+scale*x*10,origin.y-65*scale,origin.x+x*10*scale,origin.y+78*scale,Color(DIM,.105))
  for y in range(-6,8):stroke(origin.x-54*scale,origin.y+scale*10*y,origin.x+54*scale,origin.y+scale*y*10,Color(DIM,.105))
 if g.world.site==4:
  word("中庭",origin.x+132,231,19,GOLD,bold,1)
  word("南门",origin.x+93,400,17,IV,bold,1)
  word("水池",origin.x,668,18,DIM,bold,1)
 elif g.world.is_stadium:
  word("西看台",origin.x-247,460,19,GOLD,bold,1)
  word("东看台",origin.x+247,460,19,GOLD,bold,1)
 elif g.world.is_bridge:
  word("修 远 路   /   西",origin.x,183,18,IV,bold,1)
  word("修 远 路   /   东",origin.x,719,18,IV,bold,1)
  word("彩虹桥",origin.x+93,471,19,GOLD,bold)
  for sign_x in [-1,1]:
   for j in range(-3,4):
    stroke(origin.x+sign_x*41,origin.y+j*43.-15.,origin.x+sign_x*41,origin.y+j*43.+15.,RUST,2.7)
 else:
  word("主  楼",origin.x,150,18,IV,bold,1)
  word("伯 川 图 书 馆",origin.x,824,17,IV,bold,1)
 if g.playmode=="lap":
  var lap=g.lap
  for i in 10:
   var a=origin+lap.POINTS[i]*scale
   var b=origin+lap.POINTS[(i+1)%10]*scale
   stroke(a.x,a.y,b.x,b.y,Color(DIM,.46),1.76)
   draw_circle(a,6,FAINT if i<lap.gate else RUST if i%2 else SEA)
   if i==lap.gate:ring(a.x,a.y,15.+sin(time*5.)*2.,GOLD)
 if g.playmode=="relay":
  for i in 6:
   var b=origin+g.world.station_pos[i]*scale
   var k=i/2
   var tone=RUST if k==g.people else SEA if k<g.people and (i%2)==((g.relay.pattern>>k)&1) else FAINT
   draw_circle(b,6,tone)
   if k==g.people:
    word(g.relay.SIDES[i%2],b.x+(-42 if i%2==0 else 37),b.y+6,18,RUST,bold,1,4)
  var end=origin+g.world.exit_pos*scale
  draw_circle(end,7,SEA)
  word("发送点",end.x+66,end.y+7,17,SEA,bold)
  if g.people==3:ring(end.x,end.y,15.+sin(time*5.)*2.,GOLD)
 if g.playmode=="finale":ending_ui.stadium_map(self,origin,scale)
 if g.playmode=="story":
  var path=g.route_points
  for i in range(1,path.size(),2):
   draw_circle(origin+path[i]*scale,1.56,GOLD)
  for i in 3:
   var a=origin+g.world.station_pos[i]*scale
   draw_circle(a,8,SEA if i<g.people else RUST if i==g.people and g.battery else FAINT)
   word(g.NAMES[i],a.x+16,a.y+7,16,IV,bold,0,3)
  if not g.battery:draw_circle(origin+g.world.cell_pos*scale,7.,RUST)
  draw_circle(origin+g.world.exit_pos*scale,9.,SEA)
  ring(origin.x+g.marker().x*scale,origin.y+g.marker().y*scale,15.+sin(time*5.)*2.,GOLD)
 for i in g.world.supply_pos.size():
  if i not in g.used and g.playmode!="photo":
   var a=origin+g.world.supply_pos[i]*scale
   box(a.x-5,a.y-1.5,10,3,SEA);box(a.x-1.5,a.y-5,3,10,SEA)
 var loc=origin+Vector2(g.position3.x,g.position3.z)*scale
 var dir=Vector2(-sin(g.yaw),-cos(g.yaw))
 draw_colored_polygon(PackedVector2Array([loc+dir*14,loc+dir.rotated(2.36)*12,loc-dir*4,loc+dir.rotated(-2.36)*12]),IV)
func receiver_panel():
 var r=g.relay
 if g.people==3:
  pin(g.world.exit_pos,"发送点",SEA,2.92)
  return
 for i in 2:
  var pt=r.receiver(g,i)
  pin(pt,r.SIDES[i]+" 台",RUST,2.5)
 if not r.visible or r.jam>0.:return
 var x=52
 var top=193 if g.saved_text>.0 else 148
 box(x,top,241,108,Color(INK,.71))
 word("接收器   /   只收三下",x+14,top+25,16,IV,bold)
 for i in 2:
  var y=top+50+i*34
  var active=r.pulse[i]
  word(r.SIDES[i]+" 台",x+14,y+6,17,IV if r.side!=i else RUST,bold)
  for j in 4:
   var hit=j<r.counts[i]
   var h=7. if not hit else 15.+(10.*active if j==r.counts[i]-1 else 0.)
   var hue=RUST if hit else Color(DIM,.35)
   box(x+79+j*31,y-h*.5,12.,h,hue)
  if r.cycle>1.67+i*2.16:word(str(r.counts[i]),x+212,y+7,20,GOLD,mono,1)
func play():
 if g.playmode=="sky":flight();return
 labels.clear()
 pin_sides=[0,0]
 if g.mappressed:
  map_view()
  return
 if g.playmode=="photo":
  word("凌水漫游   /   "+g.location,62,72,24,IV,bold,0,4)
  var lead="E  返回校园       " if not g.origin_scenic.is_empty() else ""
  word(g.bindings.dynamic(lead+"左键  留影      右键  拉近      F  原地生存      H  界面      T  光线      Shift  加速      M  地图      Esc  暂停"),800,846,19,IV,bold,1,4)
  if g.world.site==4 and g.position3.z>12.5 and g.elapsed<14.:
   word("绕到水池右侧　沿南门台阶进入中庭",800,744,21,GOLD,bold,1,4)
  return
 var campaign=g.playmode=="story"
 var echo=g.playmode=="relay"
 var sea=(campaign and (g.uploaded or g.people==3 or g.evacuating)) or (echo and g.people==3)
 var color=SEA if sea else RUST
 var brief=g.bindings.dynamic(g.guide)
 var tw=maxf(294.,regular.get_string_size(brief,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+37.)
 tw=maxf(tw,bold.get_string_size(g.quest,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+47)
 box(48,42,tw,88,Color(.02,.053,.075,.69))
 box(48,42,4,88,color)
 word(g.quest,70,80,24,IV,bold)
 word(brief,70,112,17,DIM)
 if g.evacuating:
  box(49,129,tw,5,Color(INK,.8))
  box(49,129,tw*g.tx/45.,5,SEA)
 if g.help_active:word("已减少追击",1541,140,16,GOLD,bold,2,4)
 if g.saved_text>0.:word("写入失败　本局内仍可恢复" if g.save_issue else "存档已更新",56,163,16,GOLD if g.save_issue else SEA,bold,0,4)
 var dist=g.nearest
 var off=g.threat_dir
 if dist<11. and absf(off)>.84:
  var a=off-PI/2.
  var r=137.
  var c=Color(RED if dist<4 else GOLD,clampf((11.-dist)*.19,.22,.91))
  draw_arc(CENTRE,r,a-.135,a+.135,12,c,3.2,true)
  var pt=CENTRE+Vector2.from_angle(a)*r
  draw_circle(pt,4.,c)
 if g.options.subtitles and g.alert_time>.0 and not g.screen_alert.is_empty():
  var in_camera=g.camera.global_transform.affine_inverse()*g.alert_source
  var ang=atan2(in_camera.x,-in_camera.z)
  var place="前方" if absf(ang)<.73 else "后方" if absf(ang)>2.36 else "右侧" if ang>0. else "左侧"
  var cap=g.screen_alert if g.screen_alert=="身后有脚步" else place+"　"+g.screen_alert
  var sw=bold.get_string_size(cap,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
  var tone=GOLD if cap=="身后有脚步" else RUST
  box(800-sw*.5-17,632,sw+34,34,Color(INK,.73))
  word(cap,800,655,17,tone,bold,1)
  var pulse=.5+.44*sin(time*12.)
  draw_arc(CENTRE,160.,ang-PI/2.-.06,ang-PI/2.+.06,7,Color(tone,pulse),3.,true)
 if g.ouch>.0:
  var a=g.hurt_dir-PI/2.
  draw_arc(CENTRE,102.,a-.59,a+.59,30,Color(RED,g.ouch),5.,true)
 if g.playmode=="lap":
  var lap=g.lap
  var tex="核心" if lap.locked else "终点" if lap.gate==9 else "检查点"
  var lc=RUST if lap.locked else SEA
  pin(lap.centre(),tex,lc,3.1)
  var near=Vector2(g.position3.x,g.position3.z).distance_to(lap.centre())
  if lap.locked and near<2.78:word(g.bindings.dynamic("V   震碎核心"),800,589,24,GOLD,bold,1,4)
  for i in 10:
   var tone=SEA if i<lap.gate else lc if i==lap.gate else Color(IV,.24)
   box(49.+i*32,138,28,5,tone)
  if lap.gate>0 and lap.elapsed-lap.activated<2.43:
   word("通过 %02d    "%lap.gate+lap.timecode(lap.splits.back()),58,185,20,SEA,bold,0,4)
 if g.playmode=="line":g.lastbus.hud(self,g,tw)
 if echo:receiver_panel()
 if g.coda.running:ending_ui.play(self)
 if campaign:
  if not g.evacuating:
   pin(g.marker(),"车门" if g.uploaded else "撤离" if g.people==3 else "电芯" if not g.battery else g.NAMES[g.people],color,2.72 if g.battery and not g.uploaded else 1.1)
  if g.people>=1 and g.people<3 and not g.uploaded and not g.evacuating:
   pin(g.world.exit_pos,"撤离",SEA,2.28)
  if g.evacuating and not g.in_zone:pin(g.world.exit_pos,"信号区",SEA,2.34)
 if g.nearest_item>=0:pin(g.world.supply_pos[g.nearest_item],"",SEA,.67,true)
 if g.lure_timer>0 and g.lure_elapsed>=g.lure_flight:pin(Vector2(g.lure_pos.x,g.lure_pos.z),"信标",GOLD,.72,true)
 combat_display(campaign,echo)
func combat_display(campaign=false,echo=false):
 if not g.ads or g.last_hit>0.:
  var gap=6.+g.speed_factor*3.+g.burst_bloom*6.+(9. if g.gun_id==1 else 0.)
  if not g.ads:
   for i in 4:
    var a=Vector2.from_angle(i*PI/2.)
    draw_line(CENTRE+a*gap,CENTRE+a*(gap+7.),Color(INK,.55),4.,true)
    draw_line(CENTRE+a*gap,CENTRE+a*(gap+7.),IV,1.85,true)
  if g.last_hit>.0:
   var hc=RUST if g.lethal>0. else SEA if g.headshot>0 else IV
   for i in 4:
    var d=Vector2.from_angle(i*PI/2.+PI/4.)
    draw_line(CENTRE+d*9.,CENTRE+d*(19.+g.last_hit*13.),Color(INK,.41),4.,true)
    draw_line(CENTRE+d*9.,CENTRE+d*(19.+g.last_hit*13.),hc,2.45,true)
 draw_circle(CENTRE,2.95,Color(INK,.61))
 draw_circle(CENTRE,1.67,IV)
 if g.hint!="":
  var px=800
  var y=588
  var title=g.bindings.dynamic("按住 E   ")+g.hint
  var width=maxf(250.,bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+52.)
  box(px-width*.5,y-32,width,53,NIGHT)
  word(title,px,y+2,21,IV,bold,1)
  box(px-width*.5,y+19,width,4,Color(IV,.28))
  box(px-width*.5,y+19,width*clampf(g.freq/maxf(.001,g.held_for),0.,1.),4,RUST)
  if g.freq>0. and g.held_for>=5.9:
   wave(706,548,48,RUST,14.,time*4.)
   word("%.1f s"%(g.held_for-g.freq),800,524,18,IV,mono,1,3)
 if g.bound_flash>0.:word("已到达本章边界",800,224,20,IV,bold,1,4)
 if g.note_time>0.:
  var line=g.bindings.dynamic(g.notice)
  var w=bold.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
  box(800-w*.5-18,130,w+36,39,Color(INK,.76))
  word(line,800,157,19,GOLD,bold,1)
 if g.reload_dt>=0:
  var rat=clampf(g.reload_dt/g.reload_len,0.,1.)
  draw_arc(CENTRE,34.,-PI/2.,rat*TAU-PI/2.,30,IV,2.5,true)
 elif g.mag[g.gun_id]<=0:
  word(g.bindings.dynamic("R  装填") if g.bag[g.gun_id]>0 else "弹药耗尽",800,518,19,RUST,bold,1,4)
 if g.initial_tips>0. and g.elapsed<18. and not g.hint and g.kills==0:
  var s="WASD  移动      Shift  奔跑      鼠标  转向" if g.elapsed<6. else "左键  射击      右键  瞄准      2  霰弹枪" if g.elapsed<12. else "Q  投放信标      V  推击      R  换弹"
  s=g.bindings.dynamic(s).replace("WASD",g.bindings.token("WASD")).replace("2  霰弹枪",g.bindings.token("2")+"  霰弹枪")
  word(s,800,846,18,IV,bold,1,4)
 elif g.playmode=="survival" and g.enemies_active>0 and g.nearest>16. and g.nearest_foe:
  pin(Vector2(g.nearest_foe.position.x,g.nearest_foe.position.z),"来袭",RED,2.6)
 if g.playmode=="lap":
  word("检查点   %02d / 10"%g.lap.gate,1541,77,24,IV,bold,2,4)
 elif g.coda.running or g.playmode=="line":pass
 elif campaign or echo:
  word("录音" if echo else "应答",1426,75,18,DIM,bold,2,4)
  word("%02d"%g.people,1473,81,39,SEA if g.people==3 else IV,nums,2,4)
  word("/ 03",1540,77,23,DIM,mono,2,4)
 else:
  word("击倒  %03d"%g.kills,1540,77,23,IV,bold,2,4)
 var hp=RED if g.health<36. else IV
 box(52,778,249,73,Color(INK,.51))
 box(70,802,19,6,hp);box(76,796,7,18,hp)
 word(str(ceili(g.health)),105,819,39,hp,nums,0,3)
 for j in 10:
  box(69+22*j,828,19,6,Color(IV,.21))
  box(69+22*j,828,19.*clampf(g.health*.1-j,0.,1.),6,hp)
 if g.sprint_amt<.97:box(69,839,217*g.sprint_amt,2,GOLD if g.fatigue<=0. else RED)
 signalbars(166,811,g.loud,RUST if g.loud>.52 else SEA)
 word("声响",222,812,15,DIM,bold,0,3)
 var lure_key=g.bindings.token("Q")
 var lure_w=maxf(bold.get_string_size(lure_key,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+17.,34.)
 keycap(lure_key,53,734,lure_w)
 word("信标 × %d"%g.throwable,65+lure_w,756,18,IV,bold,0,3)
 if g.lure_timer>0.:word("%.1f s"%minf(8.,g.lure_timer),170+lure_w,755,17,SEA,mono,0,3)
 var m=g.mag[g.gun_id]
 box(1324,764,225,87,Color(INK,.51))
 word("%02d"%m,1447,816,57,IV if m>2 else RUST,nums,2,3)
 word("/  %02d"%g.bag[g.gun_id],1526,812,23,DIM,mono,2,3)
 word(["半自动手枪","泵动霰弹枪","短型冲锋枪"][g.gun_id],1526,840,16,IV,bold,2,3)
 var n=g.USP[g.gun_id]
 for i in n:
  var row=i%6;var col=i/6
  var short=n==24
  box(1343+row*6,(779+col*11) if short else 785+col*16,4,8 if short else 13,(SEA if short else RUST) if i<m else Color(DIM,.25))
 if (campaign or echo or g.coda.running or g.playmode=="lap" or g.world.site==3) and not g.mappressed:word(g.bindings.dynamic("M   地图"),1545,742,16,IV,bold,2,4)
func subtitles():
 var s=g.sound.caption
 var name=g.sound.speaker
 var w=regular.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
 var x=800-w*.5
 box(x-27,696,w+54,79,Color(.013,.04,.059,.83))
 word(name,800,722,17,RUST if name=="广播站" else SEA,bold,1)
 word(s,800,758,23,IV,regular,1)
