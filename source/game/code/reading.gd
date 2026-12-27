extends RefCounted
# One room, one reflection pass. Exterior uses the waterline and interior
# uses the polished stone floor. The reflecting faces are invisible to that
# camera. Lighting, time of day and the entrance remain shared with the scene.
var finish:ShaderMaterial
var view:SubViewport
var lens:Camera3D
var ambient=[]
var plane=-100.
var sizes=[Vector2i(512,288),Vector2i(832,468),Vector2i(1152,648)]
func material(c,pattern):
 finish=ShaderMaterial.new()
 finish.shader=preload("res://shaders/reflector.gdshader")
 finish.set_shader_parameter("pattern",pattern)
 finish.set_shader_parameter("light_map",load(c.folder+"light.png"))
 if DisplayServer.get_name()=="headless":return
 view=SubViewport.new()
 view.size=sizes[1]
 view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 view.render_target_clear_mode=SubViewport.CLEAR_MODE_ALWAYS
 view.handle_input_locally=false
 view.disable_3d=false
 c.add_child(view)
 lens=Camera3D.new()
 lens.cull_mask=8
 lens.near=.055;lens.far=216.
 view.add_child(lens)
 lens.current=true
 finish.set_shader_parameter("image",view.get_texture())
func frame(c,g):
 if not view:return
 var pos=g.camera.global_position
 var level=4.879 if pos.z<1.3 and pos.y>4.94 else -.056
 if plane!=level:
  plane=level
  c.mat.set_shader_parameter("mirror_y",plane)
  finish.set_shader_parameter("mirror_y",plane)
 var facing=-g.camera.global_basis.z
 if (level<.0 and pos.z<12. and facing.z<-.06) or facing.y>.86:return
 var q=clampi(g.options.quality,0,2)
 if view.size!=sizes[q]:view.size=sizes[q]
 lens.fov=g.camera.fov
 pos.y=2.*plane-pos.y
 var b=g.camera.global_basis
 b.x.y=-b.x.y;b.y=-b.y;b.y.y=-b.y.y;b.z.y=-b.z.y
 lens.global_transform=Transform3D(b,pos)
 view.render_target_update_mode=SubViewport.UPDATE_ONCE
func layout(c):
 c.cell=Node3D.new();c.props.add_child(c.cell)
 c.spill(Vector3.ZERO,c.signal_color,1.,.01)
 c.stage_lights[0].visible=false
 c.range_ring=Node3D.new();c.props.add_child(c.range_ring)
 c.supply_pos=[Vector2(-7.9,-25.),Vector2(8.2,-12.8),Vector2(-17.,12.),Vector2(18.9,24.),Vector2(-21.,34.6)]
 for pt in c.supply_pos:c.supplies.append(c.make_prop("supply0",pt,Vector2(.53,.3),.55))
 for x in [-1.,1.]:
  c.make_prop("crate",Vector2(x*12.8,16.1),Vector2(.65,.4),.86)
  c.make_prop("barricade",Vector2(x*23.2,20.2),Vector2(1.08,.17),.94)
  c.make_prop("cone",Vector2(x*22.13,21.3),Vector2.ZERO,.0)
  c.make_prop("crate",Vector2(x*6.1,-27.),Vector2(.64,.4),.86)
  for z in [-9.7,-25.51]:
   var n=OmniLight3D.new()
   n.position=Vector3(x*5.8,7.86,z)
   n.light_color=Color("ffbd7f")
   n.omni_range=7.9
   n.omni_attenuation=1.28
   n.light_energy=1.64
   c.add_child(n)
   ambient.append(n)
 for o in c.props.find_children("*","MeshInstance3D",true,false):
  if o.mesh is ArrayMesh:o.layers=9
 c.build_routes()
func light(c):
 var day=c.day
 finish.set_shader_parameter("daytime",1. if day else 0.)
 c.env.ambient_light_color=Color("acc5df") if day else Color("9cb1d8")
 c.env.ambient_light_energy=.71 if day else .329
 c.env.fog_light_color=Color("a6d3f5") if day else Color("354966")
 c.env.fog_density=.00164 if day else .00356
 c.env.glow_strength=.41
 c.env.fog_light_energy=.91 if day else .58
 c.solar.light_color=Color("ffe5c3") if day else Color("a8caff")
 c.solar.light_energy=.95 if day else .495
 c.solar.rotation_degrees=Vector3(-35.,27.,0.) if day else Vector3(-31.,-147.,0.)
 c.solar.shadow_enabled=true
 c.solar.directional_shadow_max_distance=71.
 for n in ambient:n.light_energy=.39 if day else 1.24
func spawn_at(c,g):
 var choices=[Vector2(7.7,-29.),Vector2(-7.8,-29.),Vector2(1.,-17.9),Vector2(-8.14,-11.6),Vector2(7.47,-15.5),Vector2(.0,3.8),Vector2(-3.,16.8),Vector2(-25.4,9.4),Vector2(24.7,11.7),Vector2(-20.1,27.9),Vector2(26.,29.7),Vector2(18.,37.5),Vector2(-24.78,38.7)]
 var here=Vector2(g.position3.x,g.position3.z)
 var best=Vector2(.0,-19.)
 var points=-INF
 var forward=Vector2(-sin(g.yaw),-cos(g.yaw))
 for candidate in choices:
  var p=candidate+Vector2(randf_range(-1.,1.),randf_range(-1.,1.))
  if not c.available(p) or c.routes.is_point_solid(c.grid_id(p)):continue
  var d=p.distance_to(here)
  if d<11.8:continue
  var penalty=.95 if forward.dot(here.direction_to(p))>.35 and c.clear_view(g.camera.position,c.world_point(p,1.3)) else .0
  for a in g.foes:
   if not a.down and Vector2(a.position.x,a.position.z).distance_to(p)<2.12:penalty+=1.21
  var merit=randf()-.032*absf(d-21.3)-penalty
  if merit>points:best=p;points=merit
 return best
