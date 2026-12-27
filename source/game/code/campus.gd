extends Node3D
const StreamingData=preload("res://code/webmaps.gd")

var env: Environment
var solar: DirectionalLight3D
var mat: ShaderMaterial
var sky_material: ShaderMaterial
var leaf_material: ShaderMaterial
var hfield: PackedFloat32Array
var lamps=[]
var day:=false
var effects:=true
var flash:=0.0
var flicker:=0.0
const XN=1536
const ZN=2304
const SCALE=12
const XMIN=-54.
const XMAX=54.
var zmin=-65.65
var zmax=78.6
var ground_obstacles=[]
var halos=[]
var amats=[]
var is_bridge=false
var is_stadium=false
var site=0
var reading
var arena_clock=[]
var last_score=""
var lightheads=[]
var board_masts=[]
var folder="res://art/"
var map_texture:Texture2D
var spawn=Vector2(0.,-22.)
func load_campus(index=0,shared=null):
 site=int(index)
 is_stadium=site==2
 is_bridge=site==1
 if site==4:
  folder="res://art/library/"
  reading=preload("res://code/reading.gd").new()
  spawn=Vector2(5.4,41.12)
  effects=false
 elif is_stadium:
  folder="res://art/stadium/"
  spawn=Vector2(-41.,23.)
  effects=false
  zmin=-93.;zmax=93.
 elif is_bridge:
  folder="res://art/bridge/"
  spawn=Vector2(0.,27.)
  effects=false
 map_texture=load(folder+"plan.png")
 env=shared
 hfield=FileAccess.get_file_as_bytes(StreamingData.path(folder+"ground.lsc")).decompress(XN*ZN*4,FileAccess.COMPRESSION_DEFLATE).to_float32_array()
 var t=Time.get_ticks_msec()
 var tex=load("res://art/cloud.png")
 sky_material=ShaderMaterial.new()
 sky_material.shader=preload("res://shaders/dusk.gdshader")
 sky_material.set_shader_parameter("pattern",tex)
 mat=ShaderMaterial.new()
 mat.shader=preload("res://shaders/bochuan.gdshader") if reading else preload("res://shaders/stadium.gdshader") if is_stadium else preload("res://shaders/bridge.gdshader") if is_bridge else preload("res://shaders/campus.gdshader")
 mat.set_shader_parameter("pattern",tex)
 mat.set_shader_parameter("light_map",load(folder+"light.png"))
 leaf_material=ShaderMaterial.new()
 leaf_material.shader=preload("res://shaders/leaves.gdshader")
 leaf_material.set_shader_parameter("sprig",load("res://art/sprig.png"))
 mat.set_shader_parameter("facades",load("res://art/reflect.png"))
 if reading:reading.material(self,tex)
 var file=FileAccess.open(StreamingData.path(folder+"quadrangle.lsc"),FileAccess.READ)
 var count=file.get_32()
 for i in count:
  var packed=file.get_32()
  var size=file.get_32()
  var block=file.get_buffer(packed).decompress(size,FileAccess.COMPRESSION_DEFLATE)
  var mode=block.decode_u32(0)
  var n=block.decode_u32(4)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=block.slice(8,8+n*12).to_vector3_array()
  arrays[Mesh.ARRAY_NORMAL]=block.slice(8+n*12,8+n*24).to_vector3_array()
  arrays[Mesh.ARRAY_CUSTOM0]=block.slice(8+n*24,8+n*28)
  if mode==1:arrays[Mesh.ARRAY_TEX_UV]=block.slice(8+n*28).to_vector2_array()
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  var ins=MeshInstance3D.new()
  ins.mesh=mesh
  ins.material_override=mat if mode==0 else leaf_material if mode==1 else reading.finish
  ins.layers=9 if reading and mode!=2 else 1
  if mode==2:ins.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if mode==1:ins.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(ins)
 file.close()
 print("Bochuan loaded in " if reading else "Stadium loaded in " if is_stadium else "Bridge loaded in " if is_bridge else "Plaza loaded in ",Time.get_ticks_msec()-t," ms. Groups: ",count)
 configure_light()

func configure_light():
 if env==null:
  var world=WorldEnvironment.new()
  add_child(world)
  env=Environment.new()
  world.environment=env
 env.background_mode=Environment.BG_SKY
 if not env.sky:env.sky=Sky.new()
 env.sky.radiance_size=Sky.RADIANCE_SIZE_128
 env.sky.sky_material=sky_material
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_sky_contribution=0.
 env.ambient_light_color=Color("7b9abd")
 env.ambient_light_energy=.31
 env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.tonemap_exposure=.95
 env.fog_enabled=true
 env.fog_light_color=Color("48687e")
 env.fog_light_energy=.78
 env.fog_sky_affect=.07
 env.fog_density=.0064
 env.fog_sun_scatter=.054
 env.adjustment_enabled=true
 env.adjustment_contrast=1.06
 env.adjustment_saturation=.97
 env.glow_enabled=true
 env.glow_intensity=.73
 env.glow_strength=.94
 env.glow_hdr_threshold=.87
 solar=DirectionalLight3D.new()
 add_child(solar)
 solar.light_color=Color("ffc697")
 solar.light_energy=.27
 solar.rotation_degrees=Vector3(-17,-124,0)
 solar.shadow_enabled=false
 solar.directional_shadow_max_distance=78
 solar.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 solar.shadow_opacity=.74
 solar.shadow_bias=.055
 solar.shadow_normal_bias=1.
 solar.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
 var g=load("res://art/halo.png")
 var gm=StandardMaterial3D.new()
 gm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 gm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 gm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 gm.albedo_texture=g
 gm.albedo_color=Color(1.0,.59,.27,.63)
 gm.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 for xyz in JSON.parse_string(FileAccess.get_file_as_string(folder+"lamps.json")):
  var p=Vector3(xyz[0],xyz[1],xyz[2])
  lamps.append(p)
  if p.y>6 and p.y<8 and p.z<-63:continue
  var flare=MeshInstance3D.new()
  var mesh=QuadMesh.new()
  mesh.size=Vector2.ONE*(10. if p.y>6 else 5.)
  mesh.material=gm
  flare.mesh=mesh
  flare.position=p+Vector3(0,.35 if p.y>10 else .08,.05)
  flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(flare)
  halos.append(flare)

func set_day(enable:bool):
 day=enable
 env.glow_strength=.94
 env.sky.sky_material=sky_material
 sky_material.set_shader_parameter("bridge",1. if is_bridge else .0)
 sky_material.set_shader_parameter("stadium",1. if is_stadium else .0)
 solar.shadow_enabled=enable
 mat.set_shader_parameter("daytime",1. if day else 0.)
 sky_material.set_shader_parameter("daytime",1. if day else 0.)
 mat.set_shader_parameter("wet",0. if day else 1.)
 solar.light_energy=1.38 if day else .27
 solar.rotation_degrees=Vector3(-42,34,0) if day else Vector3(-17,-124,0)
 env.ambient_light_energy=.89 if day else .31
 env.fog_density=.003 if day else .0064
 env.fog_light_color=Color("bddefa") if day else Color("48687e")
 if reading:reading.light(self)
 elif is_stadium:
  env.ambient_light_color=Color("abc4d9") if day else Color("8995bd")
  env.ambient_light_energy=.87 if day else .51
  env.fog_light_color=Color("a9d8ff") if day else Color("454c69")
  env.fog_density=.0031 if day else .0049
  env.fog_light_energy=.82 if day else .74
  solar.light_color=Color("fff1ce") if day else Color("b8daff")
  solar.light_energy=1.53 if day else 1.17
  solar.rotation_degrees=Vector3(-32.,38.,0.) if day else Vector3(-40,-151,0)
  solar.shadow_enabled=true
  solar.directional_shadow_max_distance=73.
  for b in lightheads:b.visible=not day
 elif is_bridge:
  env.ambient_light_color=Color("b5c4da")
  env.ambient_light_energy=.98 if day else .52
  solar.light_energy=1.47 if day else .89
  solar.light_color=Color("ffedcf") if day else Color("ffbc76")
  solar.rotation_degrees=Vector3(-41,29,0) if day else Vector3(-12,-168,0)
  env.fog_density=.0034 if day else .0093
  env.fog_light_color=Color("bcd7ee") if day else Color("cda990")
  env.fog_light_energy=.96 if day else .71
  solar.shadow_enabled=true
  solar.directional_shadow_max_distance=65.
 else:
  env.ambient_light_color=Color("7b9abd")
  env.fog_light_energy=.78
 for a in halos:a.visible=not day
func height(x:float,z:float)->float:
 var ix=clampi(roundi(x*SCALE)+XN/2,0,XN-1)
 var iz=clampi(roundi(z*SCALE)+ZN/2,0,ZN-1)
 return hfield[iz*XN+ix]

# Static and dynamic obstacle grids. Props are written into both sight and clearance.
const STEP=.50
var clear:PackedByteArray
var routes:AStarGrid2D
var fixed_terrain:PackedFloat32Array
var obstacles=[]
var station_nodes=[]
var signal_mats=[]
var signal_states=[0,0,0,0,0,0,0]
var beacon_end:MeshInstance3D
var signal_lamps=[]
var stage_stamp=""
var stage_busy=-1
func wire(n,lamp):
 var m=prop_material.duplicate()
 n.get_child(0).material_override=m
 signal_mats.append(m)
 signal_lamps.append(lamp)
func signal_mode(i,mode):
 if signal_states[i]==mode:return
 signal_states[i]=mode
 signal_mats[i].set_shader_parameter("signal_state",mode)
 signal_lamps[i].visible=mode>1
 signal_lamps[i].light_color=signal_color if mode<=2 else Color("39ffce")
 signal_lamps[i].light_energy=.52 if mode==3 else 1.65
func tune(calls:int,powered:bool,txing:bool,done:bool,story:bool):
 if is_bridge or is_stadium or reading:return
 for i in 3:
  signal_mode(i,(3 if i<calls else 2 if i==calls and powered and not txing and not done else 1) if story else 1)
 signal_mode(3,(3 if done else 4 if calls>0 else 1) if story else 1)
func live_wave(index:int,level:float):
 if stage_busy!=index:
  if stage_busy>=0:signal_mats[stage_busy].set_shader_parameter("activity",.0)
  stage_busy=index
 if index>=0:signal_mats[index].set_shader_parameter("activity",level)

var supplies=[]
var station_pos=[Vector2(-9.,-35.),Vector2(23.,14.),Vector2(-21.,46.)]
var supply_pos=[Vector2(9.,-46.),Vector2(-26.,-13.),Vector2(25.,-24.),Vector2(24.,35.),Vector2(-26.,-52.),Vector2(-13.,61.),Vector2(13.,63.),Vector2(-6.,64.)]
var cell_pos=Vector2(0.,-61.2)
var cell:Node3D
var exit_pos=Vector2(3.,63.)
var door_pos=Vector2(3.4,68.8)
var props:Node3D
var dressing=preload("res://code/props.gd").new()
var pickup_material:Material
var stage_lights=[]
var arrival:Node3D
var art
var prop_material
var signal_color=Color("ff772e")
var range_ring:Node3D

func world_point(v:Vector2,extra=0.0)->Vector3:
 return Vector3(v.x,height(v.x,v.y)+extra,v.y)
func available(a:Vector2)->bool:
 if a.x<XMIN or a.x>XMAX or a.y<zmin or a.y>zmax:return false
 return clear[(roundi(a.y*12)+1152)*1536+roundi(a.x*12)+768]==0
func blocked(x:float,z:float)->bool:
 if x<XMIN or x>XMAX or z<zmin or z>zmax:return true
 return clear[(roundi(z*12)+1152)*1536+roundi(x*12)+768]!=0
func safe_pos(v:Vector2,radius:int=18)->Vector2:
 if available(v):return v
 for i in range(1,radius+1):
  for j in 16:
   var q=v+Vector2.from_angle(j*TAU/16)*i*.45
   if available(q):return q
 return Vector2(0,-23)
func slide(p:Vector3,d:Vector3)->Vector3:
 var x=p.x
 var z=p.z
 var count=clampi(ceili(d.length()/.122),1,12)
 var dx=d.x/count
 var dz=d.z/count
 for i in count:
  if not blocked(x+dx,z+dz):
   x+=dx;z+=dz
  elif not blocked(x+dx,z):
   x+=dx
  elif not blocked(x,z+dz):
   z+=dz
  else:break
 return Vector3(x,height(x,z),z)

func grid_id(p:Vector2)->Vector2i:
 return Vector2i(roundi(p.x/STEP),roundi(p.y/STEP))
func closest_grid(p:Vector2)->Vector2i:
 var id=grid_id(p)
 if routes.is_in_boundsv(id) and not routes.is_point_solid(id):return id
 var best=Vector2i(0,-40)
 var bestd=INF
 for s in range(1,9):
  for x in range(id.x-s,id.x+s+1):
   for y in range(id.y-s,id.y+s+1):
    var g=Vector2i(x,y)
    if not routes.is_in_boundsv(g) or routes.is_point_solid(g):continue
    var d=p.distance_squared_to(Vector2(g)*STEP)
    if d<bestd:best=g;bestd=d
  if bestd<INF:return best
 return best
func route(a:Vector2,b:Vector2)->PackedVector2Array:
 return routes.get_point_path(closest_grid(a),closest_grid(b),false)
func traversable(a:Vector2,b:Vector2)->bool:
 var count=maxi(1,ceili(a.distance_to(b)*4.3))
 var dp=(b-a)/count
 for i in count:
  a+=dp
  if blocked(a.x,a.y):return false
 return true
func ray_depth(p:Vector3,dir:Vector3,limit:float,spacing=.11)->float:
 var t=.13
 var x=p.x
 var y=p.y
 var z=p.z
 while t<limit:
  x=p.x+dir.x*t
  z=p.z+dir.z*t
  y=p.y+dir.y*t
  if absf(x)>63.8 or absf(z)>95.8:return t
  if y>9. and dir.y>0.:return limit
  if y<hfield[(roundi(z*12)+1152)*1536+roundi(x*12)+768]:return t
  t+=spacing
 return limit
func clear_view(a:Vector3,b:Vector3)->bool:
 var diff=b-a
 var r=diff.length()
 return ray_depth(a,diff/maxf(.0001,r),r,.28)>=r

func add_obstacle(pt:Vector2,half:Vector2,h:float):
 var a=Vector2i((pt-half-Vector2(.32,.32))*12)+Vector2i(768,1152)
 var b=Vector2i((pt+half+Vector2(.32,.32))*12)+Vector2i(768,1152)
 var hh=h+height(pt.x,pt.y)
 for v in range(a.y,b.y+1):
  for u in range(a.x,b.x+1):
   var i=v*1536+u
   clear[i]=1
   if v>a.y+3 and v<b.y-3 and u>a.x+3 and u<b.x-3:
    hfield[i]=maxf(hfield[i],hh)
func make_prop(key:String,pt:Vector2,siz:Vector2,h,rot=0.,height_override=-200.)->Node3D:
 var o=Node3D.new()
 o.position=world_point(pt)
 if height_override>-190.:o.position.y=height_override
 o.rotation.y=rot
 props.add_child(o)
 art.instantiate(key,o,prop_material)
 if h>0:
  art.contact(o,Vector3(0,.033,0),siz*2.8+Vector2(.37,.36))
  add_obstacle(pt,siz,h)
 return o
func spill(p,col,r,energy=1.65):
 var n=OmniLight3D.new()
 n.position=p
 n.light_color=col;n.light_energy=energy;n.omni_range=r
 n.omni_attenuation=1.3
 n.distance_fade_enabled=true
 n.distance_fade_begin=26.
 n.distance_fade_length=12.
 props.add_child(n)
 stage_lights.append(n)
 return n
func setup_playfield(models):
 art=models
 fixed_terrain=hfield.duplicate()
 clear=FileAccess.get_file_as_bytes(StreamingData.path(folder+"clearance.lsc")).decompress(XN*ZN,FileAccess.COMPRESSION_DEFLATE)
 props=Node3D.new()
 add_child(props)
 prop_material=art.base_mat.duplicate()
 prop_material.set_shader_parameter("lamp",.13)
 if reading:
  reading.layout(self)
  return
 if is_stadium:
  setup_stadium()
  return
 if is_bridge:
  setup_bridge()
  return
 cell=make_prop("cell",cell_pos,Vector2.ZERO,.0)
 art.contact(cell,Vector3(0,.033,0),Vector2(1.33,.94))
 spill(cell.position+Vector3(0,.628,.2),signal_color,3.5)
 for pt in station_pos:
  var o=make_prop("radio",pt,Vector2(.412,.36),1.133)
  station_nodes.append(o)
  wire(o,spill(o.position+Vector3(0,1.51,.036),signal_color,4.7))
 for pt in supply_pos:
  var o=make_prop("supply0",pt,Vector2(.55,.31),.55)
  supplies.append(o)
 var bus=make_prop("shuttle",Vector2(5.,70.6),Vector2(4.18,1.256),2.818)
 spill(bus.position+Vector3(-1.6,1.9,-1.87),Color("45ffee"),5.5,2.05)
 spill(bus.position+Vector3(-5.,1.,0),Color("ffbc62"),6.2,2.47)
 arrival=make_prop("radio",exit_pos,Vector2(.412,.36),1.17)
 wire(arrival,spill(arrival.position+Vector3(0.,1.66,.0),Color("42ffd5"),4.3))
 make_prop("antenna",Vector2(.836,9.436),Vector2.ZERO,0.,0.,7.26)
 for pt in [Vector2(-6,-43),Vector2(-7.28,-43),Vector2(7,-11),Vector2(-24,2),Vector2(25,11),Vector2(23.7,11),Vector2(-17.7,43),Vector2(14.,60),Vector2(15.28,60),Vector2(-4.,67),Vector2(-5.27,67),Vector2(-28.,32),Vector2(8.,-46.3),Vector2(5.,74)]:
  make_prop("crate",pt,Vector2(.61,.4),.86)
 for pt in [Vector2(-8,-44),Vector2(5,-12),Vector2(-21.,4.),Vector2(-15.,50.),Vector2(12.,60.),Vector2(-2.,68.),Vector2(-23.,-24.),Vector2(29.,-30.),Vector2(37.,61.),Vector2(34.,61.),Vector2(-39.,66.),Vector2(-42.,66.)]:
  make_prop("barricade",pt,Vector2(1.08,.17),.954)
  make_prop("cone",pt+Vector2(.9,.78),Vector2.ZERO,0.)
 for i in 9:
  for j in [-1,1]:
   var pt=Vector2(31.*j,-10.+i*8.)
   make_prop("cone",pt,Vector2.ZERO,0.)
 dressing.build(self)
 build_routes()
 make_signal_ring()

func setup_stadium():
 cell=Node3D.new();props.add_child(cell)
 spill(Vector3.ZERO,signal_color,1.,.01)
 stage_lights[0].visible=false
 range_ring=Node3D.new();props.add_child(range_ring)
 supply_pos=[Vector2(-35.,25.),Vector2(36.,26.),Vector2(-35.,-26.),Vector2(33.,-27.),Vector2(-11.,-4.),Vector2(12.,4.),Vector2(0.,-73.),Vector2(0.,72.)]
 for pt in supply_pos:supplies.append(make_prop("supply0",pt,Vector2(.55,.31),.55))
 for k in [-1,1]:
  for j in [-1,1]:
   var fieldmast=Node3D.new()
   add_child(fieldmast)
   fieldmast.position=Vector3(k*55.,0.,j*62.)
   fieldmast.rotation.y=atan2(-55.*k,-62.*j)
   art.instantiate("flood",fieldmast,prop_material)
   lightheads.append(fieldmast)
   var f=MeshInstance3D.new()
   var halo=QuadMesh.new()
   var fm=StandardMaterial3D.new()
   fm.albedo_color=Color("c4e4ff")
   fm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   fm.albedo_texture=preload("res://art/halo.png")
   fm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   fm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
   fm.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
   fm.emission_enabled=true
   fm.emission=Color("bddfff")
   fm.emission_energy_multiplier=1.91
   fm.emission_texture=fm.albedo_texture
   halo.size=Vector2(31.,28.)
   halo.material=fm
   f.mesh=halo
   f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   f.position=Vector3(0,23.49,1.5)
   fieldmast.add_child(f)
   make_prop("barricade",Vector2(k*21.,j*26.),Vector2(1.08,.17),.94)
   make_prop("crate",Vector2(k*33.,j*26.),Vector2(.61,.4),.86)
   make_prop("crate",Vector2(k*14.,j*19.),Vector2(.61,.4),.86)
   make_prop("crate",Vector2(k*15.22,j*19.),Vector2(.61,.4),.86)
   make_prop("barricade",Vector2(k*14.,j*44.),Vector2(1.08,.17),.94)
   for n in 5:make_prop("cone",Vector2(k*36.,j*(12.+n*1.9)),Vector2.ZERO,.0)
  var board=make_prop("scoreboard",Vector2(0,k*94.5),Vector2.ZERO,0.,0. if k<0 else PI,0.)
  var score=Label3D.new()
  score.position=Vector3(.0,12.,.73)
  score.pixel_size=.022;score.font_size=88;score.outline_size=0
  score.modulate=Color("97ffdf");score.shaded=false
  score.font=preload("res://art/type/bold.otf")
  score.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  board.add_child(score);arena_clock.append(score)
  board_masts.append(board)
 show_score("WAVE 01")
 build_routes()
func show_score(mark):
 if last_score==mark:return
 last_score=mark
 for board in arena_clock:board.text=mark
func setup_bridge():
 # Broadcast station marks the centre but does not divide the two travel lanes.
 cell=Node3D.new();props.add_child(cell)
 spill(Vector3(.0,.0,.0),signal_color,1.,.01)
 stage_lights[0].visible=false
 range_ring=Node3D.new();props.add_child(range_ring)
 supply_pos=[Vector2(-4.5,24.),Vector2(4.1,-23.),Vector2(3.1,7.),Vector2(-3.3,-6.),Vector2(4.,37.),Vector2(-4.,-39.)]
 for pt in supply_pos:supplies.append(make_prop("supply0",pt,Vector2(.55,.31),.55))
 station_pos=[]
 for z in [18.,0.,-29.]:
  for x in [-4.7,4.7]:
   var pt=Vector2(x,z)
   station_pos.append(pt)
   var o=make_prop("radio",pt,Vector2(.43,.36),1.19)
   wire(o,spill(o.position+Vector3(.0,1.58,.0),signal_color,4.6))
 exit_pos=Vector2(.0,44.35)
 arrival=make_prop("radio",exit_pos,Vector2(.43,.36),1.19,PI)
 wire(arrival,spill(arrival.position+Vector3(0.,1.66,.0),Color("42ffd5"),4.3))
 beacon_end=MeshInstance3D.new()
 var bmat=StandardMaterial3D.new()
 bmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 bmat.albedo_texture=preload("res://art/halo.png")
 bmat.emission_enabled=true
 bmat.emission_texture=bmat.albedo_texture
 bmat.emission=Color("b3ffe0")
 bmat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 bmat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 bmat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 var lamp=QuadMesh.new()
 lamp.size=Vector2(6.,6.)
 beacon_end.material_override=bmat;beacon_end.mesh=lamp
 beacon_end.position=world_point(Vector2(.0,-52.),3.85)
 beacon_end.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(beacon_end)
 beacon_end.visible=false
 for pt in [Vector2(-4.4,-24.),Vector2(-3.14,-24.),Vector2(4.,24.),Vector2(5.25,24.),Vector2(1.5,-12.),Vector2(2.74,-12.),Vector2(-3.9,10.),Vector2(3.57,-38.),Vector2(-3.44,39.),Vector2(3.77,41.)]:
  make_prop("crate",pt,Vector2(.61,.4),.86)
 for pt in [Vector2(-2.,12.),Vector2(-4.03,12.),Vector2(3.46,-10.),Vector2(2.55,32.),Vector2(-2.17,-35.)]:
  make_prop("barricade",pt,Vector2(1.08,.17),.94)
  make_prop("cone",pt+Vector2(.94,.78),Vector2.ZERO,0.)
 for z in [-57.,51.74]:
  for i in 7:
   var pt=Vector2((i-3)*2.07+(1.75 if z>0 else .0),z)
   make_prop("barricade",pt,Vector2(1.08,.17),.91)
   if i%2==0:make_prop("cone",pt+Vector2(.3,-1. if z>0 else 1.),Vector2.ZERO,0.)
 dressing.build(self)
 build_routes()
func make_signal_ring():
 range_ring=Node3D.new()
 props.add_child(range_ring)
 var mesh=BoxMesh.new()
 mesh.size=Vector3(.063,.052,.83)
 var lightmat=StandardMaterial3D.new()
 lightmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 lightmat.albedo_color=Color("68ffe3")
 mesh.material=lightmat
 for i in 60:
  var angle=i*TAU/60.
  var n=MeshInstance3D.new()
  n.mesh=mesh
  var pt=exit_pos+Vector2.from_angle(angle)*13.
  n.position=world_point(pt,.046)
  n.rotation.y=-angle
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  range_ring.add_child(n)
 range_ring.visible=false
func reset_props(free:bool,cell_taken:bool):
 props.visible=not free
 live_wave(-1,0.)
 if is_bridge:
  beacon_end.visible=false
  for i in 7:
   signal_mode(i,1)
   signal_mats[i].set_shader_parameter("activity",.0)
 tune(0,true,false,false,true)
 cell.visible=not cell_taken
 stage_lights[0].visible=cell.visible and not is_bridge and not is_stadium and not reading
 range_ring.visible=false
 if free:
  hfield=fixed_terrain.duplicate()
  clear=FileAccess.get_file_as_bytes(StreamingData.path(folder+"clearance.lsc")).decompress(XN*ZN,FileAccess.COMPRESSION_DEFLATE)
 else:
  hfield=play_terrain.duplicate()
  clear=play_clear.duplicate()
 for idx in supplies.size():supply_available(idx,true)
func supply_available(i:int,enabled:bool):
 supplies[i].get_child(0).mesh=art.bank("supply0" if enabled else "supply1")["case"]
var play_terrain:PackedFloat32Array
var play_clear:PackedByteArray
func build_routes():
 play_terrain=hfield.duplicate()
 play_clear=clear.duplicate()
 routes=AStarGrid2D.new()
 var first=-187 if is_stadium else -132
 var last=188 if is_stadium else 158
 routes.region=Rect2i(-108,first,217,last-first)
 routes.cell_size=Vector2(STEP,STEP)
 routes.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 routes.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 routes.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 routes.update()
 for v in range(first,last):
  for u in range(-108,109):
   if blocked(u*STEP,v*STEP):routes.set_point_solid(Vector2i(u,v))
func lightning(d:float,delta:float):
 if is_bridge or is_stadium or reading:return
 if flash>0. or d>0.:
  flash=maxf(d,flash-3.55*delta)
  env.ambient_light_energy=.31+flash*1.51
  solar.light_energy=.27+flash*.83
  mat.set_shader_parameter("pulse",clampf(flash*.92,0.,1.))
