extends Node
var voice
var wind
var music
var script_lines
var tracks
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
 tracks=JSON.parse_string(FileAccess.get_file_as_string("res://winter/articulation.json"))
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

func mouth_at(k,t):
 if t<0. or not tracks.has(k):return Vector2.ZERO
 var data=tracks[k]
 var now=t*40.
 var i=floori(now)*2
 if i+3>=data.size():return Vector2.ZERO
 return Vector2(data[i],data[i+1]).lerp(Vector2(data[i+2],data[i+3]),fmod(now,1.))*.01
func articulation():
 if not voice.playing or voice.stream_paused:return Vector2.ZERO
 return mouth_at(last,voice.get_playback_position()+.045)
# Timed syllables for unvoiced scenes. Punctuation releases the jaw.
func subtitle(words,time):
 var at=time*7.36
 var pos=floori(at)
 if pos>=len(words) or words[pos] in " ，。！？、：……—「」\n":return Vector2.ZERO
 var c=words.unicode_at(pos)
 var amplitude=.32+float(c%11)*.045
 var roundness=.67 if words[pos] in "五我午不屋出么说和风过有要多我" else -.17
 return Vector2(amplitude,roundness)*(.18+.82*sin(PI*fmod(at,1.)))
