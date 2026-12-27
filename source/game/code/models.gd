extends RefCounted
# Packed model dictionary. Mesh resources are shared by all actors.
var library={}
var base_mat:ShaderMaterial
func _init():
 base_mat=ShaderMaterial.new()
 base_mat.shader=preload("res://shaders/physical.gdshader")
 base_mat.set_shader_parameter("pattern",preload("res://art/cloud.png"))
func bank(key:String):
 if library.has(key):return library[key]
 var file=FileAccess.open("res://art/"+key+".lsc",FileAccess.READ)
 var size=file.get_32()
 var block=file.get_buffer(file.get_length()-4).decompress(size,FileAccess.COMPRESSION_DEFLATE)
 file.close()
 var i=4
 var meshes={}
 for z in block.decode_u32(0):
  var length=block.decode_u32(i)
  var name=block.slice(i+4,i+4+length).get_string_from_utf8()
  i+=4+length
  var n=block.decode_u32(i)
  i+=4
  var ar=[]
  ar.resize(Mesh.ARRAY_MAX)
  ar[Mesh.ARRAY_VERTEX]=block.slice(i,i+n*12).to_vector3_array()
  ar[Mesh.ARRAY_NORMAL]=block.slice(i+n*12,i+n*24).to_vector3_array()
  ar[Mesh.ARRAY_CUSTOM0]=block.slice(i+n*24,i+n*28)
  i+=n*28
  var geo=ArrayMesh.new()
  geo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
  meshes[name]=geo
 library[key]=meshes
 return meshes
func instantiate(key:String,root:Node3D,material:Material)->Dictionary:
 var dic={}
 var meshes=bank(key)
 for k in meshes:
  var n=MeshInstance3D.new()
  n.name=k
  n.mesh=meshes[k]
  n.material_override=material
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(n)
  dic[k]=n
 if key=="shuttle":
  for sign in [["凌 水　 /　 末 班 车",2.369,.00334,Color("ffbc64")],["LS · 1847",1.231,.00194,Color("e4ece3")]]:
   var n=Label3D.new()
   n.font=vehicle_font()
   n.font_size=42;n.pixel_size=sign[2]
   n.outline_size=0;n.modulate=sign[3]
   n.text=sign[0];n.shaded=false
   n.position=Vector3(4.31,sign[1],.0)
   n.rotation.y=PI*.5
   n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   root.add_child(n)
 return dic
func vehicle_font():
 return preload("res://art/type/bold.otf")
func contact(parent:Node3D,p:Vector3,size:Vector2,opacity=.68):
 var n=MeshInstance3D.new()
 var geo=PlaneMesh.new()
 geo.size=size
 var m=StandardMaterial3D.new()
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color=Color(.008,.012,.021,opacity)
 m.albedo_texture=preload("res://art/contact.png")
 geo.material=m
 n.position=p
 n.mesh=geo
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n
