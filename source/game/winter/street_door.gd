extends Node3D
# Sliding glass fronts; threshold sound is managed by the chapter script.
var phase=0.
var panels=[]
func _slab(root,at,size,hex):
 var element=MeshInstance3D.new()
 var geom=BoxMesh.new()
 geom.size=size
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(hex)
 if hex.length()>6:
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  element.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mat.metallic=.21;mat.roughness=.19
 geom.material=mat;element.mesh=geom
 root.add_child(element);element.position=at
func configure(at):
 position=at
 for side in [-1,1]:
  var panel=Node3D.new();add_child(panel);panels.append(panel)
  panel.position.x=side*.567
  for i in [-1,1]:
   _slab(panel,Vector3(.528*i,1.27,0),Vector3(.067,2.5,.081),"394956")
   _slab(panel,Vector3(0,1.27+1.18*i,0),Vector3(1.1,.097,.079),"394956")
  _slab(panel,Vector3(0,1.27,0),Vector3(1,2.3,.018),"9ec7dd35")
  _slab(panel,Vector3(0,1.08,0),Vector3(1.02,.12,.057),"ae472f")
  _slab(panel,Vector3(-side*.407,1.18,.046),Vector3(.044,.62,.121),"d5a364")
func _process(dt):
 var eye=get_viewport().get_camera_3d()
 if eye==null or panels.is_empty():return
 var eye_to_door=eye.global_position-global_position
 var want=1. if absf(eye_to_door.z)<3.8 and absf(eye_to_door.x)<2.16 and absf(eye_to_door.y)<4.1 else 0.
 if phase==want:return
 phase=move_toward(phase,want,dt*(3.6 if want>phase else 1.8))
 var dist=.567+1.112*smoothstep(0.,1.,phase)
 panels[0].position.x=-dist
 panels[1].position.x=dist
