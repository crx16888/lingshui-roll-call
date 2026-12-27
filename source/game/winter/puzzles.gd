extends RefCounted
# Winter interludes. The HUD is drawn at 1600 x 900. No separate scene tree,
# timers, audio bus or process loop, so a pause also freezes the interactions.
var result=""
var key=""
var clock=.0
var pointer=Vector2(-1,-1)
var keyboard=true
var note=""
var note_time=.0
const ICE=Color("b3c7c9")
const BRASS=Color("f3cc99")
const TEAL=Color("8bd5c5")
const OFFWHITE=Color("fff6df")
const BLACK=Color("0f2529")
const EMBER=Color("ff9353")
const FRAME=Color("39494a")
const RECT=Rect2(197,156,640,640)
const KEYS=[KEY_ENTER,KEY_KP_ENTER]
const MOTION=[KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S,KEY_A,KEY_D]

# Black to play, exactly the 9 x 9 position on the physical table in 101.
const OPENING=[[2,4,1],[3,4,1],[4,4,1],[5,4,1],[2,3,2],[5,3,2],[6,4,2],[4,5,2]]
const DIR=[Vector2i(1,0),Vector2i(0,1),Vector2i(1,1),Vector2i(1,-1)]
const ORIGIN=Vector2(269,228)
const STEP=62.
var cursor=Vector2i(4,3)
var board={}
var moves=[]
var win=[]
var advice=Vector2i(-1,-1)
var ripple=.0
var think=.0
var verdict=""
var closing=.0

# RMS envelopes of the actual four recorded clips. Each digit pair is one of
# 78 analysis windows, fourth-root compressed to fit the postage-stamp view.
const AUDIO=["winter_paper","winter_bag","winter_snap","knock"]
const CAPTIONS=["翻题卡","拆纸袋","按快门","敲三下"]
const SCENES=["一馆 201","中心食堂","西门外","小舟"]
const SECS=[1.13,1.74,1.27,1.44]
const DYES=[Color("f5d3a3"),Color("ff965f"),Color("86d5c4"),Color("c7c4e9")]
const BARS=[
 "162529393837302634363537352523283939212820302628292527153428302923221823332129272717222625242927354133253775422928284636272530312126265292504136272636211711",
 "132226182519222225212122203014212422231924272028181514141828414752787783866381928284718549555028282823252222282119182316242124193028302731262419282717232416",
 "182792813737343228253231263330272722313425283130333930262831252424242736273232332732332534385148515636293228242922322525283335263036252726303031363633542718",
 "926852393021171310070504030000000000000000000000000087786146362720141109060503000000000000000000000000000000000000000000000000000069765447352620141208060502",
]
var order=[]
var queue=[]
var play_index=-1
var play_t=.0
var want_save=false
var previous=""
var bars=[]

# Separate ink strokes make it possible to undo the last line and resume.
const PAPER=Rect2(236,246,562,467)
const PAINTS=[Color("df6622"),Color("33765b"),Color("234354"),Color("a73a38")]
const INK_NAMES=["柑橘","松针","藏蓝","朱砂"]
var brush=0
var strokes=[]
var dragging=false
var guides=true
var sample=[]
var tracing=-1.
var stroke_count=0

func start(mode:String):
 key=mode
 closing=.0
 result="";clock=.0;note_time=.0;note=""
 keyboard=true;pointer=Vector2(-1,-1);dragging=false
 match key:
  "chess":
   if board.is_empty() or not verdict.is_empty():_opening()
  "draw":
   if sample.is_empty():_orange()
   tracing=-1.
  "audio":
   _stop_replay()
   if bars.is_empty():
    for line in BARS:
     var vals=PackedFloat32Array()
     for j in 78:vals.append(float(line.substr(j*2,2))*.01)
     bars.append(vals)

func _tell(s):
 note=s;note_time=2.35

func _fx(g,id,gain=-13.,pitch=1.):
 if g.sound:g.sound.fx(id,gain,pitch)

func frame(g,dt):
 if not result.is_empty():return
 clock+=dt
 note_time=maxf(.0,note_time-dt)
 if closing>.0:
  closing=maxf(.0,closing-dt)
  if closing==.0:result=verdict
  return
 match key:
  "chess":
   ripple=maxf(.0,ripple-dt)
   if think>.0:
    think=maxf(.0,think-dt)
    if think==.0:_stone(g,_best(2),2)
  "audio":
   if play_index<0:return
   play_t+=dt
   if play_t>=SECS[queue[play_index]]+.154:
    play_index+=1
    if play_index<queue.size():
     _play(g)
    else:
     var end=want_save
     if queue.size()==4:previous=_mix_text()
     _stop_replay()
     if end:result="声笺 · "+previous
     else:_tell("听完了，再试试别的顺序？")
  "draw":
   if tracing>=.0:
    tracing+=dt
    if tracing>=2.08:_finish_trace()

func handle(g,e):
 if not result.is_empty() or closing>.0:return
 if e is InputEventKey:
  if not e.pressed:return
  var k=e.physical_keycode if e.physical_keycode!=0 else e.keycode
  if e.echo and k not in MOTION:return
  keyboard=true
  match key:
   "chess":_keys_chess(g,k)
   "audio":_keys_audio(g,k)
   "draw":_keys_draw(g,k)
 elif e is InputEventMouseMotion or e is InputEventScreenDrag:
  keyboard=false;pointer=e.position
  if key=="draw" and dragging:
   if PAPER.has_point(pointer):_extend(pointer)
   else:dragging=false
  if key=="chess" and _on_board(pointer):cursor=_grid(pointer)
 elif e is InputEventMouseButton or e is InputEventScreenTouch:
  keyboard=false;pointer=e.position
  var button=e.button_index if e is InputEventMouseButton else MOUSE_BUTTON_LEFT
  if not e.pressed:
   if key=="draw" and button==MOUSE_BUTTON_LEFT:dragging=false
   return
  if button==MOUSE_BUTTON_RIGHT:
   if key=="draw":_undo_draw()
   if key=="chess":_undo_chess()
   return
  if button!=MOUSE_BUTTON_LEFT:return
  if key=="chess" and _on_board(pointer):
   cursor=_grid(pointer)
   _place(g)
   return
  if key=="draw" and PAPER.has_point(pointer):
   if tracing>=.0:_finish_trace()
   if stroke_count>=12500 or strokes.size()>=192:_tell("这一页快满了，先留给林夏吧。");return
   _ink(brush,PackedVector2Array([pointer]),6.)
   dragging=true
   return
  var id=g.hud.clicked(pointer)
  if id.begins_with("puzzle_"):_press(g,int(id.trim_prefix("puzzle_")))

func _press(g,k):
 match key:
  "chess":_keys_chess(g,k)
  "draw":_keys_draw(g,k)
  "audio":_keys_audio(g,k)

func _opening():
 board.clear();moves.clear();win.clear()
 for v in OPENING:board[Vector2i(v[0],v[1])]=v[2]
 cursor=Vector2i(4,3)
 verdict="";think=.0;ripple=.0;closing=.0;note_time=.0
 advice=Vector2i(-1,-1)

func _in(p):
 return p.x>=0 and p.x<9 and p.y>=0 and p.y<9

func _on_board(p):
 return Rect2(ORIGIN-Vector2.ONE*STEP*.5,Vector2.ONE*STEP*9.).has_point(p)

func _grid(p):
 return Vector2i(((p-ORIGIN)/STEP).round()).clamp(Vector2i.ZERO,Vector2i(8,8))

func _keys_chess(g,k):
 if k in [KEY_R]:
  _opening();_fx(g,"clack",-18.,.79)
 elif k==KEY_Q:
  result="棋留一手"
 elif k in [KEY_Z,KEY_BACKSPACE]:
  _undo_chess()
 elif think<=.0:
  if k in MOTION:
   if k in [KEY_LEFT,KEY_A]:cursor.x=maxi(0,cursor.x-1)
   if k in [KEY_RIGHT,KEY_D]:cursor.x=mini(8,cursor.x+1)
   if k in [KEY_UP,KEY_W]:cursor.y=maxi(0,cursor.y-1)
   if k in [KEY_DOWN,KEY_S]:cursor.y=mini(8,cursor.y+1)
  if k in KEYS or k==KEY_SPACE:_place(g)
  if k==KEY_H:
   advice=_best(1);cursor=advice
   _tell("试试 %s 这个交点。" % _name(advice))
   _fx(g,"clack",-24.,1.25)

func _undo_chess():
 if moves.is_empty():_tell("这是林夏留的开局。");return
 if board[moves.back()]==2:board.erase(moves.pop_back())
 if not moves.is_empty():board.erase(moves.pop_back())
 advice=Vector2i(-1,-1);think=.0;ripple=.0
 _tell("好，刚才那手不算。")

func _place(g):
 if think>.0:return
 if board.has(cursor):_tell("这里有子了，换个交点吧。");return
 _stone(g,cursor,1)

func _name(p):
 return "ABCDEFGHI"[p.x]+str(9-p.y)

func _stone(g,p,side):
 note_time=.0;advice=Vector2i(-1,-1)
 board[p]=side;moves.append(p)
 ripple=.56
 _fx(g,"clack",-14.,1.28 if side==1 else .92)
 for d in DIR:
  var chain=[p]
  var q=p-d
  while board.get(q)==side:chain.push_front(q);q-=d
  q=p+d
  while board.get(q)==side:chain.append(q);q+=d
  if chain.size()>=5:
   win=chain
   verdict="五子连珠" if side==1 else "林夏赢了一局"
   closing=1.48
   return
 if moves.size()>=5 or board.size()>=81:
  verdict="留到考完再下";closing=1.47
 elif side==1:think=.65

func _grade(p,side):
 var n=0.
 for d in DIR:
  var count=1
  var free=0
  for sign_i in [-1,1]:
   var q=p+d*sign_i
   while board.get(q)==side:count+=1;q+=d*sign_i
   if _in(q) and not board.has(q):free+=1
  if count>=5:return 100000.
  if free>0:n+=[.0,1.,6.,80.,1260.][count]*(3.75 if free==2 else 1.)
 return n

func _best(side):
 var spot=Vector2i(-1,-1)
 var high=-INF
 for y in 9:
  for x in 9:
   var p=Vector2i(x,y)
   if board.has(p):continue
   var score=_grade(p,side)+.84*_grade(p,3-side)-.051*p.distance_squared_to(Vector2i(4,4))
   if score>high:high=score;spot=p
 return spot

func _mix_text():
 var t=[]
 for n in order:t.append(["纸","袋","快门"][n])
 return " · ".join(t)

func _stop_replay():
 play_t=.0;play_index=-1;queue.clear();want_save=false

func _play(g):
 play_t=.0
 var sound_id=queue[play_index]
 _fx(g,AUDIO[sound_id],-6. if sound_id!=3 else -8.)

func _listen(g,save):
 if order.size()<3:
  _tell("还差 %d 种声音。"% (3-order.size()))
  return
 queue=order.duplicate()
 queue.append(3);play_index=0;want_save=save
 note_time=.0;_play(g)

func _keys_audio(g,k):
 if play_index>=0:
  if k in KEYS and not want_save:
   want_save=true;_tell("三下敲完就收好。")
  return
 if k>=KEY_1 and k<=KEY_3:
  var clip=k-KEY_1
  if clip in order:order.erase(clip)
  else:order.append(clip)
  _fx(g,"clack",-22.,1.+.08*order.size())
  note_time=.0
 elif k==KEY_R:
  order.clear();_tell("再来一遍。")
 elif k in [KEY_Z,KEY_BACKSPACE]:
  if not order.is_empty():order.pop_back()
 elif k==KEY_SPACE or k in KEYS:
  _listen(g,k!=KEY_SPACE)

func _keys_draw(g,k):
 if k>=KEY_1 and k<=KEY_4:
  brush=k-KEY_1
 elif k==KEY_T:
  guides=not guides
 elif k==KEY_R:
  strokes.clear();stroke_count=0;tracing=-1.;dragging=false
 elif k in [KEY_Z,KEY_BACKSPACE]:
  _undo_draw()
 elif k==KEY_SPACE:
  if tracing>=.0:_finish_trace();return
  if strokes.size()>192-sample.size():_tell("先给橘子腾点地方吧。");return
  dragging=false
  if _has_trace():_tell("橘子已经画好啦。");return
  _fx(g,"winter_paper",-18.)
  tracing=.0
 elif k in KEYS:
  if tracing>=.0:_finish_trace()
  if strokes.is_empty():_tell("先落一笔，或按空格帮你画。");return
  dragging=false
  _fx(g,"winter_paper",-14.)
  result="缺角的橘子" if _has_trace() else "亲手画的暗号"

func _ink(ink,path,width):
 strokes.append({"ink":ink,"line":path,"width":width})
 stroke_count+=path.size()

func _extend(p):
 if not dragging or strokes.is_empty():return
 if stroke_count>=12500:dragging=false;return
 var row=strokes.back()
 var coords=row.line
 if coords[coords.size()-1].distance_squared_to(p)<4.:return
 coords.append(p)
 stroke_count+=1

func _undo_draw():
 dragging=false
 if tracing>=.0:tracing=-1.;return
 if strokes.is_empty():return
 var last=strokes.pop_back()
 stroke_count-=last.line.size()
 if last.get("template",false):
  while not strokes.is_empty() and strokes.back().get("template",false):
   stroke_count-=strokes.pop_back().line.size()

func _finish_trace():
 tracing=-1.
 for path in sample:
  var row=path.duplicate()
  row["template"]=true
  strokes.append(row)
  stroke_count+=row.line.size()

func _has_trace():
 for row in strokes:
  if row.get("template",false):return true
 return false

func _pen_curve(ink,coords,width):
 var path=PackedVector2Array([Vector2(coords[0],coords[1])])
 for j in range(2,coords.size(),6):
  var a=path[-1]
  var b=Vector2(coords[j],coords[j+1])
  var c=Vector2(coords[j+2],coords[j+3])
  var d=Vector2(coords[j+4],coords[j+5])
  var n=clampi(int((b.distance_to(a)+c.distance_to(b)+d.distance_to(c))*.12),5,36)
  for i in n:
   var t=(i+1.)/n
   var p=a.bezier_interpolate(b,c,d,t)
   path.append(p+Vector2(.76*sin(p.y*.17),.81*sin(p.x*.129)))
 sample.append({"ink":ink,"line":path,"width":width})

func _orange():
 _pen_curve(0,[519,401,406,357,319,490,384,582,431,647,568,653,634,592,662,565,674,522,656,477,627,490,596,473,604,447,575,443,565,425,574,401,561,394,545,395,519,401],8.)
 _pen_curve(1,[507,409,545,365,507,320,486,317],6.)
 _pen_curve(1,[515,380,446,388,421,351,411,320,456,314,501,305,515,380],8.)
 _pen_curve(1,[444,335,489,347,491,365,518,380],4.)
 _pen_curve(1,[515,376,534,346,567,340,603,353,588,379,541,391,515,376],6.)
 _pen_curve(0,[394,494,403,450,432,422,463,420],5.)
 _pen_curve(0,[394,515,392,520,392,523,393,525],5.)
 _pen_curve(0,[416,576,469,626,547,609,574,595],5.)
 _pen_curve(2,[458,511,450,490,465,480,461,508],8.)
 _pen_curve(2,[556,508,555,484,568,485,561,510],8.)
 _pen_curve(2,[487,532,493,563,529,562,534,530],6.)
 _pen_curve(3,[438,525,435,529,433,532,433,537],4.)
 _pen_curve(3,[449,524,445,529,444,533,444,535],4.)
 _pen_curve(3,[573,527,570,533,568,536,568,538],4.)
 _pen_curve(3,[584,527,581,532,581,536,578,538],4.)
 _pen_curve(0,[651,423,632,401,635,383,649,362,670,370,689,389,694,409,688,414,675,422,651,423],6.)
 _pen_curve(0,[650,412,653,400,663,396,675,394],4.)

func draw(h):
 if key.is_empty():return
 h.box(0,0,1600,900,Color(.014,.049,.068,.79))
 # Three framings of the same place, one warm desk lamp.
 var audio=key=="audio"
 var place="广播制作间" if audio else "伯川图书馆  /  101 视听阅览室"
 var title={"chess":"棋留一手","draw":"缺角的橘子","audio":"闭上眼听"}[key]
 var caption={"chess":"电子棋桌","draw":"电子书画台","audio":"声音明信片"}[key]
 var code={"chess":"03    /    A","draw":"03    /    B","audio":"05    /    A"}[key]
 h.box(128,95,1344,746,Color("02141bdc"))
 h.box(124,88,1344,746,Color("102329f4"))
 h.box(124,88,7,746,EMBER)
 h.draw_rect(Rect2(132,88,1336,746),Color("7ba5ac3d"),false,1.)
 h.stroke(887,141,887,789,Color("60747874"))
 h.word(place,192,133,18,ICE,h.bold)
 h.word("LINGSHUI     "+code,844,132,15,ICE,h.mono,2)
 h.radio_icon(958,170,EMBER,.97)
 h.word(caption,990,177,21,BRASS,h.bold)
 h.word(title,939,258,53,OFFWHITE,h.bold)
 h.keycap("ESC",1254,155,52,ICE)
 h.word("暂停游戏",1319,177,18,ICE,h.regular)
 match key:
  "chess":_draw_chess(h)
  "audio":_draw_audio(h)
  "draw":_draw_sketch(h)
 if note_time>.0:
  h.word(note,942,775,19,BRASS,h.bold)

func _button(h,k,label,x,y,w,cap,primary=false,enabled=true):
 var r=Rect2(x,y,w,54)
 var hot=enabled and not keyboard and r.has_point(pointer)
 if enabled:h.hot("puzzle_"+str(k),r)
 var bg=Color("364c50") if hot else Color("233b40")
 if primary:bg=BRASS if hot else EMBER
 if not enabled:bg=Color("192f34")
 var fg=BLACK if primary and enabled else (OFFWHITE if enabled else Color("7f9697"))
 h.draw_rect(r,bg)
 h.word(label,x+17,y+35,21,fg,h.bold)
 var cw=maxf(30.,cap.length()*10.+14.)
 h.draw_rect(Rect2(x+w-cw-15,y+13,cw,28),Color(fg,.55),false,1.)
 h.word(cap,x+w-cw*.5-15,y+33,15,fg,h.mono,1)

func _draw_chess(h):
 # Maple veneer, inset brass dots, edge coordinates and two layers of lacquer.
 h.box(182,148,670,659,Color("5a3c32"))
 h.box(186,151,662,651,Color("996846"))
 h.box(191,155,652,643,Color("c68c54"))
 h.draw_rect(RECT,Color("e5b474"))
 for i in 88:
  var y=164.+7.11*i
  h.stroke(198,y,836,y+2.+4.*cos(i*9.),Color(.43,.21,.075,.043+.032*sin(6.1*i)),1.+sin(i*5.)*.68)
 var grid=Color("78512c")
 for i in 9:
  var x=ORIGIN.x+i*STEP
  var y=ORIGIN.y+i*STEP
  h.stroke(x,228,x,724,grid,1.35)
  h.stroke(269,y,765,y,grid,1.35)
  h.word("ABCDEFGHI"[i],x,763,16,grid,h.mono,1)
  h.word(str(9-i),235,y+6,16,grid,h.mono,1)
 h.draw_rect(Rect2(269,228,496,496),grid,false,2.5)
 h.draw_rect(Rect2(263,222,508,508),Color(grid,.34),false,1.)
 for p in [Vector2(2,2),Vector2(2,6),Vector2(6,6),Vector2(6,2),Vector2(4,4)]:
  h.draw_circle(ORIGIN+p*STEP,5.,grid,true,-1.,true)
 for p in board:
  var o=ORIGIN+Vector2(p)*STEP
  _stone_figure(h,o,board[p],26.)
  if not moves.is_empty() and moves.back()==p:
   h.draw_circle(o,4.3,Color("ff925c") if board[p]==1 else Color("c34c27"),true,-1.,true)
   if ripple>0.:h.draw_arc(o,24.+33.*(1.-ripple/.56),.0,TAU,36,Color(OFFWHITE,ripple*1.63),2.,true)
 if not win.is_empty():
  var a=ORIGIN+Vector2(win.front())*STEP
  var b=ORIGIN+Vector2(win.back())*STEP
  h.draw_line(a,b,Color("ff894c"),5.,true)
  for p in win:h.draw_arc(ORIGIN+Vector2(p)*STEP,28.,0,TAU,40,Color("ffe1ab"),2.,true)
 elif think<=.0 and verdict.is_empty():
  var next=ORIGIN+Vector2(cursor)*STEP
  if not board.has(cursor):
   h.draw_circle(next,23.,Color(BLACK,.32),true,-1.,true)
  if advice.x>=0:
   h.draw_arc(ORIGIN+Vector2(advice)*STEP,25.5+2.*sin(clock*5.5),0,TAU,48,Color("c54924"),4.,true)
  for q in [Vector2(-1,1),Vector2(1,1),Vector2(-1,-1),Vector2(1,-1)]:
   var v=next+q*28.
   h.draw_line(v,v-Vector2(q.x*13.,0.),Color("083b3f"),3.,true)
   h.draw_line(v,v-Vector2(0.,q.y*13.),Color("083b3f"),3.,true)
 h.word("“别急，咖啡还烫。你接着下。”",939,310,22,ICE,h.regular)
 h.word("林夏",941,349,16,BRASS,h.bold)
 h.stroke(940,379,1401,379,FRAME)
 _stone_figure(h,Vector2(959,423),1,17.)
 h.word("你执黑",991,431,22,OFFWHITE,h.bold)
 _stone_figure(h,Vector2(1209,423),2,17.)
 h.word("林夏执白",1240,431,22,OFFWHITE,h.bold)
 var line="点交点落子，五颗连成线就赢。"
 if not verdict.is_empty():line=verdict
 elif think>0.:line="她在想下一手…"
 elif moves.size()>0:line="她走了 %s。再看看两头。" % _name(moves.back())
 h.word(line,941,495,22,OFFWHITE,h.bold)
 h.word("方向键移动，回车落子",941,535,18,ICE)
 h.word("第 %d / 3 手"%mini(3,1+int(moves.size()*.5)),1401,535,18,BRASS,h.bold,2)
 _button(h,KEY_H,"提示一手",940,568,224,"H",true,think<=.0 and verdict.is_empty())
 _button(h,KEY_Z,"悔棋",1178,568,224,"Z",false,not moves.is_empty())
 _button(h,KEY_Q,"留到考完再下",940,639,462,"Q")

func _stone_figure(h,o,side,r):
 var dark=side==1
 h.draw_circle(o+Vector2(1.9,3.4),r+1.,Color(.071,.045,.032,.32),true,-1.,true)
 h.draw_circle(o,r,Color("08161e") if dark else Color("bcae94"),true,-1.,true)
 h.draw_circle(o+Vector2(-.5,-1.7),r*.94,Color("152630") if dark else Color("ede5d4"),true,-1.,true)
 h.draw_circle(o-Vector2(.14,.18)*r,r*.73,Color("1e323f") if dark else Color("fff7e5"),true,-1.,true)
 h.draw_arc(o,r*.73,3.62,4.69,12,Color(.86,.94,1.,.31) if dark else Color(.99,1.,1.,.88),r*.113,true)

func _draw_sketch(h):
 var faded=Color("746a59")
 h.box(204,164,640,640,Color("836145"))
 h.box(201,159,640,640,Color("d2b794"))
 h.draw_rect(RECT,Color("f8efd6"))
 for j in 17:
  var y=244+j*29.5
  h.stroke(214,y,820,y,Color("8cb7c553"))
 h.stroke(229,165,229,781,Color("d35b413f"))
 h.stroke(232,165,232,781,Color("d35b413f"))
 for j in 12:
  var p=Vector2(214,186+j*53)
  h.draw_circle(p,5.5,Color("dcbf95"))
  h.draw_circle(p+Vector2(.0,1.),4.3,BLACK)
 h.word("给明天的你",253,213,24,Color("514f44"),h.bold)
 h.word("西门见",792,213,19,faded,h.bold,2)
 h.word("DUT   /   101",252,760,16,faded,h.mono)
 h.word("考 完 见",789,760,19,Color("ac523b"),h.bold,2)
 h.draw_rect(Rect2(699,732,104,42),Color("b64a32ba"),false,1.25)
 if guides and not _has_trace():
  for row in sample:
   for i in range(0,row.line.size(),2):
    h.draw_circle(row.line[i],2.1,Color(PAINTS[row.ink],.32),true,-1.,true)
 for row in strokes:_stroke(h,row)
 if tracing>=.0:
  var f=(tracing/2.08)*sample.size()
  for i in sample.size():
   if i<f:_stroke(h,sample[i],minf(1.,f-i))
 if PAPER.has_point(pointer) and not keyboard:
  h.draw_arc(pointer,8.,0.,TAU,20,PAINTS[brush],1.55,true)
  h.draw_circle(pointer,2.4,PAINTS[brush],true,-1.,true)
 h.word("“这瓣我先拿走了。明天凭它碰头。”",939,310,22,ICE)
 h.word("林夏",941,349,16,BRASS,h.bold)
 h.stroke(940,379,1401,379,FRAME)
 h.word("按住左键画，右键撤销",941,425,20,OFFWHITE,h.bold)
 h.word(INK_NAMES[brush],1402,425,18,BRASS,h.bold,2)
 for i in 4:
  var r=Rect2(940.+117.*i,447.,110.,58.)
  h.hot("puzzle_"+str(KEY_1+i),r)
  var hot=(not keyboard and r.has_point(pointer))
  h.draw_rect(r,Color("354b4d") if hot else Color("233b40"))
  h.word(str(i+1),r.position.x+16,484,16,ICE,h.mono)
  h.draw_circle(r.position+Vector2(68,29),15.6,PAINTS[i],true,-1.,true)
  if brush==i:h.draw_arc(r.position+Vector2(68,29),21.,0.,TAU,44,BRASS,2.1,true)
 _button(h,KEY_T,"收起底稿" if guides else "显示底稿",940,527,224,"T",false,not _has_trace())
 _button(h,KEY_R,"重画",1178,527,224,"R")
 _button(h,KEY_SPACE,"补完这一笔" if tracing>=0. else "照着画一只",940,594,462,"SPACE",false,not _has_trace())
 _button(h,KEY_ENTER,"留给林夏",940,661,462,"ENTER",true)
 if note_time<=.0:h.word("按 Z 撤销最近一笔。",942,775,18,ICE)

func _stroke(h,row,portion=1.):
 var path=row.line
 if path.is_empty():return
 var ink=PAINTS[row.ink]
 var n=ceili(portion*path.size())
 if n<1:return
 var last=path[n-1]
 if n>1:
  var visible_path=path if n>=path.size() else path.slice(0,n)
  h.draw_polyline(visible_path,Color(ink,.94),row.width,true)
 h.draw_circle(path[0],row.width*.5,ink,true,-1.,true)
 h.draw_circle(last,row.width*.5,ink,true,-1.,true)
 if portion<1.:h.draw_circle(last,7.6,Color(ink,.41),true,-1.,true)

func _draw_audio(h):
 # Keep the three knocks after the last user-arranged clip.
 var playing=play_index>=0
 var time=.0
 for j in maxi(0,play_index):time+=SECS[queue[j]]+.154
 time+=play_t
 h.box(194,156,648,644,Color("325057"))
 h.box(196,158,644,640,Color("0a1b22"))
 for i in 32:
  var x=219+i*19.26
  h.stroke(x,193,x,205 if i%4==0 else 198,FRAME)
 h.draw_circle(Vector2(236,237),6.1,EMBER if playing else FRAME,true,-1.,true)
 h.word("PLAY" if playing else "TAPE    01",259,244,18,BRASS,h.mono)
 h.word("00:%05.2f"%time,797,245,24,OFFWHITE,h.mono,2)
 for i in 4:
  var active=play_index==i
  var y=273.+116.*i
  var clip=3 if i==3 else (order[i] if order.size()>i else -1)
  var col=DYES[clip] if clip>=0 else ICE
  h.box(222,y,593,103,Color(col,.128 if active else .05))
  h.box(222,y,4,103,col if active else FRAME)
  h.word("%02d"%(i+1),243,y+57,15,Color(col,.79),h.mono)
  h.word("留给你" if clip<0 else CAPTIONS[clip],287,y+46,24,col if clip>=0 else Color("6e8487"),h.bold)
  h.word("小舟收尾" if i==3 else ("待选" if clip<0 else SCENES[clip]),288,y+75,16,ICE)
  if clip>=0:
   var progress=play_t/SECS[clip] if active else 0.
   _waveform(h,clip,progress,active,417,y+52)
   h.word("%.2f"%SECS[clip],798,y+58,15,col,h.mono,2)
  else:
   for j in 31:h.box(419+11*j,y+51,5,2,FRAME)
 h.word("LINGSHUI    /    SOUND POSTCARD",229,767,15,ICE,h.mono)
 h.word("04   /   FIXED",804,767,15,TEAL,h.mono,2)
 h.word("“前面交给你。结尾我敲三下。”",939,310,22,ICE)
 h.word("小舟",941,349,16,BRASS,h.bold)
 h.stroke(940,379,1401,379,FRAME)
 h.word("依次选三段声音，再点一次可移除",941,421,20,OFFWHITE,h.bold)
 for i in 3:
  var r=Rect2(940.+157.*i,443.,148.,92.)
  var pos=order.find(i)
  if not playing:h.hot("puzzle_"+str(KEY_1+i),r)
  var hot=r.has_point(pointer) and not keyboard and not playing
  var col=DYES[i] if pos>=0 else ICE
  h.draw_rect(r,Color(col,.235 if hot else (.135 if pos>=0 else .065)))
  h.word(str(i+1),r.position.x+15,471,16,col,h.mono)
  if pos>=0:h.word("#%02d"%(pos+1),r.end.x-14,471,15,col,h.mono,2)
  h.word(CAPTIONS[i],r.position.x+74,515,24,col,h.bold,1)
 _button(h,KEY_R,"清空",940,560,198,"R",false,not playing and order.size()>0)
 _button(h,KEY_SPACE,"试听",1152,560,250,"SPACE",false,not playing and order.size()==3)
 _button(h,KEY_ENTER,"正在收尾…" if want_save else ("收下这版" if playing else "播放并收好"),940,628,462,"ENTER",true,order.size()==3 and not want_save)
 if note_time<=.0:
  var status="%d / 3    选好后按空格试听。"%order.size()
  if playing:status="正在播放   /   %s · %s"%[SCENES[queue[play_index]],CAPTIONS[queue[play_index]]]
  h.word(status,942,767,18,ICE)

func _waveform(h,clip,progress,active,x,y):
 var col=DYES[clip]
 for j in 78:
  var t=bars[clip][j]
  var ampl=maxf(1.,t*34.)
  var a=1. if active and j<progress*78. else (.36 if active else .81)
  h.box(x+j*4.085,y-ampl,2.46,2.*ampl,Color(col,a))
 if active:
  var line=x+clampf(progress,.0,1.)*318.
  h.stroke(line,y-38.,line,y+38,OFFWHITE,2.2)
  h.draw_circle(Vector2(line,y-38),3.3,OFFWHITE,true,-1.,true)
