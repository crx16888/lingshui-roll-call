extends "res://code/combat.gd"

const NAMES=["赵原","林夏","小舟"]
const FREQS=["87.4","92.6","103.7"]
const CHANNEL_TIME=6.
const UPLOAD_TIME=45.
const ROLL_WAIT=14.91
var help_active=false
var same_fail=0
var debrief_best=false
var perfect=false
var final_transition=.0
var lights_out=false
var roll_started=false
var end_clock=.0
const SAVEFILE="user://rollcall_v1.cfg"
var checkpoint={}
var lastbus=preload("res://code/lastbus.gd").new()
var relay=preload("res://code/relay.gd").new()
func save_at(mode):
 if mode=="line":return lastbus.saved
 if coda.is_late(mode):return coda.saves[mode]
 if mode=="relay":return relay.saved
 if mode=="story":return checkpoint
 return {}
func active_save():
 return save_at(playmode)
const STORY_ORDER=["story","relay","wind","finale"]
const STORY_TITLES=["再喊一遍","桥上回声","叶落之前","全员到齐"]
const STORY_PLACES=["主楼广场","彩虹桥","银杏路","中心体育场"]
const STORY_HOURS=["18:47","05:14","16:28","19:06"]
func main_chapter():
 if profile.last in STORY_ORDER and not save_at(profile.last).is_empty():return STORY_ORDER.find(profile.last)
 for pos in 4:
  if not save_at(STORY_ORDER[pos]).is_empty():return pos
 for pos in 4:
  if not has_finished(pos):return pos
 return 0
func has_finished(index):
 return profile[["cleared","relay_cleared","wind_cleared","finale_cleared"][index]]
var tuner=preload("res://code/tuner.gd").new()
var archive=preload("res://code/archive.gd").new()
var profile={"line0":0.,"line1":0.,"line2":0.,"tapes":0,"last_tape":0,"last":"","wind_cleared":false,"finale_cleared":false,"wind_best":0.,"finale_best":0.,"open_best":0,"lap0":0.,"lap1":0.,"lap2":0.,"library_best":0,"stadium_best":0,"relay_cleared":false,"relay_best":0.,"best_time":0.,"flawless":false,"bridge_best":0,"best":0,"cleared":false,"all":false,"total":0,"photos":0}
var campaign_time=.0
var wave_delay=0.
var wave_kills=0
var left_to_spawn=0
var wave_size=0
var next_spawn=.0
var used=[]
var current_item=""
var held_for=0.
var alt_distance=.0
var nearest_item=-1
var hint=""
var interact_label=""
var channel_text=""
var in_zone=false
var transmission_prev=-1
var threat_stage=0
var saved_text=.0
var help_clock=.0
var end_timer=.0
var continued=false
var around=Vector2.ZERO
var seed_clock=0.
var hold_now=false
var use_was_down=false
var safe_spawn=.0
var echo_hint=false
var closing=false
var quest=""
var guide=""
var retries=0
var scene_time=.0
var end_line=""
var mode_before="menu"
var current_checkpoint=""
var horde_timeout=0.
var bound_flash=0.
var suit_notice=0.
var next_supply=0.
var mock_no_save=false
var avoid_wave=0.
var aux_tutorial=false
var location="主楼广场"
var first_wave_done=false
var incoming=0
var after_call=0.
var ping_anim=0.
var revive=0.
var initial_tips=0.
var intro_flash=0.
var route_hint=.0
var mark_time=.0
var tracer_hint=Vector2.ZERO
var aim_target=Vector2.ZERO
var world_prompt=""
var campaign_phase=""
var pulse_time=0.
var player_ack=false
var pause_key_ready=false
var standard_wave=0
var danger_flag=false
var first_battery=false
var count_notice=0.
var late_contact=false
var force_hide=false
var mappressed=false
var can_get_pickup=false
var route_points=PackedVector2Array()
var last_warnings={}
var qa_slot=""
var save_issue=false
func profile_path():
 return qa_slot if auto_test else SAVEFILE
func write_profile():
 var dest=profile_path()
 if dest=="" or mock_no_save:return
 var config=ConfigFile.new()
 config.set_value("game","options",options)
 config.set_value("game","keys",bindings.keys)
 config.set_value("game","checkpoint",checkpoint)
 config.set_value("game","lastbus",lastbus.saved)
 config.set_value("game","relay",relay.saved)
 for k in coda.EPISODES:config.set_value("game",k,coda.saves[k])
 config.set_value("game","profile",profile)
 config.set_value("game","difficulty",difficulty)
 var staged=dest+".tmp"
 var err=config.save(staged)
 if err==OK:
  err=DirAccess.rename_absolute(ProjectSettings.globalize_path(staged),ProjectSettings.globalize_path(dest))
 save_issue=err!=OK
 if save_issue:print("Save unavailable: ",err)
func valid_progress(s):
 if not s is Dictionary:return false
 for field in ["people","difficulty","shots","hits","crits","kills"]:
  if typeof(s.get(field))!=TYPE_INT or s[field]<0 or s[field]>9999999:return false
 if s.people>3 or s.difficulty>2 or s.hits>s.shots or s.get("battery")!=true:return false
 if not s.get("bag") is Array or s.bag.size() not in [2,3] or not s.get("used") is Array:return false
 for i in s.bag:
  if typeof(i)!=TYPE_INT or i<0 or i>120:return false
 for i in s.used:
  if typeof(i)!=TYPE_INT or i<0 or i>=8:return false
 if typeof(s.get("assistance",false))!=TYPE_BOOL or typeof(s.get("failed_here",0))!=TYPE_INT:return false
 if typeof(s.get("uploaded"))!=TYPE_BOOL or (s.uploaded and s.people==0):return false
 if typeof(s.get("retries",0))!=TYPE_INT or typeof(s.get("damage",0.)) not in [TYPE_INT,TYPE_FLOAT]:return false
 return typeof(s.get("elapsed")) in [TYPE_INT,TYPE_FLOAT] and is_finite(s.elapsed) and s.elapsed>=.0
func read_profile():
 var dest=profile_path()
 if dest=="" or mock_no_save:return
 var config=ConfigFile.new()
 if not FileAccess.file_exists(dest) or config.load(dest)!=OK:return
 var prefs=config.get_value("game","options",{})
 if prefs is Dictionary:
  for key in options:
   if not prefs.has(key):continue
   var v=prefs[key]
   if key=="language" and typeof(v)==TYPE_INT:options[key]=clampi(v,0,3)
   elif key=="caption_lang" and typeof(v)==TYPE_INT:options[key]=clampi(v,0,4)
   elif key=="quality" and typeof(v)==TYPE_INT:options[key]=clampi(v,0,2)
   elif typeof(options[key])==TYPE_BOOL and typeof(v)==TYPE_BOOL:options[key]=v
   elif typeof(options[key])==TYPE_FLOAT and typeof(v) in [TYPE_INT,TYPE_FLOAT] and is_finite(v):
    var ranges={"sensitivity":[.2,2.6],"fov":[53.,87.],"shake":[.0,1.],"volume":[.0,1.],"music":[.0,1.],"brightness":[.64,1.57]}
    if ranges.has(key):options[key]=clampf(v,ranges[key][0],ranges[key][1])
 bindings.load_keys(config.get_value("game","keys",{}))
 var record=config.get_value("game","profile",{})
 if record is Dictionary:
  for k in profile:
   if typeof(record.get(k))==typeof(profile[k]):profile[k]=record[k]
 profile.tapes=clampi(profile.tapes,0,65535)
 profile.last_tape=clampi(profile.last_tape,0,15)
 var record2=config.get_value("game","checkpoint",{})
 checkpoint=record2 if valid_progress(record2) else {}
 var recording=config.get_value("game","relay",{})
 relay.saved=recording if relay.valid(self,recording) else {}
 for k in coda.EPISODES:
  var file=config.get_value("game",k,{})
  coda.saves[k]=file if coda.valid(self,k,file) else {}
 var commute=config.get_value("game","lastbus",{})
 lastbus.saved=commute if lastbus.valid(self,commute) else {}
 var level=config.get_value("game","difficulty",1)
 difficulty=clampi(level,0,2) if typeof(level)==TYPE_INT else 1
func snapshot():
 return {"failed_here":0,"assistance":help_active,"people":people,"battery":battery,"kills":kills,"shots":shots,"crits":crits,"hits":hits,"elapsed":elapsed,"difficulty":difficulty,"retries":retries,"bag":bag.duplicate(),"used":used.duplicate(),"uploaded":uploaded,"damage":damage_in}
func store_point():
 if playmode!="story":return
 same_fail=0
 checkpoint=snapshot()
 write_profile()
 saved_text=2.6
func mission_begin(kind:String,restore=false):
 lap.hide()
 playmode=kind
 if kind in STORY_ORDER:profile.last=kind
 if world.site==3:world.prepare_match(self)
 else:
  world.set_day(kind=="photo")
  world.reset_props(kind=="photo",false)
 if restore and not active_save().is_empty():difficulty=active_save().difficulty
 reset_combat()
 hardcap=12;help_active=false;same_fail=0;debrief_best=false;perfect=false
 end_clock=.0;lights_out=false;roll_started=false;final_transition=.0
 elapsed=0.;people=0;battery=false;evacuating=false;uploaded=false;tx=.0
 active_time=0.;campaign_time=0.;incoming=0;after_call=0.;retries=0
 wave=0;wave_delay=0.;wave_kills=0;left_to_spawn=0;next_spawn=0.;threat_stage=0;held_for=0.;current_item="";hint=""
 used=[];echo_hint=false;quest="";guide="";help_clock=0.;scene_time=0.;saved_text=.0;transmission_prev=-1
 revive=0.;end_timer=.0;player_ack=false;intro_flash=1.;continued=restore;initial_tips=18.;suit_notice=.0
 late_contact=false;in_zone=false;hold_now=false;free_hide=false;last_warnings={};first_wave_done=false
 use_was_down=false;mappressed=false;route_hint=.0;route_points=PackedVector2Array()
 state="play"
 if kind=="story":
  if restore and not checkpoint.is_empty():
   restore_point()
   initial_tips=.0
  else:
   checkpoint={}
   write_profile()
   world.dressing.start(sound)
   sound.speak("control0")
   sound.speak("control1")
   for pt in [Vector2(-4.4,-47.),Vector2(11.4,-51.),Vector2(-29.,-33.),Vector2(26.,-6.)]:
    spawn_enemy(0,pt)
   note("沿着橙色信号，去主楼台阶",4.)
 elif coda.is_late(kind):coda.start(self,restore)
 elif kind=="lap":lap.begin(self)
 elif kind=="line":lastbus.start(self,restore)
 elif kind=="relay":
  relay.start(self,restore)
 elif kind=="survival":
  battery=true
  initial_tips=6.
  if world.site!=3:
   world.cell.visible=false
   world.stage_lights[0].visible=false
  wave_delay=4.5
  position3=world.world_point(Vector2(.0,27.) if world.is_bridge else Vector2(0.,-31.))
  if world.is_stadium:
   position3=world.world_point(world.spawn)
   pitch=.057;yaw=-.078;world.show_score("WAVE 01")
  if world.is_bridge:pitch=.15
  if world.site==4:
   position3=world.world_point(Vector2(.0,17.7));yaw=.0;pitch=.178
  if world.site==3:
   position3=world.world_point(world.spawn);yaw=world.spawn_yaw;pitch=.037
   note("全域生存　·　"+world.site_name+"　　波次结束时自动补给",3.7)
  else:note("无尽守台　每一波结束后恢复生命和弹药",4.)
 else:
  initial_tips=9.
  if world.site==4:pitch=.186;yaw=.251
  if world.is_bridge:pitch=.17
  if world.is_stadium:pitch=.082;yaw=-.32
  note("地标漫游　按 H 隐藏界面　按 T 切换光线",5.)
 camera_height=position3.y+1.64
 motion(.001)
 if world.site!=3:world.tune(people,battery,evacuating,uploaded,playmode=="story")
 refresh_task()
func restore_inventory(s):
 people=s.people;battery=s.battery
 if world.site!=3:world.cell.visible=not battery;world.stage_lights[0].visible=not battery
 kills=s.kills;shots=s.shots;crits=s.crits;hits=s.hits;elapsed=s.elapsed;damage_in=s.get("damage",0.)
 retries=s.get("retries",0)
 same_fail=s.get("failed_here",0) if typeof(s.get("failed_here",0))==TYPE_INT else 0
 help_active=s.get("assistance",false)==true
 if help_active:hardcap=5
 used=s.used.duplicate()
 for m in used:world.supply_available(m,false)
 bag=[maxi(32,s.bag[0]),maxi(10,s.bag[1]),maxi(18,s.bag[2]) if s.bag.size()>2 else 24]
 uploaded=s.get("uploaded",false)
func restore_point():
 restore_inventory(checkpoint)
 position3=world.world_point(world.safe_pos([Vector2(0,-57.),Vector2(-9.,-32.),Vector2(23.,17.),Vector2(-22.,48.)][people]))
 if uploaded:position3=world.world_point(Vector2(.0,63.))
 var desired=marker()-Vector2(position3.x,position3.z)
 yaw=atan2(-desired.x,-desired.y)
 pitch=0.
 guard=3.5
 note("已减少同时追击的敌人　生命与弹药已恢复" if help_active else "已回到存档点　生命与基础弹药已恢复")
 if not uploaded:
  seed_wave([2,4,5,3][people],2.1)
  if not battery:sound.speak("control1")
  elif people==0:sound.speak("control2")
func seed_wave(num:int,delay:float):
 var delta=maxi(1,roundi(num*(.52 if help_active else [.71,1.,1.23][difficulty])))
 incoming=mini(16,incoming+delta)
 next_spawn=delay
func trigger_rescue():
 var n=people
 people+=1
 health=minf(100.,health+24.)
 heal_fx=.45;guard=1.35
 bag[0]=mini(96,bag[0]+14);bag[1]=mini(38,bag[1]+4);bag[2]=mini(96,bag[2]+12)
 throwable=mini(2,throwable+1)
 sound.fx("ping",-6.)
 after_call=12.0
 if n==0:
  sound.speak("he0",true)
  sound.speak("he1")
  sound.speak("control4")
  seed_wave(5,1.95)
 elif n==1:
  sound.speak("she1",true)
  sound.speak("she2")
  seed_wave(6,2.35)
 else:
  sound.speak("knock",true)
  sound.speak("control6",false,1.1)
  seed_wave(5,2.15)
 note("已登记　"+NAMES[n]+"　　弹药与信标已补充",3.3)
 store_point()
func claim(i:int):
 used.append(i)
 world.supply_available(i,false)
 bag[0]=mini(108,bag[0]+26);bag[1]=mini(35,bag[1]+8);bag[2]=mini(96,bag[2]+24)
 health=minf(100.,health+43.)
 heal_fx=.62;throwable=mini(3,throwable+1)
 sound.fx("acquire",-8.)
 note("补给已领取　生命 +43　弹药与信标已补充")
func marker()->Vector2:
 if coda.is_late(playmode):return coda.destination(self)
 if playmode=="relay":return relay.destination(self)
 if uploaded:return world.door_pos
 if evacuating or people==3:return world.exit_pos
 if not battery:return world.cell_pos
 return world.station_pos[people]
func refresh_task():
 if playmode=="photo":
  quest="凌水漫游"
  guide="绕过水池，沿正门台阶进入中庭" if world.site==4 else "沿蓝色跑道和内场自由探索" if world.is_stadium else "自由探索彩虹桥与引桥" if world.is_bridge else "自由探索主楼广场与伯川北侧"
 elif coda.is_late(playmode):coda.guide(self)
 elif playmode=="lap":lap.describe(self)
 elif playmode=="line":lastbus.describe(self)
 elif playmode=="relay":relay.task(self)
 elif playmode=="survival":
  if wave_delay>0:
   quest="第 %02d 波　/　%02d 秒后开始"%[wave+1,ceili(wave_delay)]
   guide="整理装备，留意来袭方向"
  else:
   quest=("第 %02d 波　全域生存" if world.site==3 else "第 %02d 波　无尽守台")%wave
   guide="剩余 %02d　　累计消灭 %d"%[enemies_active+left_to_spawn,kills]
 elif uploaded:
  quest="前往撤离车"
  guide="靠近亮绿灯的车门，长按 E 上车"
 elif evacuating:
  quest="守住上传区　%02d 秒"%ceili(maxf(0.,UPLOAD_TIME-tx))
  guide="保持在薄荷色光圈内" if in_zone else "已暂停　返回光圈继续上传"
 elif not battery:
  quest="取回备用电芯"
  guide="前往主楼台阶，长按 E 拾取"
 elif people<3:
  quest="呼叫"+NAMES[people]+"　/　"+FREQS[people]+" MHz"
  guide="靠近橙色电台，按住 E 保持通话 6 秒" if people==0 else "继续呼叫，或前往绿色信号处提前撤离"
 else:
  quest="上传救援名单"
  guide="去伯川前的绿色信号处，长按 E 开始"
func check_interact(dt):
 var former=current_item
 current_item="";hint="";interact_label=""
 if playmode=="photo":return
 var p=Vector2(position3.x,position3.z)
 nearest_item=-1
 var nearest_dist=16.
 for i in world.supply_pos.size():
  if used.has(i):continue
  var d=p.distance_to(world.supply_pos[i])
  if d<nearest_dist:
   nearest_item=i;nearest_dist=d
 if nearest_dist<2.45:
  current_item="s"+str(nearest_item)
  interact_label="领取补给";held_for=.35
 if playmode=="story":
  if not battery and p.distance_to(world.cell_pos)<2.75:
   current_item="cell";interact_label="取回备用电芯";held_for=.61
  elif battery and people<3 and not evacuating and not uploaded and p.distance_to(world.station_pos[people])<3.02:
   current_item="call"+str(people);interact_label="呼叫"+NAMES[people];held_for=CHANNEL_TIME
  elif people>0 and not evacuating and not uploaded and p.distance_to(world.exit_pos)<2.89:
   current_item="upload";interact_label=("仅登记 %d 人，确认上传"%people) if people<3 else "上传完整名单";held_for=1.6 if people<3 else .78
  elif uploaded and p.distance_to(world.door_pos)<3.18:
   current_item="leave";interact_label="登车撤离";held_for=.69
 if playmode=="line":lastbus.probe(self,p)
 if playmode=="relay":relay.probe(self,p)
 if coda.is_late(playmode):coda.probe(self,p)
 if former!=current_item:
  if freq>.0 and former.begins_with("call"):note("通话中断　返回电台重新呼叫",1.35)
  freq=.0;count_notice=.0
 if not current_item.is_empty():
  hint=interact_label
  if use_input and not use_was_down:
   if freq<=.0:
    sound.fx("scan",-9.)
    if current_item.begins_with("call"):
     noise(position3,40.,.98)
     for a in foes:
      if not a.down:a.anger=maxf(a.anger,7.5)
   freq+=dt;count_notice-=dt
   if current_item.begins_with("call"):
    loud=.96
    if count_notice<=0.:
     count_notice=1.
     sound.fx("scan",-17.,1.+freq*.07)
   if freq>=held_for:
    var done=current_item
    freq=0.;current_item="";hint="";use_was_down=true
    if done=="cell":
     battery=true;world.cell.visible=false;world.stage_lights[0].visible=false
     sound.speak("control2",true);sound.speak("control3")
     sound.fx("acquire",-7.)
     note("备用电芯已接通　返回广场上的橙色电台",3.52)
     store_point();seed_wave(3,2.)
    elif done.begins_with("call"):trigger_rescue()
    elif done=="ticket":lastbus.collect(self)
    elif done=="upload":
     evacuating=true;tx=.0;incoming=0
     world.range_ring.visible=true;transmission_prev=-1
     sound.speak("control7",true);sound.fx("beacon",-9.)
     in_zone=true
     # Preserve the enemies that followed the player, but avoid stacking two full groups.
     var first=clampi(5-enemies_active,0,4)
     if first>0:seed_wave(first,1.7)
     for a in foes:a.anger=59.
     if enemies_active>4:note("追兵已抵达　用 Q 信标引开它们",3.)
    elif done.begins_with("recv"):relay.receive(self)
    elif done in ["tape","wire"]:coda.collect(self)
    elif done in ["send","leave","handoff"]:finish_round()
    elif done.begins_with("s"):claim(nearest_item)
  elif freq>0.:
   if current_item.begins_with("call"):note("通话中断　按住 E 重新呼叫",1.4)
   freq=.0
 if not use_input:use_was_down=false
func finish_round():
 state="ending"
 end_timer=0.;player_ack=false
 guard=100.
 clear_buttons();gun.visible=false;torch.visible=false
 vfx.clear();mappressed=false
 for a in foes:a.queue_free()
 foes.clear()
 sound.clear()
 end_clock=.0;roll_started=false;final_transition=.0;lights_out=false
 if playmode=="line":lastbus.finish(self);return
 if coda.is_late(playmode):
  coda.finish(self)
  return
 if playmode=="relay":
  relay.finish(self)
  return
 if people==3:
  sound.speak("he3",true,.37)
  sound.speak("she3",false,.38)
  sound.speak("knock",false,.67)
  sound.speak("control9")
 else:sound.speak("control13")
 end_line="请回答最后一次点名" if people==3 else "撤离成功"
 profile.cleared=true
 if people==3:
  profile.all=true
  if not help_active and retries==0:
   perfect=damage_in<=.01
   if perfect:profile.flawless=true
   if profile.best_time<=0. or elapsed<profile.best_time:
    debrief_best=true
    profile.best_time=elapsed
 profile.total+=kills
 checkpoint={}
 write_profile()
 mouse_for_state()
func ending_step(dt):
 end_clock+=dt;end_timer+=dt
 if playmode=="line":lastbus.ending(self,dt);return
 if coda.is_late(playmode):
  coda.ending(self,dt)
  return
 if playmode=="relay":
  relay.ending(self,dt)
  return
 if end_clock<.6:final_transition=clampf(end_clock*2.,0.,1.)
 else:
  if not lights_out:
   lights_out=true
   world.reset_props(true,true)
   world.set_day(false)
   world.flash=.0;world.mat.set_shader_parameter("pulse",.0)
   camera.fov=47.
  final_transition=maxf(0.,1.-(end_clock-.66)*.83)
  camera.position=Vector3(11.2+3.4*sin(end_clock*.082),1.94+minf(3.,end_clock*.113),-13.4-minf(8.,end_clock*.41))
  camera.look_at(Vector3(-8.,6.75,-57.))
 if (people==3 and player_ack and end_timer>=3.69) or (people!=3 and end_timer>=4.3):
  state="victory";mouse_for_state()
func on_death():
 if state!="play":return
 state="dead";end_timer=0.;clear_buttons()
 sound.cut();sound.fx("dead",-5.);gun.visible=false
 if playmode=="survival":remember_best()
 if not active_save().is_empty():
  retries+=1;same_fail+=1
  var save=active_save()
  save.retries=retries;save.failed_here=same_fail
 write_profile()
 mouse_for_state()
func mouse_for_state():pass
func record_best():
 return [profile.best,profile.bridge_best,profile.stadium_best,profile.open_best,profile.library_best][world.site]
func remember_best():
 if world.site==4:profile.library_best=maxi(profile.library_best,wave)
 elif world.site==3:profile.open_best=maxi(profile.open_best,wave)
 elif world.is_stadium:profile.stadium_best=maxi(profile.stadium_best,wave)
 elif world.is_bridge:profile.bridge_best=maxi(profile.bridge_best,wave)
 else:profile.best=maxi(profile.best,wave)
func bridge_spawn():
 var p=Vector2(position3.x,position3.z)
 var direction=1 if randf()>.50 else -1
 if p.y<-30.:direction=1
 elif p.y>24.:direction=-1
 for i in 17:
  var q=Vector2(randf_range(-4.3,4.3),clampf(p.y+direction*randf_range(20.,36.),-54.6,49.))
  if world.available(q) and q.distance_to(p)>18.:
   if (-camera.global_basis.z).dot((world.world_point(q,1.)-camera.position).normalized())>.4 and q.distance_to(p)<31. and i<13:continue
   return q
 return world.safe_pos(Vector2(0.,48. if p.y<0. else -52.))
func random_spawn(where=Vector2.INF)->Vector2:
 if world.site==3:return world.patrol_spawn(self)
 if world.site==4:return world.reading.spawn_at(world,self)
 if world.is_bridge:return bridge_spawn()
 var best=Vector2.INF
 var here=Vector2(position3.x,position3.z)
 var forward=Vector2(-sin(yaw),-cos(yaw))
 var max_score=-INF
 for k in 26:
  var cand=here+Vector2.from_angle(randf()*TAU)*randf_range(15.4,25.8)
  if not world.available(cand) or absf(cand.x)>47.:continue
  var gp=world.grid_id(cand)
  if world.routes.is_point_solid(gp):continue
  var facing=forward.dot(here.direction_to(cand))
  var score=randf()-.49*facing
  if facing>.376 and world.clear_view(camera.position,world.world_point(cand,1.4)):continue
  if not world.traversable(here,cand):score+=.06
  var busy=false
  for a in foes:
   if not a.down and Vector2(a.position.x,a.position.z).distance_squared_to(cand)<5.6:busy=true;break
  if not busy and score>max_score:
   max_score=score;best=cand
 if best!=Vector2.INF:return best
 return world.safe_pos(here-forward*17.)
func direct_spawn():
 var roll=randf()
 var kind=0
 if playmode in ["story","relay","wind","finale"]:
  if (people>0 or evacuating) and roll<.31:kind=1
  if (people>1 or evacuating) and roll>.83:kind=2
  if playmode=="finale" and roll<.26:kind=1
 else:
  if wave>1 and roll<.37:kind=1
  elif wave>2 and roll>.84:kind=2
 var p=random_spawn()
 if p.distance_to(Vector2(position3.x,position3.z))<9.:return false
 var a=spawn_enemy(kind,p,true)
 a.anger=45. if playmode=="survival" else 24.
 if playmode=="survival":
  a.speed*=1.+minf(.55,wave*.032)
  a.life*=1.+minf(1.35,(wave-1)*.064)
 return true
func wave_tick(dt):
 if world.site==3:world.move_front(self)
 if wave_delay>0.:
  wave_delay-=dt
  if wave_delay<=0.:
   wave+=1;wave_size=4+wave*2
   if world.is_stadium:world.show_score("WAVE %02d"%wave)
   left_to_spawn=wave_size;wave_kills=kills;next_spawn=.0
   sound.fx("beacon",-10.)
   horde_timeout=74.
 elif left_to_spawn>0 and next_spawn<=0 and enemies_active<hardcap:
  if direct_spawn():left_to_spawn-=1
  next_spawn=maxf(.35,1.72-wave*.117)
 elif left_to_spawn==0 and enemies_active==0 and wave>0:
  wave_delay=8.1
  health=minf(100.,health+31.);bag[0]=mini(115,bag[0]+18+wave*4);bag[1]=mini(36,bag[1]+4+wave);bag[2]=mini(114,bag[2]+22+3*wave)
  throwable=mini(3,throwable+1)
  sound.fx("ping",-7.)
  if world.site==3 and wave%2==0:
   # A defended area goes through a full cycle of day, sunset, night and dawn.
   var next_hour=posmod(world.hour+1,3)
   world.set_hour(self,next_hour,10.8)
   var msg=["天快亮了","太阳落山了","入夜了　F 开启手电"][next_hour]
   note(msg+"　·　补给已送达",4.)
  else:note("本波清空　自动补给已送达")
  remember_best()
  write_profile()
 else:
  horde_timeout-=dt
  for a in foes:
   if a.down:continue
   a.anger=18.
   if a.stuck_time>1.4 or (a.born>35. and a.position.distance_to(position3)>14. and not a.saw_player):
    var new_point=random_spawn()
    if new_point.distance_to(Vector2(position3.x,position3.z))<8.:continue
    a.position=world.world_point(new_point)
    a.nav_path=PackedVector2Array();a.born=0.;a.stuck_time=0.
func story_tick(dt):
 var p=Vector2(position3.x,position3.z)
 if evacuating:
  var was=in_zone
  in_zone=p.distance_to(world.exit_pos)<13.
  if in_zone:
   tx+=dt
   var round_id=floori(tx/8.0)
   if round_id!=transmission_prev:
    transmission_prev=round_id
    if round_id>0 and tx<41.:
     var goal_count=[0,3,3,4,4,5][clampi(round_id,0,5)]
     var limit=[4,6,8][difficulty]
     if help_active:limit=3
     var pressure=clampi(limit-enemies_active-incoming,0,goal_count)
     if pressure>0:seed_wave(pressure,.13)
     if round_id==2 and health<59.:note("附近的绿色补给箱能恢复生命",3.)
   if tx>=UPLOAD_TIME:
    uploaded=true;evacuating=false;world.range_ring.visible=false
    incoming=0
    sound.speak("control8",true)
    sound.fx("ping",-6.)
    store_point()
    guard=4.
  elif was:
   sound.speak("control11",true);note("回到绿色光圈内继续上传",3.)
 elif not uploaded:
  if people==1 and not echo_hint and p.distance_to(world.station_pos[1])<26.:
   echo_hint=true
   sound.speak("she0")
   seed_wave(3,1.3)
  if people==2 and not late_contact and p.distance_to(world.station_pos[2])<33.:
   late_contact=true
   var a=spawn_enemy(2,random_spawn(),true)
   a.anger=25.
  if after_call<=0. and active_time>35. and enemies_active<2 and incoming==0:
   after_call=19.
   seed_wave(2,2.)
 var ceiling=hardcap
 if evacuating:ceiling=mini(ceiling,[4,6,9][difficulty])
 if incoming>0 and next_spawn<=0. and enemies_active<ceiling:
  if direct_spawn():incoming-=1
  next_spawn=randf_range(.87,1.82)
 for a in foes:
  if not a.down and a.born>43. and not a.saw_player and a.position.distance_to(position3)>42.:
   a.down=true;a.falling=2.2
func task_tick(dt):
 active_time=maxf(active_time,.0)
 saved_text-=dt
 initial_tips-=dt
 next_spawn-=dt;after_call-=dt
 intro_flash=maxf(0.,intro_flash-dt*1.2)
 var p=Vector2(position3.x,position3.z)
 location="主楼广场" if p.y<-12 else "广场南段" if p.y<54. else "伯川北侧"
 if world.site==4:location="伯川中庭" if p.y<-5. else "伯川台阶" if p.y<12.4 else "伯川南广场"
 if world.is_stadium:location="中心体育场"
 if world.site==3:
  var sector=world.closest(p)
  location=world.SCENES[sector] if sector>=0 else "凌水主校区"
 if world.is_bridge:location="彩虹桥" if absf(p.y)<35. else "修远路"
 check_interact(dt)
 if state!="play":return
 if playmode=="lap":
  lap.tick(self,dt,p)
  if state!="play":return
 if coda.is_late(playmode):
  coda.tick(self,dt,p)
  if state!="play":return
 if playmode=="line":lastbus.tick(self,dt,p)
 if playmode=="relay":relay.tick(self,dt,p)
 if playmode=="story":
  if elapsed<9.:world.dressing.tick(elapsed,sound,position3,dt)
  story_tick(dt)
 if playmode=="survival":wave_tick(dt)
 refresh_task()
 if playmode=="story":
  world.tune(people,battery,evacuating,uploaded,true)
  if freq>0. and current_item.begins_with("call"):
   world.live_wave(people,.35+.65*freq/CHANNEL_TIME)
  elif evacuating:world.live_wave(3,.46+.31*sin(elapsed*3.7) if in_zone else .0)
  else:world.live_wave(-1,.0)
  route_hint-=dt
  if route_hint<=.0 or aim_target!=marker():
   route_hint=.64
   aim_target=marker()
   route_points=world.route(p,world.safe_pos(aim_target+Vector2(0.,1.36)))
 if world.site!=3 and ((world.is_bridge and (p.y<-56.1 or p.y>50.84)) or absf(p.x)>53.45 or p.y<world.zmin+.42 or p.y>world.zmax-.56):
  bound_flash=.67
 else:bound_flash=maxf(.0,bound_flash-dt)
