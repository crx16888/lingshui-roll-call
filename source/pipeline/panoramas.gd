extends SceneTree
# Render the actual game geometry into eight overlapping perspectives. One
# offscreen shader combines them into a partial equirectangular viewer texture. The live
# project and the player's profile are never modified by this export.
class PhotoSession extends "res://code/game.gd":
 func _ready():
  auto_test=true
  options.quality=2
  build_game()
  sound.mute=true
  home()
 func _process(_dt):pass
 func _input(_event):pass
var stage:SubViewport
var g
var directory:String
var archive=[]
var facesize=1760
var target=6144
func _initialize():
 call_deferred("capture")
func capture():
 directory=OS.get_environment("W").path_join("panoramas")
 if OS.get_environment("W").is_empty():quit(2);return
 DirAccess.make_dir_recursive_absolute(directory)
 stage=SubViewport.new();stage.size=Vector2i(facesize,facesize)
 stage.own_world_3d=true;stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(stage)
 g=PhotoSession.new()
 stage.add_child(g)
 await process_frame
 var places=[
  ["plaza",0,Vector2(.0,-25.8),.0,false,1.67],
  ["bridge",1,Vector2(-1.6,30.5),-.039,false,1.68],
  ["stadium",2,Vector2(-12.,4.5),-PI*.5,false,1.68],
  ["books",4,Vector2(.0,-13.5),-.037,false,1.64],
  ["pool",4,Vector2(4.32,41.1),.279,false,1.64],
  ["lingxi",3,Vector2(-617.,-226.),1.334,0,1.65],
  ["graduate",3,Vector2(549.,-492.),-.28,0,1.65],
  ["museum",3,Vector2(416.,191.),-1.603,1,1.65],
  ["lake",3,Vector2(-67.5,-71.),.86,1,1.65],
  ["ginkgo",3,Vector2(-101.,124.),-.079,1,1.67],
  ["sky",3,Vector2(-2.,17.),.85,2,82.],
 ]
 var stills_only=OS.get_cmdline_user_args().has("--pictures")
 for event in places:
  if stills_only:break
  var label=event[0]
  g.home()
  if event[1]==3:
   g.begin("sky")
   while g.state=="loading":await process_frame
   g.overview.set_hour(g,event[4])
   g.overview.detail.clock=.0
   g.camera.near=.03;g.camera.far=3900.
   g.camera.position=g.overview.world_point(event[2],event[5]) if label!="sky" else Vector3(event[2].x,event[5],event[2].y)
   g.overview.detail.water(g,.022)
  else:
   g.begin("photo",false,event[1])
   g.world.set_day(event[4])
   g.camera.position=g.world.world_point(event[2],event[5])
  g.gun.visible=false;g.free_hide=true
  g.camera.fov=100.
  g.camera.keep_aspect=Camera3D.KEEP_HEIGHT
  stage.scaling_3d_scale=1.
  stage.size=Vector2i(facesize,facesize)
  stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  if event[1]==4:g.world.reading.sizes[2]=stage.size
  var material=ShaderMaterial.new()
  var shader=Shader.new()
  var top="shader_type canvas_item;\nrender_mode unshaded;\n"
  var sampler=""
  for j in 8:
   top+="uniform sampler2D face%d : filter_linear, repeat_disable;\n"%j
   sampler+="if(i==%d) c=texture(face%d,q).rgb;\n"%[j,j]
  shader.code=top+"""
void fragment(){
 float heading=(UV.x-.5)*8.;
 float region=floor(heading+.5);
 int i=int(mod(region+8.,8.));
 float theta=(heading-region)*PI*.25;
 float lat=(UV.y-.5)*PI*.5;
 vec2 q=.5+.5*vec2(tan(theta),tan(lat)/cos(theta))/tan(radians(50.));
 vec3 c=vec3(0.);
 """+sampler+"""
 COLOR=vec4(c,1.);
}"""
  material.shader=shader
  for j in 8:
   g.camera.rotation=Vector3(0,event[3]-j*PI*.25,0)
   for a in 6:
    if event[1]==4:g.world.reading.frame(g.world,g)
    await process_frame
   await RenderingServer.frame_post_draw
   var face=stage.get_texture().get_image()
   face.convert(Image.FORMAT_RGB8)
   material.set_shader_parameter("face%d"%j,ImageTexture.create_from_image(face))
  stage.render_target_update_mode=SubViewport.UPDATE_DISABLED
  var result=SubViewport.new()
  result.size=Vector2i(target,target/4)
  result.disable_3d=true
  result.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  var quad=ColorRect.new()
  quad.size=result.size;quad.material=material
  result.add_child(quad);root.add_child(result)
  for a in 3:await process_frame
  await RenderingServer.frame_post_draw
  var output=result.get_texture().get_image()
  output.convert(Image.FORMAT_RGB8)
  var ok=output.save_webp(directory.path_join(label+".webp"),false,.878)
  if ok!=OK:
   push_error("Cannot write panorama "+label);quit(3);return
  print("PANORAMA ",label," ",output.get_size()," status=",ok)
  archive.append(label)
  result.queue_free()
  await process_frame
 # Frame still comparisons with the same playable scenes.
 stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 stage.size=Vector2i(1920,1080)
 var picks=[
  ["main",3,Vector3(261.87,6.2,305.5),Vector3(261.6,11.5,253.5),49.,0],
  ["reading",4,Vector3(-10.1,1.19,39.1),Vector3(-.5,4.3,-2.),61.,false],
  ["seats",3,Vector3(438.,2.8,480.),Vector3(560.,14.,477.),25.,0],
  ["lane",3,Vector3(-99.1,17.32,115.),Vector3(-94.12,17.14,160.),64.,0],
  ["shore",3,Vector3(-67.5,7.48,-71.),Vector3(-166.,11.6,-148.),29.,0],
  ["city",3,Vector3(654.,146.,677.),Vector3(36.,67.,52.),53.,2],
 ]
 for shot in picks:
  g.home()
  if shot[1]==3:
   g.begin("sky")
   while g.state=="loading":await process_frame
   g.overview.set_hour(g,shot[5])
   g.overview.detail.clock=.0
   g.camera.near=.04;g.camera.far=4300.
  else:
   g.begin("photo",false,shot[1])
   g.world.set_day(shot[5])
   if shot[1]==4:g.world.reading.sizes[2]=Vector2i(1536,864)
  g.camera.position=shot[2]
  if shot[1]==3:g.overview.detail.water(g,.04)
  g.camera.look_at(shot[3])
  g.camera.fov=shot[4];g.gun.visible=false
  stage.scaling_3d_scale=1.
  for i in 10:
   if shot[1]==4:g.world.reading.frame(g.world,g)
   await process_frame
  await RenderingServer.frame_post_draw
  var img=stage.get_texture().get_image()
  if img.save_jpg(directory.path_join("compare-"+shot[0]+".jpg"),.95)!=OK:
   push_error("Cannot write comparison "+shot[0]);quit(3);return
  print("REFERENCE ",shot[0])
 for loop in g.sound.loops.values():loop.stop()
 await create_timer(.25).timeout
 print("COMPLETE ",archive.size()," panoramas and ",picks.size()," reference frames")
 quit()
