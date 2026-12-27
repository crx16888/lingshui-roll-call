extends RefCounted
const StreamingData=preload("res://code/webmaps.gd")
# Near-field geometry is attached once to the campus. Waterfowl are visible
# only on a tour, never targets. Parked bikes and cars use matching grid cells.
var material:ShaderMaterial
var flock:Node3D
var birds=[]
var clock=.0
var loaded=false
func load_objects(parent):
 material=ShaderMaterial.new()
 material.shader=preload("res://shaders/detail.gdshader")
 material.set_shader_parameter("lumen",load("res://art/lumen.png"))
 material.set_shader_parameter("depth_sun",StreamingData.shadows())
 flock=Node3D.new();flock.visible=false;parent.add_child(flock)
 var f=FileAccess.open(StreamingData.path("res://art/details.lsc"),FileAccess.READ)
 var shapes=[]
 var kinds=[]
 for j in f.get_32():
  kinds.append(f.get_32())
  var n=f.get_32()
  var packed=f.get_buffer(f.get_32()).decompress(n*20,FileAccess.COMPRESSION_DEFLATE)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=packed.slice(0,n*12).to_vector3_array()
  arrays[Mesh.ARRAY_CUSTOM0]=packed.slice(n*12,n*16)
  arrays[Mesh.ARRAY_CUSTOM1]=packed.slice(n*16)
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  shapes.append(mesh)
 var shadow_mat=StandardMaterial3D.new()
 shadow_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shadow_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 shadow_mat.albedo_texture=preload("res://art/contact.png")
 shadow_mat.albedo_color=Color(.008,.012,.024,.82)
 var footprint=PlaneMesh.new();footprint.material=shadow_mat
 footprint.size=Vector2.ONE
 var mirror_material=ShaderMaterial.new()
 mirror_material.shader=preload("res://shaders/waterbird.gdshader")
 var count=f.get_32()
 for j in count:
  var i=f.get_32()
  var p=f.get_buffer(60).to_vector3_array()
  var kind=kinds[i]
  var node=MeshInstance3D.new()
  node.mesh=shapes[i]
  node.material_override=material
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  node.visibility_range_end=177. if kind==1 else 60. if kind==2 else 127.
  node.visibility_range_end_margin=5.
  if kind==3:
   flock.add_child(node)
   node.position=p[0]
   var reflection=MeshInstance3D.new()
   reflection.mesh=shapes[i];reflection.material_override=mirror_material
   reflection.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   reflection.visibility_range_end=53.;reflection.extra_cull_margin=1.4
   node.add_child(reflection)
   var wake=MeshInstance3D.new()
   var m=ShaderMaterial.new()
   m.shader=preload("res://shaders/wake.gdshader")
   m.set_shader_parameter("phase",float(j)*1.904)
   var surf=PlaneMesh.new()
   var wide=3.6 if p[4].y>.44 else 2.19
   surf.size=Vector2(wide,wide*.78)
   surf.material=m;wake.mesh=surf
   wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   wake.position=Vector3(-.15*wide,.016,.0)
   node.add_child(wake)
   birds.append([node,p[0],m])
  else:
   node.transform=Transform3D(Basis(p[1],p[2],p[3]),p[0])
   parent.add_child(node)
   var shade=MeshInstance3D.new()
   shade.mesh=footprint
   shade.visibility_range_end=73.
   shade.scale=Vector3(p[4].x*1.4,1.,p[4].z*1.53)
   shade.position.y=.031
   shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   node.add_child(shade)
 for i in f.get_32():
  var idx=f.get_32()*2
  var encoded=f.get_32()
  parent.lanes.encode_u16(idx,maxi(parent.lanes.decode_u16(idx)&32767,encoded)|32768)
 f.close()
 loaded=true
 print("Detail meshes ",shapes.size()," placements ",count)
func water(g,dt):
 var near_lake=g.playmode=="sky" and g.camera.position.distance_squared_to(Vector3(-83.,5.86,-78.))<15200.
 if not near_lake:
  if flock.visible:flock.visible=false
  return
 clock+=dt
 flock.visible=true
 for i in birds.size():
  var p=birds[i]
  var phase=clock*.102-.562+i*.062
  var r=float(i)*1.913
  var drift=Vector3(9.9+6.14*cos(phase),.004+.011*sin(clock*2.27+r),1.15+4.83*sin(phase))
  var v=Vector3(-6.14*sin(phase),.0,4.83*cos(phase))
  p[0].position=p[1]+drift+Vector3(.23*sin(.358*clock+r),0.,.22*cos(.267*clock+r))
  p[0].rotation.y=atan2(-v.z,v.x)+.103*sin(r+clock*1.48)
func light(twilight):
 material.set_shader_parameter("twilight",twilight)
 for p in birds:p[2].set_shader_parameter("hour",twilight)

