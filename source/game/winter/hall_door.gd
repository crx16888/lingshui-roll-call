extends Node3D
# A pair of inward swinging oak doors. Once opened, the leaves rest against
# the jambs. Combat starts with both routes clear for the player and enemies.
const Builder=preload("res://winter/build.gd")
var leaves=[]
var phase=.0
var opening=false
func configure(x:float,night:bool):
 position=Vector3(x,0,-10.95)
 opening=night
 phase=1. if night else .0
 for k in [-1.,1.]:
  var leaf=Builder.new()
  add_child(leaf)
  leaves.append(leaf)
  leaf.position.x=k*.836;leaf.night=night
  var mid=-k*.417
  # A real opening behind the upper glazing keeps the desk lamp in view.
  for t in [-1.,1.]:
   leaf.box(Vector3(mid+t*.365,1.24,0),Vector3(.103,2.405,.069),"6e412c",false,0.,"wood")
   leaf.box(Vector3(mid,.714+t*.538,0),Vector3(.662,.163,.071),"814c2e",false,0.,"wood")
  leaf.box(Vector3(mid,2.385,0),Vector3(.727,.114,.075),"713e26",false,0.,"wood")
  leaf.box(Vector3(mid,.713,0),Vector3(.655,.972,.044),"8d5536",false,0.,"wood")
  leaf.box(Vector3(mid,.713,0),Vector3(.534,.795,.051),"713e26",false,0.,"wood")
  leaf.box(Vector3(mid,.083,0),Vector3(.71,.087,.068),"735f43",false,0.,"metal")
  leaf.box(Vector3(mid,1.824,0),Vector3(.644,1.046,.018),"72999642",false,0.,"glass")
  for j in range(2):
   leaf.box(Vector3(mid+(j-.5)*.223,1.838,0),Vector3(.026,1.051,.044),"75432b",false,0.,"wood")
   leaf.box(Vector3(mid,1.819+(j-.5)*.365,0),Vector3(.663,.023,.043),"74472d",false,0.,"wood")
  for j in range(3):
   leaf.cyl(Vector3(.0,.265+j*.964,.032),.022,.116,"a68053",false,"metal",10)
  for face in [-1.,1.]:
   leaf.box(Vector3(-k*.772,1.081,face*.037),Vector3(.068,.236,.022),"98683b",false,0.,"metal")
   leaf.rod(Vector3(-k*.772,1.109,face*.049),Vector3(-k*.772,1.109,face*.116),.018,"b68643","metal")
   leaf.rod(Vector3(-k*.772,1.109,face*.116),Vector3(-k*.625,1.109,face*.116),.018,"daaa5e","metal")
   leaf.ball(Vector3(-k*.772,1.012,face*.048),Vector3(.026,.034,.014),"29271e","metal")
  leaf.finish()
 _place()
 if night:set_process(false)
func _place():
 leaves[0].rotation.y=-lerpf(.02,1.694,smoothstep(.0,.91,phase))
 leaves[1].rotation.y=lerpf(.04,1.721,smoothstep(.066,1.,phase))
func _process(delta):
 var camera=get_viewport().get_camera_3d()
 if camera==null or leaves.is_empty() or not is_visible_in_tree():return
 var offset=camera.global_position-global_position
 if not opening:
  if absf(offset.x)>1.315 or absf(offset.z)>2.841 or absf(offset.y)>4.12:return
  opening=true
  var chapter=get_parent().get_parent()
  if chapter!=null and chapter.has_method("fx"):chapter.fx("clack",-19.)
 # Direct-arrival accessibility mode may place the player right on the sill.
 # Keep the opening clear even when a frame advances by more than a step.
 var clearance=1.-smoothstep(.36,1.62,absf(offset.z))
 phase=maxf(clearance,move_toward(phase,1.,delta*2.74))
 _place()
 if phase>=1.:set_process(false)
