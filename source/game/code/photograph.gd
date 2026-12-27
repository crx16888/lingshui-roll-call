extends RefCounted
# Save only the current Godot viewport. The system screen, other windows,
# microphone and filesystem outside the game's own directory are not read.
var writing=false
var fade=.0
var status=""
var last_file=""
var toast=.0
func directory(g):
 if g.auto_test:
  var root=OS.get_environment("W")
  if root.is_empty():return ""
  return root.path_join("tmp/pictures")
 return ProjectSettings.globalize_path("user://校园留影")
func show(g):
 if g.auto_test:return
 var path=directory(g)
 if not DirAccess.dir_exists_absolute(path):
  status="还没有保存照片";toast=2.;return
 if OS.shell_open(path)!=OK:status="未能打开照片文件夹";toast=3.
func tick(dt):
 fade=maxf(.0,fade-dt)
 toast=maxf(.0,toast-dt)
func can_capture(g):
 if g.winter!=null:return g.winter.ui=="album" or (g.state=="play" and not g.winter.fight)
 return g.state=="play" and g.playmode in ["sky","photo"] and not g.mappressed
func capture(g):
 if writing or fade>.0 or not can_capture(g) or DisplayServer.get_name()=="headless":return
 var path=directory(g)
 if path.is_empty():return
 var title=("考完见 "+g.winter.title) if g.winter!=null else g.location if g.playmode=="photo" else g.overview.SCENES[g.overview.where] if g.overview.walking and g.overview.where>=0 else g.overview.VIEWS[g.overview.index][0] if g.overview.autopilot else "凌水主校区"
 var kind=g.playmode
 var world=g.world
 var file=Time.get_datetime_string_from_system(false,true).replace(":","-")+" "+title
 var final_path=path.path_join(file+".png")
 var version=1
 while FileAccess.file_exists(final_path):
  version+=1
  final_path=path.path_join(file+" "+str(version)+".png")
 writing=true;toast=.0
 g.hud.queue_redraw()
 await RenderingServer.frame_post_draw
 if not can_capture(g) or kind!=g.playmode or world!=g.world or g.exiting:
  writing=false;return
 var pic=g.get_viewport().get_texture().get_image()
 var w=pic.get_width()
 var h=pic.get_height()
 var width=mini(w,roundi(h*16./9.))
 var height=mini(h,roundi(w*9./16.))
 if width<w or height<h:pic=pic.get_region(Rect2i((w-width)/2,(h-height)/2,width,height))
 var err=OK
 pic.convert(Image.FORMAT_RGB8)
 if OS.has_feature("web"):
  JavaScriptBridge.download_buffer(pic.save_png_to_buffer(),file+".png","image/png")
 else:
  err=DirAccess.make_dir_recursive_absolute(path)
  if err==OK:err=pic.save_png(final_path)
 if err==OK:
  g.profile.photos+=1
  g.write_profile()
  last_file=final_path
  g.sound.fx("clack",-10.,1.08)
  status="已留影   /   "+title+("     ·     请查看浏览器下载" if OS.has_feature("web") else "     ·     Esc 查看照片")
 else:status="照片未能保存，检查可用空间"
 fade=.224
 toast=2.45;writing=false
func draw(hud,g):
 if fade>.0:
  var t=sin(PI*fade/.224)
  hud.draw_rect(hud.BG,Color(.01,.027,.041,t*(.78 if g.options.flash else .12)))
 if toast>.0 and not g.free_hide:
  var w=hud.bold.get_string_size(status,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+56.
  hud.box(800-w*.5,142,w,53,Color(hud.INK,.82))
  hud.word(status,800,176,20,hud.IV,hud.bold,1)
