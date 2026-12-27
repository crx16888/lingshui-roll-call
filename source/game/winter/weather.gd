extends RefCounted
var mat:ShaderMaterial
var env:Environment
var sun:DirectionalLight3D
var t=0.
var next=0.
var marks=[]
var marks_age=[]
var cursor=0
var wet=0
var step_at=Vector3.ZERO
var indoor=false
var breath=.0
var fade=.0
func mount(b,cam,quality,level):
 var n=b.night
 b.day=not n
 env=Environment.new()
 b.env=env
 cam.environment=env
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sm=ShaderMaterial.new()
 sm.shader=preload("res://winter/skyline.gdshader")
 sm.set_shader_parameter("midnight",n)
 sm.set_shader_parameter("cloud",preload("res://art/cloud.png"))
 env.sky.sky_material=sm
 env.sky.radiance_size=Sky.RADIANCE_SIZE_64
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
 env.ambient_light_sky_contribution=0.
 env.ambient_light_color=Color("a2bfdf" if n else "bfd2ec")
 env.ambient_light_energy=.43 if n else .83
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.tonemap_exposure=1.05
 env.fog_enabled=true
 env.fog_density=(.018 if level==3 else .0092) if n else (.011 if level==3 else .0065)
 env.fog_light_color=Color("536f90" if n else "d3d5db")
 env.fog_light_energy=.61 if n else .88
 env.fog_sky_affect=.027
 env.fog_sun_scatter=.03
 env.adjustment_enabled=true;env.adjustment_saturation=1.065
 env.adjustment_contrast=1.033
 env.glow_enabled=quality>=1;env.glow_intensity=.63;env.glow_strength=.75;env.glow_hdr_threshold=1.24
 sun=DirectionalLight3D.new()
 b.add_child(sun)
 sun.rotation_degrees=Vector3(-27.,-28.,0.)
 sun.light_color=Color("91bdff" if n else "ffd39d")
 sun.light_energy=.43 if n else 1.21
 sun.shadow_enabled=quality>0
 sun.shadow_opacity=.84;sun.shadow_bias=.035;sun.shadow_normal_bias=.92
 sun.directional_shadow_max_distance=51.
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
 var snow=MultiMesh.new()
 snow.transform_format=MultiMesh.TRANSFORM_3D
 snow.use_custom_data=true
 snow.mesh=QuadMesh.new()
 snow.instance_count=[1200,3400,5200][quality]
 var r=RandomNumberGenerator.new();r.seed=12983
 for i in snow.instance_count:
  snow.set_instance_custom_data(i,Color(r.randf(),r.randf(),r.randf(),r.randf()))
 var flakes=MultiMeshInstance3D.new()
 flakes.multimesh=snow
 flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 flakes.custom_aabb=AABB(Vector3(-450,-2,-120),Vector3(650,22,500))
 mat=ShaderMaterial.new()
 mat.shader=preload("res://winter/flurry.gdshader")
 var arr=PackedVector4Array()
 for q in b.indoor_rects:
  if arr.size()>=12:break
  arr.append(Vector4(q.get_center().x,q.get_center().y,q.size.x*.5,q.size.y*.5))
 mat.set_shader_parameter("covers",arr.size());arr.resize(12)
 mat.set_shader_parameter("roof",arr)
 flakes.material_override=mat;b.add_child(flakes)
 var sole=PlaneMesh.new();sole.size=Vector2(.106,.267)
 var ink=StandardMaterial3D.new()
 ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 ink.roughness=.27;ink.albedo_color=Color(.08,.165,.236,.4);ink.albedo_texture=preload("res://art/contact.png")
 sole.material=ink
 for i in 32:
  var foot=MeshInstance3D.new()
  foot.visible=false;foot.mesh=sole;foot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  b.add_child(foot);marks.append(foot);marks_age.append(0.)
func tick(b,at,dt):
 t+=dt;mat.set_shader_parameter("clock",t);mat.set_shader_parameter("foot",at)
 var in_now=b.inside(at)
 if not in_now:wet=5
 indoor=in_now
 fade=move_toward(fade,0. if indoor else 1.,dt*1.46)
 var d=step_at.distance_to(at)
 if d>.78:
  if d<2. and wet>0:
   var angle=atan2((at.x-step_at.x),(at.z-step_at.z))
   var f=marks[cursor];f.visible=true
   f.position=at+Vector3(.118 if cursor%2==0 else -.118,.013,0).rotated(Vector3.UP,angle)
   f.rotation.y=angle+(.103 if cursor%2 else -.103)
   marks_age[cursor]=8. if in_now else 18.;cursor=(cursor+1)%32
   if in_now:wet-=1
  step_at=at
 for j in 32:
  if marks_age[j]>0:
   marks_age[j]-=dt
   if marks_age[j]<=0.:marks[j].visible=false
 breath=pow(maxf(.0,sin(t*1.73)),4.)*fade
