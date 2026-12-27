extends RefCounted
# The keys on the left name actions for use by simulation logic and dynamic prompts.
const LABELS={
 KEY_W:"向前",KEY_S:"后退",KEY_A:"向左",KEY_D:"向右",KEY_SHIFT:"奔跑",KEY_SPACE:"跳跃",
 KEY_J:"键盘射击",KEY_C:"键盘瞄准",KEY_R:"装填弹药",KEY_1:"手枪",KEY_2:"霰弹枪",KEY_3:"冲锋枪",KEY_V:"推击",
 KEY_E:"交互 / 应答",KEY_Q:"录音信标",KEY_F:"手电筒",KEY_M:"打开 / 收起地图",KEY_TAB:"按住查看地图",KEY_H:"漫游 · 界面",
 KEY_T:"漫游 · 切换光线",KEY_G:"快速转身"
}
const LETTERS={"E":KEY_E,"Q":KEY_Q,"R":KEY_R,"C":KEY_C,"F":KEY_F,"V":KEY_V,"J":KEY_J,"T":KEY_T,"H":KEY_H,"M":KEY_M,"1":KEY_1,"2":KEY_2,"3":KEY_3,"Tab":KEY_TAB,"Shift":KEY_SHIFT,"空格":KEY_SPACE,"G":KEY_G}
var keys={}
var inverse={}
var listening=0
var feedback=""
var matcher=RegEx.new()
func _init():
 matcher.compile("(?<![A-Za-z0-9])(Tab|Shift|[EQRCFVJTHMG]|空格)(?![A-Za-z0-9])")
 reset()
func reset():
 keys={}
 for k in LABELS:keys[k]=k
 rebuild()
func rebuild():
 inverse={}
 for k in keys:inverse[keys[k]]=k
 listening=0
func valid(k):
 return (k>=KEY_A and k<=KEY_Z) or (k>=KEY_0 and k<=KEY_9) or k in [KEY_TAB,KEY_SHIFT,KEY_SPACE,KEY_MINUS,KEY_EQUAL,KEY_PERIOD,KEY_COMMA,KEY_SLASH,KEY_BRACKETLEFT,KEY_BRACKETRIGHT,KEY_BACKSLASH,KEY_APOSTROPHE,KEY_SEMICOLON]
func load_keys(saved):
 if not saved is Dictionary:return
 if saved.size()==LABELS.size()-1 and not saved.has(KEY_3):
  saved=saved.duplicate()
  var missing=KEY_3
  if saved.values().has(KEY_3):
   for k in LABELS:
    if not saved.values().has(k):missing=k;break
  saved[KEY_3]=missing
 if saved.size()!=LABELS.size():return
 var clone={}
 for k in LABELS:
  var v=saved.get(k)
  if typeof(v)!=TYPE_INT or not valid(v) or clone.values().has(v):return
  clone[k]=v
 keys=clone
 rebuild()
func capture(k):
 if listening==0:return
 if k==KEY_ESCAPE:
  listening=0;feedback=""
  return
 if not valid(k):
  feedback="请按字母、数字、标点、空格、Shift 或 Tab"
  return
 var old=keys[listening]
 var taken=inverse.get(k)
 keys[listening]=k
 if taken!=null and taken!=listening:
  keys[taken]=old
  feedback="已对调「"+LABELS[listening]+"」与「"+LABELS[taken]+"」"
 else:feedback="已设置「"+LABELS[listening]+"」"
 rebuild()
func down(k):
 if keys[k]==KEY_SHIFT:return Input.is_key_pressed(KEY_SHIFT)
 return Input.is_physical_key_pressed(keys[k])
func name_of(action):
 var key=keys[action]
 if key==KEY_SPACE:return "空格"
 if key==KEY_SHIFT:return "Shift"
 if key==KEY_TAB:return "Tab"
 return OS.get_keycode_string(key)
func token(s):
 if s=="WASD":
  var seq=[]
  for k in [KEY_W,KEY_A,KEY_S,KEY_D]:seq.append(name_of(k))
  return ("" if seq==["W","A","S","D"] else " ").join(seq)
 if LETTERS.has(s):return name_of(LETTERS[s])
 return s
func dynamic(s):
 var out=""
 var start=0
 for m in matcher.search_all(s):
  out+=s.substr(start,m.get_start()-start)+token(m.get_string())
  start=m.get_end()
 return out+s.substr(start)
