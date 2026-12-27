extends Node
var clips={}
var loops={}
var speech:AudioStreamPlayer
var caption=""
var speaker=""
var speech_key=""
var queue=[]
var dictionary={}
var locale="zh"
var localized={}
var voice_files={}
var preview:AudioStreamPlayer
func words(key):
 return localized.get(key,dictionary[key][0])
var mute=false
var background=false
var dry_field=false
var time_of_day=-1.
var focus_gain=.0
var audio_scale=.78
var score_scale=.73
var lead:=.0
var speech_rest:=.0
var voices_db:=-3.5
var samples=[]
var spatial=[]
var idx=0
var idx3=0
var levels={"courtyard":-72.,"afterhours":-72.,"storm":-65.,"theme":-65.,"danger":-65.}
var current_mode="menu"
var tension=.0
var saved_audio=0.
var paused:=false
var room:AudioEffectReverb
var echo_bus=-1
var room_gain=.0
func environment(dt,indoors):
 var mix_target=.217 if indoors else .0
 if not room and not indoors:return
 if not room:
  echo_bus=AudioServer.bus_count
  AudioServer.add_bus()
  AudioServer.set_bus_name(echo_bus,"Atrium")
  AudioServer.set_bus_send(echo_bus,"Master")
  room=AudioEffectReverb.new()
  room.room_size=.719;room.damping=.53;room.spread=.78;room.hipass=.19
  room.predelay_msec=31.;room.predelay_feedback=.184;room.dry=1.;room.wet=.0
  AudioServer.add_bus_effect(echo_bus,room)
  AudioServer.set_bus_effect_enabled(echo_bus,0,false)
  for node in spatial+samples:node.bus="Atrium"
 if mix_target==room_gain:return
 if room_gain==.0:AudioServer.set_bus_effect_enabled(echo_bus,0,true)
 room_gain=move_toward(room_gain,mix_target,dt*.42)
 room.wet=room_gain
 if room_gain==.0:AudioServer.set_bus_effect_enabled(echo_bus,0,false)
func setup():
 dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://audio/voice.json"))
 for key in dictionary.keys():clip(key)
 for key in ["storm","theme","danger","courtyard","afterhours"]:
  var a=AudioStreamPlayer.new()
  add_child(a)
  var res=load("res://audio/"+key+".ogg")
  res.loop=true
  a.stream=res
  a.volume_db=-72.
  a.play()
  loops[key]=a
 for i in 24:
  var a=AudioStreamPlayer.new()
  add_child(a)
  samples.append(a)
  var b=AudioStreamPlayer3D.new()
  b.unit_size=4.25;b.max_distance=61.;b.max_db=1.
  b.attenuation_filter_cutoff_hz=8000
  b.panning_strength=1.18
  add_child(b)
  spatial.append(b)
 speech=AudioStreamPlayer.new()
 add_child(speech)
 for n in ["shot0","shot1","shot2","auto0","auto1","auto2","boom0","boom1","boom2","step0","step1","step2","head","hit0","hit1","hit2","acquire","beacon","thunder","ping","growl0","growl1","growl2","growl3"]:clip(n)
func clip(key:String):
 if locale!="zh" and voice_files.has(key):
  var name=locale+"/"+key
  if not clips.has(name):clips[name]=load("res://radio/"+name+".ogg")
  return clips[name]
 if not clips.has(key):clips[key]=load("res://audio/"+key+".wav")
 return clips[key]
func fx(key:String,gain=-8.,pitch=1.):
 if mute:return
 var s=samples[idx]
 idx=(idx+1)%samples.size()
 s.stream=clip(key)
 var report=key.begins_with("shot") or key.begins_with("auto") or key.begins_with("boom")
 var reduction=(7.8 if report else 2.8) if speech.playing else .0
 s.volume_db=gain-reduction
 s.pitch_scale=pitch
 s.play()
func at(key:String,p:Vector3,gain=-6.,pitch=1.):
 if mute:return
 var s=spatial[idx3]
 idx3=(idx3+1)%spatial.size()
 s.stream=clip(key)
 s.position=p
 s.volume_db=gain-(4.6 if speech.playing else .0)
 s.pitch_scale=pitch
 s.play()
func speaker_of(s):
 if s=="knock":return "小舟"
 if s.begins_with("coach"):return "广播站"
 if s.begins_with("hiker"):return "赵原"
 return "广播站" if (s.begins_with("control") or s.begins_with("relay") or s.begins_with("wind") or s.begins_with("finale")) else "赵原" if (s.begins_with("he") or s.begins_with("friend")) else "林夏"
func speak(key:String,interrupt=false,pause_after=.3):
 if interrupt:cut()
 if key.is_empty():return
 queue.append([key,pause_after])
func cut():
 if speech:speech.stop()
 queue.clear()
 caption=""
 speech_key=""
 speaker=""
 speech_rest=0.
 lead=0.
func freeze(yes:bool):
 paused=yes
 speech.stream_paused=yes
 for s in spatial:s.stream_paused=yes
func clear():
 cut()
 for s in samples:s.stop()
 for s in spatial:s.stop()
 freeze(false)
func tick(delta,mode,pressure):
 tension=lerpf(tension,pressure,1.-exp(-delta*(1.66 if pressure>tension else .52)))
 if not paused:
  speech_rest-=delta
  if not speech.playing:
   caption=""
   speaker=""
   if queue.size()>0 and speech_rest<=0:
    var next=queue.pop_front()
    speech_key=next[0]
    var s=speech_key
    if s=="knock":
     caption="咚。咚。咚。"
     speaker="小舟"
    else:
     caption=words(s)
     speaker=speaker_of(s)
    speech.stream=clip(s)
    speech_rest=speech.stream.get_length()+next[1]
    speech.volume_db=voices_db
    speech.play()
 var menu=mode in ["menu","tuner","archive","site","chapters","district","credits","help","victory","ending"]
 var duck=8. if speech.playing or (preview!=null and preview.playing) else 0.
 var levels_target={"storm":(-24. if menu else -19.)-duck*.5,"theme":(-12. if menu else -32.)-duck, "danger":(-14.-duck) if tension>.35 and mode=="play" else -61.}
 if mode=="winter":levels_target={"storm":-72.,"theme":-72.,"danger":-14. if tension>.35 else -72.}
 if mode=="photo":levels_target={"storm":-70.,"theme":-18.,"danger":-70.}
 if mode in ["pause","settings","dead"]:levels_target={"storm":-31.,"theme":-25.,"danger":-49.}
 focus_gain=move_toward(focus_gain,-44. if background else .0,delta*67.)
 if dry_field:levels_target["storm"]-=20.
 if mute or audio_scale<=0.:AudioServer.set_bus_mute(0,true)
 else:
  AudioServer.set_bus_mute(0,false)
  AudioServer.set_bus_volume_db(0,linear_to_db(maxf(audio_scale,.0001))-3.5+focus_gain)
 var air=time_of_day>=.0 and mode in ["play","photo","ending"]
 var local=-13.5-37.*room_gain-duck*.88 if mode=="photo" else -17.-39.*room_gain-duck*.69
 var night=smoothstep(.39,1.92,time_of_day)
 levels_target["courtyard"]=local+linear_to_db(maxf(.001,sqrt(1.-night))) if air else -72.
 levels_target["afterhours"]=local+linear_to_db(maxf(.001,sqrt(night))) if air else -72.
 for key in loops:
  levels[key]=move_toward(levels[key],levels_target[key],delta*(27. if key=="danger" else 21.))
  loops[key].volume_db=levels[key]+(linear_to_db(maxf(.0001,score_scale)) if key in ["theme","danger"] else 0.)
  if key in ["courtyard","afterhours"]:loops[key].stream_paused=levels[key]<-68. and not air
