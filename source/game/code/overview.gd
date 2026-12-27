extends "res://code/outdoors.gd"
const StreamingData=preload("res://code/webmaps.gd")
# The full exterior shares a deferred model between flight, ground and survival.
const VIEWS=[
 ["主楼广场",Vector3(262,16,268),Vector3(325,87,437)],
 ["伯川图书馆",Vector3(264,14,428),Vector3(208,72,307)],
 ["凌水湖",Vector3(-119,8,-99),Vector3(-2,86,17)],
 ["中心体育场",Vector3(465,6,503),Vector3(635,128,707)],
 ["令希图书馆",Vector3(-694,37,-241),Vector3(-812,108,-90)],
 ["彩虹桥",Vector3(-193,10,-192),Vector3(-113,65,-67)],
 ["银杏路",Vector3(-99,18,114),Vector3(-64,62,228)],
 ["研究生教育大楼",Vector3(576,40,-549),Vector3(480,115,-405)],
 ["凌水全景",Vector3(6,18,1),Vector3(-101,771,786)]
]
var mat:ShaderMaterial
var done=false
var generating=false
var progress=.0
var detail=preload("res://code/details.gd").new()
var floorfield:PackedByteArray
var autopilot=true
var index=0
var focus=Vector3.ZERO
var cam_offset=Vector3.ZERO
var intro=0.
var flying=Vector3.ZERO
var paused=false
var loop_time=0.
var home_pos=Vector3.ZERO
var last_look=Vector2.ZERO
var highlight=0.
var fade=0.
func generate():
 if done or generating:return
 generating=true
 var started=Time.get_ticks_msec()
 mat=ShaderMaterial.new()
 mat.shader=preload("res://shaders/overview.gdshader")
 mat.set_shader_parameter("detail",load("res://art/cloud.png"))
 mat.set_shader_parameter("leafmask",load("res://art/leafmask.png"))
 mat.set_shader_parameter("shore",load("res://art/shore.png"))
 mat.set_shader_parameter("depth_sun",StreamingData.shadows())
 floorfield=FileAccess.get_file_as_bytes(StreamingData.path("res://art/sky_floor.lsc")).decompress(576*576,FileAccess.COMPRESSION_DEFLATE)
 lanes=FileAccess.get_file_as_bytes(StreamingData.path("res://art/walk.lsc")).decompress(4096*4096*2,FileAccess.COMPRESSION_DEFLATE)
 atlas=load("res://art/atlas.png")
 var f=FileAccess.open(StreamingData.path("res://art/overview.lsc"),FileAccess.READ)
 var total=f.get_32()
 var tick=Time.get_ticks_msec()
 for i in total:
  var level=f.get_32()
  var length=f.get_32()
  var n=f.get_32()
  var data=f.get_buffer(length).decompress(n*20,FileAccess.COMPRESSION_DEFLATE)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=data.slice(0,n*12).to_vector3_array()
  arrays[Mesh.ARRAY_CUSTOM0]=data.slice(n*12,n*16)
  arrays[Mesh.ARRAY_CUSTOM1]=data.slice(n*16)
  var m=ArrayMesh.new()
  m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  var inst=MeshInstance3D.new()
  inst.mesh=m;inst.material_override=mat
  inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  inst.visibility_range_end=[3700.,634.,307.][level]
  inst.visibility_range_end_margin=14.
  add_child(inst)
  progress=float(i+1)/total
  if Time.get_ticks_msec()-tick>21:
   await get_tree().process_frame
   tick=Time.get_ticks_msec()
 f.close()
 plant_tiles()
 street_lights()
 detail.load_objects(self)
 done=true
 generating=false
 print("Overview ",total," cells ",Time.get_ticks_msec()-started," ms")
func minimum(x,z):
 var a=clampi(roundi(x*.25)+288,0,575)
 var b=clampi(roundi(z*.25)+288,0,575)
 return maxf(13.,float(floorfield[b*576+a])+8.)
func show_view(g,n):
 walking=false
 g.mappressed=false
 g.camera.near=.79;g.camera.far=4600.
 index=posmod(n,VIEWS.size())
 var v=VIEWS[index]
 focus=v[1]
 cam_offset=v[2]-focus

 autopilot=true
 g.camera.position=focus+cam_offset
 flying=Vector3.ZERO
 loop_time=0.
 g.camera.fov=56.
 orient(g)
 highlight=4.2;fade=.41
func orient(g):
 g.camera.look_at(focus,Vector3.UP)
 g.pitch=g.camera.rotation.x;g.yaw=g.camera.rotation.y
 last_look=Vector2(g.pitch,g.yaw)
func manual(g):
 if not autopilot:return
 autopilot=false
 g.pitch=g.camera.rotation.x;g.yaw=g.camera.rotation.y
 flying=Vector3.ZERO
func move_view(g,dt):
 g.note_time-=dt
 if g.mappressed:return
 if walking:
  fade=maxf(.0,fade-dt);highlight-=dt
  move_foot(g,dt)
  return
 var vertical=0.
 if not g.auto_test:
  vertical=float(g.bindings.down(KEY_E))-float(g.bindings.down(KEY_Q))
  if g.bindings.down(KEY_SPACE):vertical=1.
 fade=maxf(0.,fade-dt)
 highlight-=dt
 if g.wish.length_squared()>.0 or absf(vertical)>.0 or absf(g.yaw-last_look.y)>.0002 or absf(g.pitch-last_look.x)>.0002:
  var look=Vector2(g.pitch,g.yaw)
  manual(g)
  g.pitch=look.x;g.yaw=look.y
 if autopilot:
  loop_time+=dt
  g.camera.position=focus+cam_offset.rotated(Vector3.UP,loop_time*(.018 if index!=8 else .009))
  g.camera.position.y=maxf(g.camera.position.y,minimum(g.camera.position.x,g.camera.position.z))
  orient(g)
 else:
  var v=Vector3(g.wish.x,0.,g.wish.y).rotated(Vector3.UP,g.yaw)+Vector3.UP*vertical
  flying=flying.lerp(v.limit_length(1.)*(158. if g.sprint_input else 42.),1.-exp(-dt*5.9))
  var p=g.camera.position+flying*dt
  p.x=clampf(p.x,-1040.,1040.)
  p.z=clampf(p.z,-1010.,1010.)
  var base=minimum(p.x,p.z)
  p.y=clampf(p.y,base,859.)
  g.camera.position=p
  g.camera.rotation=Vector3(g.pitch,g.yaw,0.)
  last_look=Vector2(g.pitch,g.yaw)
 g.camera.fov=lerpf(g.camera.fov,34. if g.aim_input else 64. if index==8 else 56.,1.-exp(-dt*9.))

# Wide-area walking uses the same simplified exterior mesh as flight. These
# are game-local coordinates of nine scenic starts, not a surveyed map.
var walking=false
var atlas
var foot=Vector2.ZERO
var low=0.
var takeoff=0.
var miles=0.
var stride=.0
var next_heel=.0
var upward=.0
var lift=.0
var stalled=.0
var entrance=.0
var where=0
const STOPS=[
 [Vector2(262.,294.),Vector2(262.,269.),.21],
 [Vector2(263.,516.),Vector2(264.,465.),.187],
 [Vector2(-67.5,-71.),Vector2(-134.,-133.),-.047],
 [Vector2(422.,532.),Vector2(451.,480.),.063],
 [Vector2(-617.,-226.),Vector2(-675.,-240.),.207],
 [Vector2(-189.,-192.),Vector2(-229.,-181.),.124],
 [Vector2(-101.,124.),Vector2(-95.,48.),.078],
 [Vector2(549.,-492.),Vector2(565.,-547.),.259],
 [Vector2(416.,191.),Vector2(447.,192.),.212]
]
const SCENES=["主楼广场","伯川图书馆","凌水湖","中心体育场","令希图书馆","彩虹桥","银杏路","研究生教育大楼","校史馆"]
func land(g,p,heading,tilt):
 var a=nearby(p)
 if a==Vector2.INF:return false
 g.mappressed=false;g.clear_buttons()
 autopilot=false;walking=true;flying=Vector3.ZERO
 stalled=.0;lift=.0;upward=.0;entrance=3.
 g.camera.near=.08;g.camera.far=2875.
 foot=a;low=height(a)+1.65
 g.camera.position=Vector3(foot.x,low,foot.y)
 g.yaw=heading;g.pitch=tilt
 g.camera.rotation=Vector3(tilt,heading,0.)
 g.camera.fov=69.
 last_look=Vector2(g.pitch,g.yaw)
 where=closest(foot)
 fade=.35;highlight=3.9
 return true
func walk_home(g,n):
 index=posmod(n,STOPS.size())
 var v=STOPS[index]
 var delta=v[1]-v[0]
 if not land(g,v[0],atan2(-delta.x,-delta.y),v[2]):return false
 where=index
 return true
func go_to(g,n):
 g.mappressed=false
 if walking:walk_home(g,n)
 else:show_view(g,n)
func alternate(g):
 g.mappressed=false
 if walking:
  walking=false;autopilot=false
  flying=Vector3.ZERO
  takeoff=maxf(minimum(foot.x,foot.y)+12.,low+38.)
  g.camera.position=Vector3(foot.x,takeoff,foot.y)
  g.camera.near=.79;g.camera.far=4600.
  g.pitch=-.43
  g.camera.rotation=Vector3(g.pitch,g.yaw,0.)
  last_look=Vector2(g.pitch,g.yaw)
  highlight=3.7;fade=.33
  g.clear_buttons()
 elif autopilot:walk_home(g,index)
 else:
  var loc=g.camera.position
  if not land(g,Vector2(loc.x,loc.z),g.yaw,.035):
   g.note("这里没有连续地面　请向校园中央飞行或按数字键换景",3.1)
func closest(p):
 var nearest=-1
 var z=142.
 for j in STOPS.size():
  var d=STOPS[j][0].distance_to(p)
  if d<z:nearest=j;z=d
 return nearest
func move_foot(g,dt):
 var pace=8.82 if g.sprint_input else 3.95
 if g.aim_input:pace=1.91
 var direction=Vector3(g.wish.x,.0,g.wish.y).rotated(Vector3.UP,g.yaw)
 flying=flying.lerp(direction*pace,1.-exp(-dt*18.))
 var offset=Vector2(flying.x,flying.z)*dt
 var n=clampi(ceili(offset.length()/.173),1,6)
 var s=offset/n
 var original=foot
 for j in n:
  var goal=foot+s
  if field(goal)<32768:foot=goal
  elif field(Vector2(goal.x,foot.y))<32768:foot.x=goal.x
  elif field(Vector2(foot.x,goal.y))<32768:foot.y=goal.y
 var travelled=original.distance_to(foot)
 if travelled<offset.length()*.24 and g.wish.length()>.45:stalled+=dt
 else:stalled=.0
 stride+=travelled
 miles+=travelled
 low=lerpf(low,height(foot)+1.65,1.-exp(-dt*20.))
 if lift>0. or upward>.0:
  upward-=dt*16.
  lift+=upward*dt
  if lift<=0.:lift=.0;upward=.0
 elif stride>=next_heel:
  next_heel=stride+(2.5 if g.sprint_input else 1.81)
  if stride>.1:g.sound.fx("step"+str(randi_range(0,2)),-22.,randf_range(.87,1.05))
 g.camera.position=Vector3(foot.x,low+lift+g.options.shake*.022*sin(stride*3.4),foot.y)
 g.camera.rotation=Vector3(g.pitch,g.yaw,0.)
 g.camera.fov=lerpf(g.camera.fov,30. if g.aim_input else g.options.fov+(4. if g.sprint_input and g.wish.length()>.5 else .0),1.-exp(-dt*11.))
 if entrance>.0:entrance-=dt
 elif travelled>.0:where=closest(foot)
# Per-species instancing and per-tile culling replace the skyline's tree clusters at eye level.
func plant_tiles():
 branches=ShaderMaterial.new()
 branches.shader=preload("res://shaders/grove.gdshader")
 branches.set_shader_parameter("detail",load("res://art/cloud.png"))
 branches.set_shader_parameter("depth_sun",StreamingData.shadows())
 branches.set_shader_parameter("sprig",load("res://art/sprig.png"))
 var f=FileAccess.open(StreamingData.path("res://art/groves.lsc"),FileAccess.READ)
 var library=[]
 for i in f.get_32():
  var n=f.get_32()
  var raw=f.get_buffer(f.get_32())
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=raw.slice(0,n*12).to_vector3_array()
  arrays[Mesh.ARRAY_TEX_UV]=raw.slice(n*12,n*20).to_vector2_array()
  var colors=PackedByteArray()
  colors.resize(4*n)
  for j in n:colors[4*j]=raw[n*20+j]
  arrays[Mesh.ARRAY_CUSTOM0]=colors
  var m=ArrayMesh.new()
  m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  library.append(m)
 var amount=f.get_32()
 for i in amount:
  var family=f.get_32()
  var n=f.get_32()
  var raw=f.get_buffer(n*40).to_float32_array()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true
  mm.mesh=library[family];mm.instance_count=n
  for j in n:
   var a=j*10
   var b=Basis(Vector3.UP,raw[a+9])
   var pos=Vector3(raw[a],raw[a+1],raw[a+2])
   var size=Vector3(raw[a+3],raw[a+4],raw[a+5])
   mm.set_instance_transform(j,Transform3D(b.scaled_local(size),pos))
   mm.set_instance_color(j,Color(raw[a+6],raw[a+7],raw[a+8]))
  var tile=MultiMeshInstance3D.new()
  tile.multimesh=mm
  tile.material_override=branches
  tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  tile.visibility_range_end=141.
  tile.visibility_range_end_margin=5.
  add_child(tile)
 f.close()

const HOURS=["晴日","晚霞","月夜"]
var hour=0
var mix_time=.0
var shift_rate=.0
var branches:ShaderMaterial
var light_shader:ShaderMaterial
var glow_nodes
var last_mix=-1.
var last_lamp=false
var last_flare=.0
func street_lights():
 var lamps=JSON.parse_string(FileAccess.get_file_as_string("res://art/lanterns.json"))
 for shader in [branches,mat]:shader.set_shader_parameter("lumen",load("res://art/lumen.png"))
 light_shader=ShaderMaterial.new()
 light_shader.shader=preload("res://shaders/beads.gdshader")
 var mesh=QuadMesh.new()
 mesh.size=Vector2(2.,2.)
 var group=MultiMesh.new()
 group.transform_format=MultiMesh.TRANSFORM_3D
 group.use_colors=true
 group.mesh=mesh;group.instance_count=lamps.size()
 for i in lamps.size():
  var a=lamps[i]
  group.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(a[0],a[1],a[2])))
  group.set_instance_color(i,Color(a[3],a[4],0.,1.))
 glow_nodes=MultiMeshInstance3D.new()
 glow_nodes.multimesh=group
 glow_nodes.material_override=light_shader
 glow_nodes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 glow_nodes.extra_cull_margin=14.
 add_child(glow_nodes)
func set_hour(g,n,duration=.0):
 hour=posmod(n,3)
 if duration<=.0:
  mix_time=float(hour);shift_rate=.0
  last_mix=-1.
  apply_hour(g)
 else:
  shift_rate=absf(float(hour)-mix_time)/duration
func next_hour(g):
 set_hour(g,hour+1,1.23)
 highlight=2.45
 g.note(HOURS[hour],1.76)
func tick_sky(g,dt):
 detail.water(g,dt)
 if shift_rate>.0:
  mix_time=move_toward(mix_time,float(hour),dt*shift_rate)
  if mix_time==float(hour):shift_rate=.0
 apply_hour(g)
func apply_hour(g):
 var fl=g.shot_flash if g.options.flash else .0
 if last_lamp!=g.use_flashlight or last_flare!=fl:
  last_lamp=g.use_flashlight
  last_flare=fl
  for shader in [branches,mat,detail.material]:
   shader.set_shader_parameter("hand_lamp",1. if last_lamp else .0)
   shader.set_shader_parameter("discharge",last_flare*9.)
 if last_mix==mix_time:return
 last_mix=mix_time
 var amber=smoothstep(.0,1.,mix_time)-smoothstep(1.,2.,mix_time)
 var night=smoothstep(1.,2.,mix_time)
 for shader in [branches,mat,g.plaza.sky_material]:
  shader.set_shader_parameter("twilight",Vector2(amber,night))
 detail.light(Vector2(amber,night))
 var light=amber*.55+night
 glow_nodes.visible=light>.002
 light_shader.set_shader_parameter("brightness",light)
 if combat_sun and combat_sun.visible:
  combat_sun.light_color=Color("ffebcd").lerp(Color("ffbd85"),amber).lerp(Color("b9d6ff"),night)
  combat_sun.light_energy=1.23-.182*amber-.44*night
  combat_sun.rotation_degrees=Vector3(-39.+amber*22.,-49.-amber*85.-night*109.,0.)
  env.ambient_light_color=Color("7b9abd").lerp(Color("a9a8cb"),amber).lerp(Color("7a9ad1"),night)
  env.ambient_light_energy=.89-.31*amber-.43*night
