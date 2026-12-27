extends Node
var voice
var wind
var music
var script_lines
var title=""
var caption=""
var remain=0.
var who=""
var vol=.0
var last=""
func make(key=""):
 var p=AudioStreamPlayer.new()
 add_child(p)
 if key!="":
  p.stream=load("res://winter/mix/"+key+".ogg")
  p.stream.loop=true;p.volume_db=-50.;p.play()
 return p
func setup(g):
 script_lines=JSON.parse_string(FileAccess.get_file_as_string("res://winter/lines.json"))
 for k in ["snap","crunch","bag","card","paper"]:
  g.sound.clips["winter_"+k]=load("res://winter/mix/"+k+".ogg")
 voice=make()
 wind=make("hush")
 music=make("blue")
var at_sea=false
func coast(value):
 if at_sea==value:return
 at_sea=value
 wind.stop()
 wind.stream=load("res://winter/mix/"+("seawash" if value else "hush")+".ogg")
 wind.stream.loop=true
 wind.volume_db=-41.
 wind.play()
func say(k):
 if k=="":return
 if k=="-":
  voice.stop();caption="";remain=0.;return
 who="lin" if k.begins_with("lin") else "zhao" if k.begins_with("zhao") else "studio"
 title={"lin":"林夏","zhao":"赵原","studio":"凌水广播"}[who]
 caption=script_lines[k]
 last=k
 voice.stream=load("res://winter/mix/"+k+".ogg")
 voice.volume_db=-1.8
 voice.play()
 remain=maxf(2.4,voice.stream.get_length()+.48)
func tick(w,dt):
 var g=w.g
 var stop=w.ui=="pause" or (w.ui=="notes" and w.book.back=="pause") or g.state in ["settings","keys","tuner"] or (not g.has_focus and not g.auto_test)
 g.sound.background=not g.has_focus and not g.auto_test
 g.sound.dry_field=true;g.sound.time_of_day=-1.
 g.sound.environment(dt,w.weather.indoor)
 g.sound.tick(dt,"winter",g.combat if w.fight and not stop else .0)
 for s in [voice,wind,music]:
  if s.stream_paused!=stop:s.stream_paused=stop
 if stop:return
 remain=maxf(0.,remain-dt)
 vol=move_toward(vol,1. if voice.playing else .0,dt*3.)
 wind.volume_db=move_toward(wind.volume_db,((-5. if w.key=="waves" else -10.) if at_sea else -39. if w.weather.indoor or w.lvl==5 else -21.)-vol*6.,dt*23.)
 var gain=-72. if (at_sea and w.key=="waves") or w.fight or w.ui=="puzzle" else (-14. if w.ui in ["summary","hub","album"] else -19. if w.night else -17.)-vol*9.
 music.volume_db=move_toward(music.volume_db,gain+linear_to_db(maxf(.0001,g.options.music)),dt*36.)
