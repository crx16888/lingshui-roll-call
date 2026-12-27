extends Node3D
# First-person winter props. Mesh source images and text stay parented to the
# moving object, so every interaction remains a perspective shot in the world.
const ITEMS=["pancake","coffee","card","recorder","ticket","print","orange"]
const DURATIONS={"pancake":1.16,"coffee":1.385,"card":.719,"recorder":.581,"ticket":1.175,"print":1.767,"orange":1.071}
const SIZE=.46
var item=""
var parts={}
var active=[]
var mat:ShaderMaterial
var time=.0
var elapsed=4.
var stride=.0
var settling=0.
var reversed=false
var chewed=false
var sips=0
var twist=0.
var toggled=false
var using=false
var dialogue=false
var framing=.0
var action_time=.0
var bob=.0
var vapour:ShaderMaterial
var camera:Camera3D

func setup(models):
 if not parts.is_empty():return
 camera=get_parent() as Camera3D
 scale=Vector3.ONE*SIZE
 mat=ShaderMaterial.new()
 mat.shader=preload("res://winter/held.gdshader")
 mat.set_shader_parameter("weave",preload("res://art/cloud.png"))
 parts=models.instantiate("held_items",self,mat)
 for obj in parts.values():
  obj.visible=false
  obj.layers=2
 _print_labels()
 _photo()
 _brew()
 _steam()
 visible=false

func _steam():
 var shader=Shader.new()
 shader.code="""shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
uniform float fade = 1.;
void fragment(){
 float h=1.-UV.y;
 float w=.11+.08*h;
 float a=0.;
 for(int i=0;i<3;i++){
  float id=float(i);
  float p=h*10.83-TIME*4.3+id*3.871;
  float x=(.46+.15*(id-1.)+.071*sin(p*.74)+.031*cos(p*1.7)+.061*h);
  float l=1.-smoothstep(.0,w,abs(UV.x-x));
  a+=l*(.085+.079*sin(p*.72));
 }
 ALPHA=min(.234,a)*smoothstep(.0,.15,h)*(1.-smoothstep(.12,1.,h))*fade;
 ALBEDO=vec3(.88,.825,.74);
}"""
 vapour=ShaderMaterial.new()
 vapour.shader=shader
 for k in ["coffee","sleeve"]:
  var q=QuadMesh.new()
  q.size=Vector2(.145,.18)
  q.material=vapour
  var cloud=MeshInstance3D.new()
  cloud.mesh=q
  cloud.position=Vector3(.0,.164 if k=="coffee" else .189,.0)
  cloud.layers=2;cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  parts[k].add_child(cloud)


func _words(k,s,x,y,z,h,col,tilt=0.,back=false):
 var n=Label3D.new()
 n.font=preload("res://art/type/bold.otf")
 n.font_size=50
 n.pixel_size=h/50.
 n.text=s;n.position=Vector3(x,y,z)
 n.rotation=Vector3(PI if back else 0.,0.,tilt)
 n.modulate=Color(col)
 n.shaded=false
 n.double_sided=false
 n.outline_size=0
 n.layers=2
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.render_priority=3
 parts[k].add_child(n)

func _print_labels():
 _words("sleeve","早安",-.029,-.022,.0312,.014,"fcecc9",.047)
 _words("sleeve","大　工",-.029,-.039,.0312,.0072,"ffe3a7",-.046)
 _words("coffee","伯川",0,-.006,.042,.011,"f4d282")
 _words("coffee","B 07",0,-.019,.0416,.0075,"e7bc64")
 _words("card","罗尔定理",-.032,.038,.0016,.0131,"213d45",-.03)
 _words("card","07",.051,.052,.0013,.0064,"fff2cb")
 _words("card","在闭区间 [ a, b ] 连续",-.009,.017,.0015,.0093,"384e5e",.011)
 _words("card","在开区间 ( a, b ) 可导",-.009,.005,.0015,.0093,"384e5e",.009)
 _words("card","两端的函数值 …",-.025,-.018,.0015,.0097,"b03323",.036)
 _words("card","背会了再翻面",-.029,-.042,.0013,.007,"51626a",-.027)
 _words("card","f (a) = f (b)",-.009,-.037,-.0017,.016,"b53d2b",-.014,true)
 _words("card","两端的函数值相等",-.011,-.018,-.0017,.0096,"293c47",-.021,true)
 _words("card","存在内点使导数为 0",-.008,.035,-.0017,.0085,"384f5c",.018,true)
 _words("ticket","中心食堂",0,.0614,.0011,.0127,"203436")
 _words("ticket","取餐凭条     /     窗口 03",0,.047,.0011,.0058,"394753")
 _words("ticket","27",-.008,.0109,.0012,.035,"9c3724")
 _words("ticket","06:43     杂粮煎饼",0,-.027,.0013,.0074,"283635")
 _words("ticket","考 完 见",0,-.041,.0013,.007,"35494c")
 _words("ticket","1847  2703",0,-.07,.0011,.0055,"232f32")
 _words("recorder","01   00:05",0.,.031,.0248,.0055,"cef5d0")
 _words("recorder","REC",-.014,.040,.023,.0045,"e8ae8a")
 _words("print","明年秋天，再拍一次。",-.017,-.049,.00174,.0086,"5e493d",.024)

func _photo():
 if DisplayServer.get_name()=="headless":return
 var path="res://winter/street_autumn.webp"
 var tex:Texture2D
 if ResourceLoader.exists(path):
  tex=load(path)
 else:
  var src=Image.load_from_file(path)
  if not src or src.is_empty():return
  tex=ImageTexture.create_from_image(src)
 var insert=QuadMesh.new()
 insert.size=Vector2(.155,.0872)
 var coating=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""shader_type spatial;
render_mode unshaded, fog_disabled;
uniform sampler2D picture : source_color,filter_linear_mipmap;
void fragment(){
 vec3 rgb=texture(picture,UV).rgb;
 float l=dot(rgb,vec3(.2126,.7152,.0722));
 float silver=pow(max(l,.0),.81);
 vec3 c=mix(vec3(silver)*vec3(1.035,.98,.90),rgb,.246);
 c+=vec3(.069,.069,.057)*(1.-dot(NORMAL,VIEW));
 ALBEDO=.91*c+vec3(.034,.032,.03);
}"""
 coating.shader=shader;coating.set_shader_parameter("picture",tex)
 insert.material=coating
 var node=MeshInstance3D.new()
 node.mesh=insert;node.position=Vector3(0,.007,.00156)
 node.layers=2
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parts["print"].add_child(node)

func show_item(key:String):
 if key==item:return
 for obj in active:obj.visible=false
 active.clear();item=key if key in ITEMS else ""
 visible=not item.is_empty()
 chewed=false;reversed=false;sips=0;twist=0.;using=false;elapsed=4.;settling=.0
 if not visible:return
 var grip="paper_grip" if item in ["card","print"] else item+"_grip"
 var nodes=[item,grip]
 match item:
  "pancake":nodes.append("sleeve")
  "coffee":nodes.append("milk")
  "recorder":nodes.append_array(["recorder_thumb","led"])
 for k in nodes:
  var obj=parts[k]
  obj.transform=Transform3D.IDENTITY
  obj.visible=true;active.append(obj)
 tick(0.,0.)

func use():
 if not visible or using:return
 using=true;elapsed=.0;action_time=DURATIONS[item];toggled=false

func tick(dt:float,speed:float):
 if not visible or item=="":return
 time+=dt;elapsed+=dt
 settling=minf(1.,settling+dt*3.8)
 var cam_fov=68.
 if camera:cam_fov=camera.fov
 bob=lerpf(bob,clampf(speed/4.,0.,1.),1.-exp(-dt*10.))
 stride+=dt*(2.8+minf(speed,6.)*1.96)
 var t=clampf(elapsed/maxf(.001,action_time),0.,1.)
 var weight=smoothstep(.0,.34,t)*(1.-smoothstep(.57,1.,t)) if using else .0
 var pulse=sin(PI*t) if using else .0
 var rise=1.-smoothstep(.0,1.,settling)
 var pos=Vector3(.145,-.137,-.345)
 var orient=Vector3(-.08,-.226,.145)
 var yaw_twist=0.
 if item in ["coffee","pancake"]:vapour.set_shader_parameter("fade",(1.-weight)*(1.-.16*sips))
 if using and t>=.46 and not toggled:
  toggled=true
  match item:
   "pancake":
    if not chewed:
     chewed=true;parts.pancake.visible=false;parts.bitten.visible=true
     active.append(parts.bitten)
   "coffee":sips=mini(3,sips+1)
   "orange":twist+=1.23
 match item:
  "pancake":
   pos=Vector3(.154,-.153,-.373).lerp(Vector3(.019,-.138,-.184),weight)
   orient=Vector3(-.053,-.138,.149).lerp(Vector3(.42,-.013,-.088),weight)
   if using and t>.39 and t<.73:pos.y+=sin(t*53.)*.0045
  "coffee":
   pos=Vector3(.146,-.14,-.353).lerp(Vector3(.004,-.068,-.158),weight)
   orient=Vector3(.15,-.228,.103).lerp(Vector3(.566+.57*weight,.007,.006),weight)
   parts.milk.position.y=-.007*sips
  "card":
   pos=Vector3(.128,-.126,-.321).lerp(Vector3(.101,-.061,-.288),pulse)
   orient=Vector3(-.323,-.279,.052)
   parts.paper_grip.position.x=.027*pow(pulse,3.) if using else 0.
   parts.card.rotation.x=(PI if reversed else 0.)+PI*smoothstep(.08,.91,t) if using else (PI if reversed else .0)
  "recorder":
   pos=Vector3(.135,-.115,-.307).lerp(Vector3(.117,-.087,-.285),weight)
   orient=Vector3(-.215,-.325,.183).lerp(Vector3(-.30,-.224,.086),weight)
   parts.recorder_thumb.position=Vector3(-.01*weight,-.004*weight,-.0045*weight)
   parts.led.visible=using or fmod(time,1.08)<.77
   mat.set_shader_parameter("level",weight)
  "ticket","print":
   pos=Vector3(.126,-.118,-.343).lerp(Vector3(.048,-.021,-.25 if item=="ticket" else -.283),weight)
   orient=Vector3(-.292,-.272,.071).lerp(Vector3(-.093,-.085,-.034),weight)
  "orange":
   pos=Vector3(.132,-.117,-.29).lerp(Vector3(.115,-.061,-.245),pulse)
   orient=Vector3(-.175,-.251,.131).lerp(Vector3(-.162,-.34,-.13),pulse)
   yaw_twist=1.23*(smoothstep(.0,1.,t)-(1. if toggled else .0)) if using else .0
   parts.orange.rotation.y=twist+yaw_twist
   parts.orange.rotation.x=pulse*.37
 if using and t>=1.:
  if item=="card":reversed=not reversed
  using=false
 # Letterbox conversations reserve the lower quarter for subtitles.
 # Bring the wrist up toward the right shoulder without covering the speaker.
 framing=lerpf(framing,1. if dialogue else .0,1.-exp(-dt*13.))
 if framing>.001:
  var q=weight if item!="card" and item!="orange" else pulse
  var pose=Vector2(.084,.096)
  var use_pose=Vector2(.067,.021)
  match item:
   "card":
    pose=Vector2(.095,.103)
    use_pose=Vector2(.102,.047)
   "pancake":
    pose=Vector2(.083,.121)
    use_pose=Vector2(.089,.047)
   "coffee":
    pose=Vector2(.075,.107)
    use_pose=Vector2(.061,.032)
   "recorder":
    pose=Vector2(.061,.084)
    use_pose=Vector2(.074,.065)
   "print","ticket":
    use_pose=Vector2(.121,.012)
   "orange":
    pose=Vector2(.059,.086)
    use_pose=Vector2(.065,.038)
  var offset=pose.lerp(use_pose,q)*framing
  pos.x+=offset.x;pos.y+=offset.y
 # Keep the prop's screen size stable even in a close seated shot.
 var aspect=get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1600,900)
 pos.z*=tan(deg_to_rad(34.))/tan(deg_to_rad(cam_fov*.5))
 pos.x*=clampf(aspect.x/maxf(1.,aspect.y)/1.62,.48,1.)
 pos+=Vector3(.006*sin(stride)*bob,.0022*sin(time*2.19)+.0066*cos(stride*2.)*bob-.242*rise,.0038*sin(stride*2.)*bob)
 orient+=Vector3(-.268*rise,.046*sin(stride)*bob,.009*sin(time*1.685)+.029*cos(stride)*bob)
 position=pos*SIZE
 rotation=orient

# One shader on the existing nested liquid volumes: the crema, light reflection
# and fruit peel move independently of the cup. 0 = latte, 1 = black, 2 = yuzu.
var drink=0
var drink_mat:ShaderMaterial
func set_drink(i:int):
 drink=clampi(i,0,2)
 if drink_mat:drink_mat.set_shader_parameter("kind",drink)

func _brew():
 var shader=Shader.new()
 shader.code="""shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform int kind=0;
varying vec3 local;
void vertex(){local=VERTEX;}
float oval(vec2 p,vec2 c,vec2 r,float a){
 vec2 d=p-c;
 d=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*d;
 return 1.-smoothstep(.95,1.055,length(d/r));
}
void fragment(){
 if(local.y>.07555){discard;}
 vec2 p=local.xz/.0454;
 float r=length(p);
 vec2 noise=texture(grain,p*.82).rg-.5;
 float ripple=(sin(TIME*1.6+p.x*9.)+sin(TIME*2.17+p.y*7.))*.008;
 p.y+=ripple;
 vec3 foam=vec3(1.166,.977,.672);
 vec3 hot=vec3(.49,.204,.057)+noise.x*.13;
 if(kind==0){
  p+=noise*.027;
  float bunny=oval(p,vec2(.0,.145),vec2(.515,.423),.0);
  bunny=max(bunny,oval(p,vec2(-.195,-.385),vec2(.135,.387),-.163));
  bunny=max(bunny,oval(p,vec2(.169,-.302),vec2(.135,.268),.144));
  float eyes=oval(p,vec2(-.19,.09),vec2(.042,.055),0.)+oval(p,vec2(.19,.09),vec2(.042,.055),0.);
  eyes+=oval(p,vec2(.0,.198),vec2(.047,.036),0.);
  hot=mix(hot,foam,bunny*(1.-eyes));
  hot=mix(hot,vec3(.751,.294,.12),oval(p,vec2(.31,.22),vec2(.074,.037),.22)+oval(p,vec2(-.31,.22),vec2(.074,.037),-.22));
 }else if(kind==1){
  hot=vec3(.056,.015,.005)+vec3(.092,.033,.01)*r*r+.021*noise.x;
  hot+=vec3(.22,.12,.052)*smoothstep(.70,.91,r+noise.y*.42);
 }else{
  hot=vec3(.58,.196,.01)+vec3(.16,.08,.01)*noise.y;
  for(int j=0;j<8;j++){
   float id=float(j);
   float a=id*2.33+TIME*.082;
   vec2 off=vec2(cos(a),sin(a))*(.27+.058*id);
   float segment=oval(p,off,vec2(.142,.047),-a+.27);
   hot=mix(hot,vec3(1.33,.77,.145),segment);
  }
  float leaf=oval(p,vec2(.0,.1),vec2(.197,.065),-.48);
  hot=mix(hot,vec3(.156,.251,.046),leaf);
 }
 hot+=foam*.21*oval(p,vec2(-.57,-.27),vec2(.12,.065),.67);
 hot=mix(hot,vec3(.21,.049,.012),smoothstep(.923,.96,r)*.86);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(hot,vec3(0.)),vec3(.52));
#else
 ALBEDO=hot;
#endif
}"""
 drink_mat=ShaderMaterial.new()
 drink_mat.shader=shader
 drink_mat.set_shader_parameter("grain",preload("res://art/cloud.png"))
 set_drink(drink)
 parts.milk.material_override=drink_mat
