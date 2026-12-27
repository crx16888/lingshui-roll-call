extends RefCounted
# The listening room has its own channel. Preview never counts as a story tape.
const LOCALES=["zh","db","sc","yue"]
const TITLES=["普通话","东北话","四川话","粤语"]
const LABELS=["原声","东北口语","四川口语","廣東話"]
const SPEAKERS=["广播站","赵原","林夏"]
const PREVIEW=[["control0","control2","control4","relay0","control12","coach0","control8","coach1","wind0"],["he1","he0","friend0","friend4","hiker0","hiker2"],["she0","she1","noteb0","noteb1","hitch0","hitch2","line1"]]
var catalog:Dictionary
var text:Dictionary
var master_peaks:Dictionary
var player:AudioStreamPlayer
var speaker=0
var origin="menu"
var display=""
var peaks=[]
var active_line=""
var old_ids=Vector3i(-1,-1,-1)
func setup(g):
 text=JSON.parse_string(FileAccess.get_file_as_string("res://radio/lines.json"))
 catalog=JSON.parse_string(FileAccess.get_file_as_string("res://radio/catalog.json"))
 master_peaks=g.archive.envelopes.duplicate(true)
 player=AudioStreamPlayer.new()
 player.volume_db=-3.5
 g.sound.add_child(player)
 g.sound.preview=player
 apply(g)
func data(g):
 return catalog[LOCALES[g.options.language]]
func apply(g):
 if not player:return
 var ids=Vector3i(g.options.language,g.options.caption_lang,int(g.options.subtitles))
 if ids==old_ids:return
 var voice_changed=ids.x!=old_ids.x
 old_ids=ids
 var db=data(g)
 var reading=ids.x if ids.y==0 else ids.y-1
 g.sound.locale=LOCALES[ids.x]
 g.sound.voice_files=db.files
 g.sound.localized={} if reading==0 else text[LOCALES[reading]]
 if voice_changed:
  g.archive.envelopes=master_peaks.duplicate()
  for key in db.archive:g.archive.envelopes[key]=db.archive[key]
 if g.sound.speech.playing and g.sound.speech_key!="" and g.sound.speech_key!="knock":
  g.sound.caption=g.sound.words(g.sound.speech_key)
func open(g):
 origin=g.state
 g.state="tuner"
 g.mouse_for_state()
 show(g,false)
func sample_key(g):
 var allowed=data(g).files
 for key in PREVIEW[speaker]:
  if allowed.has(key):return key
 return PREVIEW[speaker][0]
func show(g,play=true):
 player.stop()
 var id=sample_key(g)
 active_line=id
 display=g.sound.words(id)
 var db=data(g)
 peaks=db.samples.get(id,catalog.zh.samples.get(id,[]))
 player.stream=g.sound.clip(id)
 if play:player.play()
func leave(g):
 player.stop()
 g.write_profile()
 g.state=origin
 g.mouse_for_state()
func execute(g,key,step):
 if key=="back":
  leave(g)
  return
 if key.begins_with("tune_lang_"):
  g.options.language=clampi(key.trim_prefix("tune_lang_").to_int(),0,3)
  apply(g)
  show(g)
 elif key.begins_with("tune_person_"):
  speaker=clampi(key.trim_prefix("tune_person_").to_int(),0,2)
  show(g)
 elif key=="tune_sub":
  var o=g.options
  var current=o.caption_lang if o.subtitles else 5
  var next=posmod(current+step,6)
  o.subtitles=next!=5
  if next<5:o.caption_lang=next
  apply(g)
  display=g.sound.words(active_line)
  g.sound.fx("clack",-19.)
 elif key=="tune_try":
  if player.playing:player.stop()
  else:show(g)
func press(g,k):
 if k==KEY_ESCAPE:leave(g)
 elif k>=KEY_1 and k<=KEY_4:execute(g,"tune_lang_"+str(k-KEY_1),1)
 elif k in [KEY_UP,KEY_DOWN]:
  execute(g,"tune_lang_"+str(posmod(g.options.language+(1 if k==KEY_DOWN else -1),4)),1)
 elif k in [KEY_LEFT,KEY_RIGHT]:execute(g,"tune_person_"+str(posmod(speaker+(1 if k==KEY_RIGHT else -1),3)),1)
 elif k==KEY_SPACE:execute(g,"tune_try",1)
 elif k==KEY_TAB:execute(g,"tune_sub",1)
 elif k in [KEY_ENTER,KEY_KP_ENTER]:leave(g)
func label(g):
 if not g.options.subtitles:return "关闭"
 return "跟随配音" if g.options.caption_lang==0 else TITLES[g.options.caption_lang-1]
func draw(h):
 var g=h.g
 h.panel()
 h.title_header("AUDIO    /    VOICES")
 h.word("广播语言",89,190,46,h.IV,h.heavy)
 h.word("试听不会解锁剧情录音",1509,188,18,h.DIM,h.regular,2)
 h.word("配音频道",97,258,18,h.RUST,h.bold)
 h.word("角色试听",690,258,18,h.RUST,h.bold)
 var total=g.sound.dictionary.size()
 for i in 4:
  var yy=284+i*89
  var lit=h.hot("tune_lang_"+str(i),Rect2(96,yy,516,78))
  var picked=i==g.options.language
  var ink=h.GOLD if lit else h.IV if picked else h.DIM
  h.box(96,yy,516,78,Color(h.IV,.15 if lit else .103 if picked else .046))
  if picked:h.box(96,yy,4,78,h.RUST)
  h.word("0"+str(i+1),120,yy+47,18,h.RUST if picked else h.DIM,h.mono)
  h.word(TITLES[i],184,yy+49,25,ink,h.bold)
  var count=catalog[LOCALES[i]].files.size()
  h.word("%d / %d 句"%[count,total],534,yy+47,17,h.SEA if picked else h.DIM,h.regular,2)
  if picked:h.wave(555,yy+40,9,h.RUST,15.,h.time*4.2 if player.playing else .6)
 for i in 3:
  var x=690+276*i
  var lit=h.hot("tune_person_"+str(i),Rect2(x,284,264,62))
  h.box(x,284,264,62,Color(h.IV,.13 if lit else .068))
  if i==speaker:h.box(x,342,264,4,h.RUST)
  h.word(SPEAKERS[i],x+132,323,21,h.GOLD if lit else h.IV if i==speaker else h.DIM,h.bold,1)
 var db=data(g)
 var len_sec=player.stream.get_length()
 var now=clampf(player.get_playback_position(),0.,len_sec) if player.playing else .0
 h.box(690,364,816,346,Color(.01,.037,.053,.72))
 h.radio_icon(740,414,h.RUST)
 h.word((TITLES[g.options.language] if db.files.has(active_line) else "普通话原声")+"    /    "+SPEAKERS[speaker],778,421,20,h.IV,h.bold)
 h.word("%04.1f   /   %04.1f s"%[now,len_sec],1462,421,18,h.DIM,h.mono,2)
 var line=display if g.options.subtitles else "已关闭剧情字幕"
 var fs=clampi(floori(724./maxi(1,line.length())),16,22)
 h.word(line,735,492,fs,h.IV if g.options.subtitles else h.DIM,h.regular)
 for i in 123:
  var height=(1.6+peaks[i+1]*.365) if peaks.size()==124 else 1.6
  h.box(736+5.87*i,557-height,3.7,height*2.,h.SEA if i/123.<now/maxf(.01,len_sec) else Color(h.DIM,.52))
 h.button("tune_try","停止试听" if player.playing else "播放试听",734,620,210,56,true)
 var hint="当前总音量为零，请先调高音量。" if g.options.volume<=0. else "选择角色或频道，可直接试听。"
 h.word(hint,1465,654,17,h.DIM,h.regular,2)
 var lit=h.hot("tune_sub",Rect2(96,644,516,66))
 h.box(96,644,516,66,Color(h.IV,.132 if lit else .07))
 h.word("剧情字幕",118,685,20,h.IV,h.bold)
 h.word(label(g),548,685,20,h.GOLD if lit else h.SEA,h.bold,2)
 h.arrow(578,679,h.RUST)
 var text_hint="合成配音，口音有差异。"
 var left=total-db.files.size()
 if left>0:text_hint+="其中 %d 句沿用普通话，方言字幕完整。"%left
 else:text_hint+="可单独切换字幕，任务说明始终使用简体中文。"
 h.word(text_hint,96,752,18,h.DIM,h.regular)
 h.line_across(778)
 h.word("1–4 选频道　　← → 换角色　　空格 试听　　Tab 字幕　　Esc 返回",97,839,18,h.IV,h.regular)
 h.button("back","保存并返回",1240,802,266,56,true)
