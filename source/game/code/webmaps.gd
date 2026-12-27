extends RefCounted
# Desktop releases always read the local PCK. In the browser only plain map
# data is staged in memory on demand. Scripts and shaders are never fetched.
const GROUPS=["","bridge","stadium","grounds","library"]
const TITLES=["","彩虹桥","中心体育场","凌水校园","伯川图书馆"]
var active=0
var web=null
var proceed:Callable
var status=0
var ratio=.0
var failed=false
static var sun:Texture2D
static func path(source):
 if not OS.has_feature("web") or FileAccess.file_exists(source):return source
 return "/tmp/ls_"+source.trim_prefix("res://art/").replace("/","_")
static func shadows():
 if not sun:
  var src="res://art/sky_shadow.png"
  if not OS.has_feature("web") or ResourceLoader.exists(src):
   sun=load(src)
  else:
   var bitmap=Image.load_from_file(path(src))
   bitmap.generate_mipmaps()
   sun=ImageTexture.create_from_image(bitmap)
 return sun
func init():
 if OS.has_feature("web"):
  web=JavaScriptBridge.get_interface("LingshuiMaps")
func require_map(g,loc,next):
 if web==null or loc==0:return false
 if web.hasMap(GROUPS[loc]):return false
 active=loc
 proceed=next
 g.state="streaming"
 g.clear_buttons()
 g.mouse_for_state()
 fetch()
 return true
func fetch():
 failed=false;status=0;ratio=.0
 web.requestMap(GROUPS[active])
func update():
 if web==null or active==0:return
 status=int(web.status)
 ratio=clampf(float(web.progress),.0,1.)
 failed=status<0
func button(g,id):
 if id=="back" or id=="home":
  web.stop()
  active=0
  proceed=Callable()
  g.home()
 elif id=="stream_next":
  if failed:
   fetch()
   return
  if status!=1:return
  var finish=proceed
  proceed=Callable()
  active=0
  g.state="menu"
  if finish.is_valid():finish.call()
func draw(h):
 h.panel()
 h.title_header("LINGSHUI    /    WEB")
 h.word(TITLES[active],98,267,53,h.IV,h.heavy)
 var title="校区资源已就绪" if status==1 else "连接中断，请重试" if failed else "正在载入场景"
 h.word(title,101,354,24,h.IV,h.bold)
 h.word("%03d%%"%roundi(100*ratio),1492,354,27,h.SEA,h.mono,2)
 h.box(101,401,1392,7,Color(h.DIM,.21))
 h.box(101,401,1392*ratio,7,h.SEA if status==1 else h.RUST)
 h.word("网页按需载入地图。下载桌面版后，可离线游玩所有章节。",101,475,20,h.DIM,h.regular)
 if status==1 or failed:h.button("stream_next","重新连接" if failed else "进入场景",102,567,296,62,true)
 h.button("home","返回标题",102,660,296,55,false,true)
