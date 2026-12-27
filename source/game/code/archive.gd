extends RefCounted
# The gallery references the same processed samples that the story uses.
const FILES=["control0","he1","she2","knock","relay0","line0","relay4","line2","friend0","noteb0","noteb1","friend4","finaleb0","friend2","noteb2","finaleb8"]
const TRACKS=["广场上的同学","今天没迟到","替他答到","三下敲击","桥头试音","真正的信号","隔岸来声","天已经亮了","秋天一到","等我一下","一片叶子","那张合照","夜间广播","看台亮了","小舟也在","一个都没少"]
const NEED=["进入第一章","接通赵原","接通林夏","接通小舟","进入第二章","收到辨认提示","取回第二段录音","送达全部录音","取回第一盘留言","取回第二盘留言","取回第三盘留言","完成第三章","进入终章","发出两遍广播","等候林夏应答","回应最后一次点名"]
var page=0
var slot=0
var paused=false
var began=false
var envelopes=JSON.parse_string(FileAccess.get_file_as_string("res://audio/peaks.json"))
var end=false
func have(g,i):
 return (g.profile.tapes&(1<<i))!=0
func count(g):
 var result=0
 for i in FILES.size():
  if have(g,i):result+=1
 return result
func receive(g,key):
 var id=FILES.find(key)
 if id<0 or have(g,id):return
 g.profile.tapes|=(1<<id)
 g.profile.last_tape=id
 g.write_profile()
func stop(g):
 g.sound.cut();g.sound.freeze(false);paused=false;began=false;end=false
func open(g):
 stop(g)
 g.state="archive"
 slot=clampi(g.profile.last_tape,0,FILES.size()-1)
 page=slot/4
 g.mouse_for_state()
func turn(g,n):
 stop(g)
 page=posmod(n,4)
 slot=4*page
 g.sound.fx("clack",-17.)
func choose(g,i):
 if i<0 or i>=FILES.size():return
 if have(g,i) and slot==i and began and not end:
  paused=not paused;g.sound.speech.stream_paused=paused
  return
 stop(g)
 slot=i;page=i/4
 if have(g,i):
  began=true;g.sound.speak(FILES[slot],true)
 else:g.sound.fx("clack",-17.,.72)
func progress(g):
 if not began:return .0
 var clip=g.sound.speech
 if not clip.playing and g.sound.queue.is_empty():end=true
 if end:return 1.
 if not clip.playing:return .0
 return minf(1.,clip.get_playback_position()/envelopes[FILES[slot]][0])
func draw(h):
 var g=h.g
 h.panel()
 h.title_header("AUDIO    /    ARCHIVE")
 h.word("广播档案",91,190,46,h.IV,h.heavy)
 h.word("已收录　%02d / 16"%count(g),1486,187,22,h.SEA,h.bold,2)
 for i in 4:
  var x=94+i*359
  var lit=h.hot("channel_"+str(i),Rect2(x,241,338,85))
  var col=h.RUST if i==page or lit else h.IV
  h.box(x,241,338,85,Color(.98,.96,.92,.126 if lit or i==page else .056))
  h.word("0"+str(i+1),x+22,291,19,col,h.mono)
  h.word(g.STORY_PLACES[i],x+70,292,23,col,h.bold)
  if i==page:h.box(x,322,338,4,h.RUST)
 var ratio=progress(g)
 for j in 4:
  var i=4*page+j
  var found=have(g,i)
  var y=368+j*87
  var lit=h.hot("track_"+str(i),Rect2(94,y,529,76))
  var col=h.GOLD if lit else h.IV if found else h.DIM
  h.box(94,y,529,76,Color(h.IV,.116 if lit or slot==i else .041))
  if slot==i:h.box(94,y,4,76,h.RUST)
  h.word("%02d"%(i+1),117,y+46,18,h.RUST if slot==i else h.DIM,h.mono)
  h.word(TRACKS[i] if found else NEED[i],185,y+46,21,col,h.bold)
  if found and slot==i and began and not paused and not end:
   h.wave(537,y+38,13,h.SEA,16.,h.time*5.)
  else:
   var secs=ceili(float(envelopes[FILES[i]][0]))
   h.word(("0:%02d"%secs) if found else "未收录",598,y+45,17,h.DIM,h.bold,2)
 var item=FILES[slot]
 var found=have(g,slot)
 var x=680
 h.box(x,368,829,337,Color(.015,.052,.074,.86))
 h.radio_icon(x+46,412,h.RUST,.89)
 var who=g.sound.speaker_of(item)
 if not found:who="未收录"
 h.word("REC  %02d"%(slot+1)+"   /   "+who,x+87,419,19,h.IV,h.bold)
 h.word(g.STORY_HOURS[page],1468,420,20,h.DIM,h.mono,2)
 var line="咚。咚。咚。" if item=="knock" else g.sound.words(item)
 if not found:line="在「"+g.STORY_TITLES[page]+"」中"+NEED[slot]+"后，这里会留下录音。"
 h.word(line,x+43,489,21 if line.length()<34 else 18,h.IV if found else h.DIM,h.regular)
 var width=729.
 var a=envelopes[item]
 for j in 123:
  var bar=1.6+(.41*a[j+1] if found else .0)
  var hue=h.SEA if j/123.<ratio else Color(h.DIM,.51)
  h.box(x+42+width*j/123.,550.-bar,3.75,bar*2.,hue)
 if found:
  var label="继续播放" if paused else "再听一次" if end else "暂停播放" if began else "播放录音"
  h.button("track_"+str(slot),label,x+43,624,185,52,true)
  h.word("%04.1f   /   %04.1f  s"%[a[0]*ratio,a[0]],1466,660,18,h.IV,h.mono,2)
 else:h.word("通话和故事进度会自动记录。",x+43,660,18,h.DIM)
 h.line_across(762)
 h.word("数字键 1–4 选择章节　　↑ ↓ 选择录音　　空格 播放或暂停",94,823,19,h.DIM)
 h.button("back","返回",1298,789,193,57,false,true)
