extends RefCounted
# Fictional student broadcast studio. A glass partition links the two rooms,
# and both rooms open onto the terrace. The window vista uses DUT-Modeling.
const Hall=preload("res://winter/hall.gd")
const Builder=preload("res://winter/build.gd")
const SCOPE=preload("res://winter/studio_scope.gdshader")
const FLOOR=preload("res://winter/studio_oak.gdshader")
const IRON="24292a"
const INK="131d22"
const BRASS="ce904d"
const SILVER="a09d90"
const PAPER="e7dbc0"
const OAK="794426"
const WALNUT="482a22"
const MAPLE="b57947"
const WINE="813631"
const JADE="164949"
const FABRIC="2a3b3b"
const SNOW="d4e2ee"
const WARM="ffbd68"
const COLD="95d3f8"
const RED="cc2114"
const HALF=PI*.5
var b
var dark:bool
var rng=RandomNumberGenerator.new()
func build(site,night:bool):
 b=site;dark=night;rng.seed=241221
 _marks()
 _shell()
 _portrait()
 _equipment()
 _terrace()
 _lights()
 b=null
func _marks():
 b.mark("start",Vector3(-8.34,0,5.818),-.455)
 b.mark("battery",Vector3(-9.976,1.311,2.488),HALF)
 b.mark("console",Vector3(-4.282,.953,.274))
 b.mark("tape",Vector3(.353,1.143,.948))
 b.mark("broadcast",Vector3(-4.19,.944,-5.283))
 b.mark("tripod",Vector3(6.,1.355,1.53))
 var camera=Vector3(6.,1.355,1.89)
 b.mark("photo",camera,PI)
 var cast={"zhou":Vector3(4.86,0,5.88),"lin":Vector3(5.62,0,5.995),"self":Vector3(6.38,0,5.95),"zhao":Vector3(7.14,0,5.87)}
 for id in cast:
  var p=cast[id]
  b.mark(id,p,atan2(p.x-camera.x,p.z-camera.z))
 var spawns=[Vector3(3.41,0,-10.53),Vector3(9.7,0,-10.48),Vector3(11.81,0,-6.25),Vector3(5.06,0,-4.08),Vector3(7.62,0,-3.93),Vector3(1.11,0,-5.39),Vector3(-9.12,0,-3.46),Vector3(9.842,0,1.554)]
 for i in spawns.size():b.mark("foe"+str(i),spawns[i])
func q(x,y,z,w,h,d,t,s="matte",hit=false,a=0.):
 b.box(Vector3(x,y,z),Vector3(w,h,d),t,hit,a,s)
func r(x,y,z,rad,h,t,s="matte"):
 b.cyl(Vector3(x,y,z),rad,h,t,false,s,16)
func o(x,y,z,w,h,d,t,s="matte"):
 b.ball(Vector3(x,y,z),Vector3(w,h,d),t,s)
func rod(x,y,z,u,v,w,rad,t,s="metal",sides=8):
 b.rod(Vector3(x,y,z),Vector3(u,v,w),rad,t,s,sides)
func type(x,y,z,words,h,c,yaw=0.):
 return b.text(Vector3(x,y,z),words,h,c,yaw)
func flat(x,y,z,words,h,c):
 var text=type(x,y,z,words,h,c)
 text.rotation.x=-HALF
func _floor(x,z,w,d,carpet):
 var plane=MeshInstance3D.new()
 plane.mesh=PlaneMesh.new();plane.mesh.size=Vector2(w,d)
 plane.position=Vector3(x,-.001,z)
 var mat=ShaderMaterial.new();mat.shader=FLOOR
 mat.set_shader_parameter("pat",Builder.NOISE)
 mat.set_shader_parameter("carpet",carpet)
 plane.material_override=mat
 plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(plane)
func _screen(x,y,z,w,h,style,phase=0.):
 var screen=MeshInstance3D.new();screen.mesh=QuadMesh.new()
 screen.mesh.size=Vector2(w,h)
 screen.position=Vector3(x,y,z)
 var mat=ShaderMaterial.new();mat.shader=SCOPE
 mat.set_shader_parameter("style",style)
 mat.set_shader_parameter("phase",phase)
 screen.material_override=mat
 screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(screen)
 return screen
func _shell():
 b.indoor(0,2.46,22.23,9.61)
 b.indoor(-4.42,-5.62,13.32,6.84)
 _floor(0,2.46,22.21,9.55,false)
 _floor(-4.42,-5.62,13.22,6.81,true)
 # Wood ceiling and heavy beams frame the double-height windows.
 q(0,4.517,2.46,22.24,.261,9.65,"4b3931","wood")
 q(-4.42,4.517,-5.62,13.41,.261,6.811,"433b35","wood")
 for j in range(8):
  var x=-10.41+j*2.96
  var z=.0 if j<5 else 3.287
  q(x,4.225,z-.942,.226,.376,16.21 if j<5 else 9.656,WALNUT,"wood")
  q(x,4.023,z-.942,.318,.076,16.18 if j<5 else 9.644,"935336","wood")
 for z in [-1.992,6.964,-8.68]:
  q(-4.42 if z<-2 else 0.,4.249,z,13.23 if z<-2 else 21.933,.281,.33,MAPLE,"wood")
 for x in [-8.77,-4.32,.488,5.7,9.58]:
  _pendant(x,2.314,3.124)
 for x in [-8.68,-4.23,.537]:_pendant(x,-5.815,3.338)
 _panel(-11.,-.94,.24,16.342)
 _panel(11.,2.46,.24,9.57)
 _panel(-4.416,-9.,13.383,.24)
 _panel(2.15,-7.6,.24,2.8)
 _panel(2.15,-3.26,.24,2.)
 # Separate circulation doors at both ends of the large control-room glass.
 _panel(-10.448,-2.26,1.104,.24)
 _panel(1.939,-2.26,.543,.24)
 _portal(-8.954,-2.26,1.942)
 _portal(.73,-2.26,1.878)
 q(-4.101,.371,-2.26,7.864,.743,.237,WALNUT,"wood",true)
 q(-4.101,.773,-2.26,7.968,.107,.446,MAPLE,"wood")
 q(-4.101,3.786,-2.26,7.862,1.247,.23,"273b3a","cloth")
 q(-4.101,1.988,-2.26,7.835,2.336,.036,"72989b24","glass")
 b.block(-4.101,-2.26,7.827,.157)
 for i in range(5):
  var x=-7.968+i*1.937
  q(x,1.976,-2.26,.083,2.378,.236,IRON,"metal")
  q(x,1.976,-2.147,.022,2.363,.029,BRASS,"metal")
 for y in [.864,3.115]:
  q(-4.089,y,-2.26,7.853,.067,.234,IRON,"metal")
  q(-4.089,y,-2.132,7.833,.018,.033,BRASS,"metal")
 for x in [-7.911,-.304]:
  for i in range(5):
   q(x+signf(-4.-x)*i*.115,3.677,-2.10,.079,.852,.147,OAK,"wood")
 _live_sign(-4.171,3.589,-2.01)
 # Terrace door from the control room and another from the recording booth.
 _panel(4.366,-2.26,4.452,.24)
 _panel(9.774,-2.26,2.466,.24)
 _portal(7.57,-2.26,1.969)
 q(2.15,3.663,-5.23,.24,1.476,2.052,OAK,"wood")
 for z in [-4.278,-6.174]:q(2.15,1.49,z,.421,2.977,.106,MAPLE,"wood")
 for x in [1.944,2.355]:q(x,2.978,-5.223,.072,.135,2.15,BRASS,"metal")
 q(2.15,.012,-5.236,.615,.028,1.898,"938979","metal")
 type(7.582,3.437,-2.087,"露  台",.192,PAPER)
 type(.729,3.434,-2.084,"录音间",.177,PAPER)
 type(-8.967,3.434,-2.084,"录音间",.177,PAPER)
 # Soft acoustic tiles, timber slats and brass dado rails.
 for j in range(8):
  var x=-10.105+j*1.601
  _acoustic(x,-8.828,0.)
 for j in range(8):_acoustic(-10.839,-7.953+j*1.68,HALF)
 for j in range(5):_acoustic(10.836,-1.01+j*1.681,-HALF)
 _south_windows()
func _panel(x,z,w,d):
 var dx=.072 if w<d else .0
 var dz=.072 if d<w else .0
 q(x,2.212,z,w,4.429,d,"273d3d","wall",true)
 q(x,.441,z,w+dx,.884,d+dz,WALNUT,"wood")
 q(x,.109,z,w+dx*1.54,.218,d+dz*1.54,IRON,"metal")
 q(x,.898,z,w+dx*1.9,.079,d+dz*1.9,MAPLE,"wood")
 q(x,.971,z,w+dx*1.6,.024,d+dz*1.6,BRASS,"metal")
 q(x,4.15,z,w+dx*3.,.202,d+dz*3.,OAK,"wood")
func _acoustic(x,z,a):
 for j in range(7):
  var t=-.682+j*.224
  q(x+t*cos(a),2.457,z-t*sin(a),.164,2.646,.084,OAK if j%2==0 else "583329","wood",false,a)
 q(x+sin(a)*.065,2.373,z+cos(a)*.065,1.114,2.095,.151,"172b2e","cloth",false,a)
 for i in range(8):
  var t=-.467+i*.133
  q(x+t*cos(a)+sin(a)*.147,2.372,z-t*sin(a)+cos(a)*.147,.117,1.957,.068,"344746" if i%2==0 else "273837","cloth",false,a)
func _portal(x,z,w):
 q(x,3.635,z,w,1.51,.245,JADE,"cloth")
 for k in [-1.,1.]:
  q(x+k*w*.492,1.434,z,.121,2.877,.367,OAK,"wood")
  q(x+k*w*.465,1.434,z,.027,2.884,.386,BRASS,"metal")
 q(x,2.863,z,w+.103,.14,.368,MAPLE,"wood")
 q(x,.012,z,w,.029,.387,SILVER,"metal")
func _pendant(x,z,y):
 r(x,(y+4.33)*.5,z,.014,4.33-y,INK,"metal")
 r(x,y+.204,z,.063,.179,BRASS,"metal")
 r(x,y+.067,z,.206,.184,JADE,"metal")
 r(x,y-.012,z,.345,.055,BRASS,"metal")
 r(x,y-.042,z,.296,.032,WARM,"glow")
 o(x,y-.045,z,.197,.188,.197,"ffda9a","glow")
func _live_sign(x,y,z):
 q(x,y,z,3.272,.703,.225,IRON,"metal")
 q(x,y,z+.122,3.196,.631,.058,"922a20","glow")
 for t in [-.27,.27]:q(x,y+t,z+.155,3.138,.026,.029,"ff6347","glow")
 for k in [-1.,1.]:
  q(x+k*1.553,y,z+.154,.025,.55,.029,"ff6347","glow")
  o(x+k*1.276,y,z+.158,.119,.122,.044,"ffd6a1","glow")
 type(x,y,z+.177,"正   在   播   出",.303,"fff2cd")
func _south_windows():
 # Each semicircular light overlooks the snowy south campus.
 _panel(-9.928,7.206,2.18,.236)
 _panel(.476,7.206,4.748,.236)
 _panel(5.997,7.206,2.716,.236)
 _panel(10.065,7.206,1.862,.236)
 _arch(-7.077,7.206,1.77,2.27)
 _arch(-3.59,7.206,1.767,2.27)
 _arch(3.74,7.206,.911,2.81)
 _arch(8.25,7.206,.911,2.81)
 q(-5.35,.726,6.977,7.193,.101,.433,"754929","wood")
 for j in range(3):
  var x=-7.622+j*2.29
  for i in range(11):q(x-.731+i*.146,.347,6.911,.122,.527,.211,"977868","metal")
 q(.572,2.665,7.,3.516,1.667,.217,"764931","wood")
 q(.572,2.665,6.865,3.419,1.566,.079,"193639","cloth")
 type(.572,3.161,6.806,"毕业节目   /   素材征集",.172,"ffdaa1",PI)
 for i in range(6):_print(-.75+i*.528,2.499,6.79,.387,.511,i)
func _arch(x,z,radius,spring):
 b.block(x,z,2.*radius,.226)
 q(x,.352,z,radius*2.,.71,.24,WALNUT,"wood")
 q(x,.719,z-.041,radius*2.+.12,.075,.387,MAPLE,"wood")
 var top=spring+radius
 var num=26
 q(x,(top+.708)*.5,z+.017,radius*2.,top-.717,.038,"8aafcc31","glass")
 for j in range(num):
  var a=j*PI/num;var c=(j+1)*PI/num
  var x0=x+radius*cos(a);var x1=x+radius*cos(c)
  var y0=spring+radius*sin(a);var y1=spring+radius*sin(c)
  var h=4.409-maxf(y0,y1)
  q((x0+x1)*.5,4.409-h*.5,z,x0-x1+.003,h,.24,JADE,"wall")
  rod(x0,y0,z-.132,x1,y1,z-.132,.102,OAK,"wood")
  rod(x0,y0-.022,z-.225,x1,y1-.022,z-.225,.023,BRASS)
  if j%5==3:
   rod(x,spring,z-.08,x0,y0,z-.08,.024,OAK,"wood")
 for k in [-1.,0.,1.]:
  q(x+radius*k,(spring+.653)*.5,z-.061,.098 if k else .055,spring-.636,.202,OAK,"wood")
 q(x,spring,z-.087,radius*2.,.089,.196,OAK,"wood")
 q(x,spring-.031,z-.188,radius*2.,.019,.033,BRASS,"metal")
 q(x,1.168,z-.066,radius*2.,.041,.136,OAK,"wood")
func _print(x,y,z,w,h,index):
 q(x,y,z,w,h,.023,"eee1ba","paper")
 q(x,y+h*.06,z-.018,w*.87,h*.723,.021,["9c7652","697979","425e70","9e8060","b18660","546d6a"][index%6])
 for j in range(4):
  var hh=h*(.119+sin(j*2.3+index)*.042)
  q(x+w*(j*.196-.299),y-h*.237+hh*.5,z-.033,w*.168,hh,.017,"3b4240","matte")
 o(x,y+h*.408,z-.032,.034,.034,.033,RED,"metal")
var bulbs=[]
func _bubble(x,y,z,diameter,tint):
 o(x,y,z,diameter,diameter*1.13,diameter,tint,"glow")
 bulbs.append([Transform3D(Basis.from_scale(Vector3.ONE*diameter*9.),Vector3(x,y,z)),Color(tint)])
func _bloom():
 var mesh=MultiMesh.new()
 mesh.mesh=QuadMesh.new()
 mesh.transform_format=MultiMesh.TRANSFORM_3D;mesh.use_colors=true
 mesh.instance_count=bulbs.size()
 for j in bulbs.size():
  mesh.set_instance_transform(j,bulbs[j][0]);mesh.set_instance_color(j,bulbs[j][1].srgb_to_linear())
 var node=MultiMeshInstance3D.new()
 node.multimesh=mesh
 var mat=ShaderMaterial.new();mat.shader=preload("res://winter/studio_bulb.gdshader")
 node.material_override=mat
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(node)
 bulbs.clear()
func _string(x0,x1,y0,y1,z,droop,num):
 var prev=Vector3(x0,y0,z)
 for j in range(1,num+1):
  var f=float(j)/num
  var p=Vector3(lerpf(x0,x1,f),lerpf(y0,y1,f)-droop*4.*f*(1.-f),z-sin(f*PI)*.081)
  b.rod(prev,p,.006,"38271a","metal",5)
  var drop=.05+.051*absf(sin(j*1.724))
  r(p.x,p.y-drop*.5,p.z,.008,drop,IRON,"metal")
  r(p.x,p.y-drop,p.z,.018,.041,BRASS,"metal")
  _bubble(p.x,p.y-drop-.039,p.z,.047+rng.randf()*.022,"ffb343" if j%3 else "ffe794")
  prev=p
func _portrait():
 # Photo lens at 6,1.355,1.89, looking +Z. Every decoration stays behind
 # the four actors or outside the camera's vertical 29.5 degree field of view.
 _tripod()
 q(6.,.009,5.128,6.224,.019,3.995,"442728","cloth")
 q(6.,.021,5.128,6.087,.008,3.858,"a86532","cloth")
 q(6.,.027,5.128,5.965,.007,3.738,"682f27","cloth")
 for i in range(25):
  q(3.242+i*.229,.031,3.377,.076,.004,.076,"ba7b42","cloth",false,PI*.25)
 for k in [-1.,1.]:
  for j in range(6):
   var x=6.+k*(1.212+j*.054)
   q(x,2.18,6.993,.037,4.121,.26,"6e422c","wood")
  q(6.+k*1.157,2.18,6.901,.035,4.056,.149,BRASS,"metal")
  _portrait_lamp(6.+k*2.171,6.652)
 # Teal vertical pleats and tiny gilt risers form an art-deco sound-wave motif.
 for i in range(33):
  var x=6.+(i-16)*.069
  q(x,1.486,6.991,.062,2.818,.152,"195551" if i%2 else "1e605a","cloth")
  var h=.14+absf(sin(i*3.169)*sin(i*.62)+sin(i*1.362)*.384)*.722
  q(x,1.217,6.9,.019,h,.021,"ac8349","metal")
 q(6.,2.241,6.864,2.391,.731,.168,WALNUT,"wood")
 q(6.,2.244,6.769,2.337,.667,.038,"ca8b47","metal")
 q(6.,2.242,6.736,2.288,.62,.038,"123739","cloth")
 type(6.,2.323,6.704,"凌  水   ·   晚  点  名",.191,"ffde93",PI)
 type(6.,2.083,6.703,"冬  季  特  别  节  目",.081,"f6ca84",PI)
 for k in [-1.,1.]:
  for j in range(5):
   var x=6.+k*(.754+.041*j)
   q(x,2.083,6.695,.016,.027+.071*absf(sin(j*2.35)),.018,WARM,"glow")
  for y in [2.017,2.471]:o(6.+k*1.082,y,6.695,.033,.033,.033,BRASS,"metal")
  _string(6.+k*1.18,6.+k*2.924,2.642,2.958,6.78,.485,9)
  _string(6.+k*1.135,6.+k*2.924,1.971,2.451,6.793,.452,8)
  _string(6.+k*1.163,6.+k*2.93,1.23,1.481,6.779,.271,9)
  # A few instant prints from the first four chapters.
  _print(6.+k*1.696,1.717,6.684,.186,.238,1 if k<0 else 2)
  _print(6.+k*1.918,1.682,6.683,.172,.219,3 if k<0 else 4)
 _string(4.323,7.739,2.968,2.922,6.785,.246,17)
 _string(-8.843,-5.376,3.682,3.663,6.931,.668,13)
 _string(-5.376,-1.873,3.664,3.73,6.931,.631,13)
func _portrait_lamp(x,z):
 b.block(x,z,.501,.471)
 r(x,.036,z,.267,.069,IRON,"metal")
 r(x,.092,z,.204,.055,BRASS,"metal")
 r(x,.832,z,.026,1.477,BRASS,"metal")
 for h in [1.389,1.728]:r(x,h,z,.29,.041,BRASS,"metal")
 r(x,1.558,z,.264,.305,WARM,"glow")
 for i in range(12):
  var a=i*TAU/12
  r(x+.264*cos(a),1.547,z+.264*sin(a),.009,.307,"ad6533","wood")
 o(x,1.797,z,.083,.146,.081,BRASS,"metal")
func _tripod():
 var x=6.;var z=1.607
 r(x,1.023,z,.032,.569,IRON,"metal")
 r(x,.979,z,.086,.193,"23292b","metal")
 for j in 3:
  var a=TAU*(j-.5)/3.
  var dx=cos(a);var dz=sin(a)
  rod(x,.989,z,x+.352*dx,.429,z+.352*dz,.031,"323a39")
  rod(x+.342*dx,.436,z+.342*dz,x+.584*dx,.031,z+.584*dz,.021,SILVER)
  rod(x,.69,z,x+.293*dx,.53,z+.294*dz,.013,IRON)
  r(x+.347*dx,.44,z+.347*dz,.044,.068,BRASS,"metal")
  r(x+.584*dx,.032,z+.584*dz,.041,.063,INK)
 q(x,1.241,z,.207,.071,.134,IRON,"metal")
 rod(x+.1,1.244,z,x+.18,1.116,z-.273,.013,SILVER)
 rod(x+.18,1.116,z-.273,x+.224,1.049,z-.413,.023,INK)
 q(x,1.347,z,.288,.153,.124,"171c20","cloth")
 q(x,1.426,z,.289,.039,.122,SILVER,"metal")
 q(x,1.452,z,.108,.044,.12,"3c4545","metal")
 q(x,1.434,z-.076,.084,.056,.047,"141d24","gloss")
 q(x,1.343,z-.069,.145,.091,.016,"274d54","gloss")
 type(x,1.346,z-.081,"10 s",.04,"fff0b4",PI)
 for j in range(3):o(x+.111,1.302+j*.04,z-.072,.014,.014,.014,SILVER,"metal")
 r(x+.102,1.461,z,.024,.026,IRON,"metal")
 r(x-.107,1.462,z,.023,.027,RED,"gloss")
 rod(x,1.355,z+.033,x,1.355,z+.161,.076,INK,"gloss",24)
 for j in range(4):rod(x,1.355,z+.068+j*.019,x,1.355,z+.077+j*.019,.079,IRON,"metal",24)
 rod(x,1.355,z+.151,x,1.355,z+.161,.079,BRASS,"metal",24)
 rod(x,1.355,z+.153,x,1.355,z+.166,.065,INK,"metal",24)
 rod(x,1.355,z+.163,x,1.355,z+.169,.057,"193944","gloss",24)
 o(x+.022,1.378,z+.167,.029,.019,.009,COLD,"gloss")
 b.cyl(Vector3(x,.032,z),.297,.059,"302626",true,"cloth",16)
func _lights():
 b.light(Vector3(5.2,2.715,4.074),"ffb970",2.06,5.77)
 b.light(Vector3(7.974,2.212,5.286),"ffdd91",1.272,4.61)
 b.light(Vector3(6.064,2.984,6.411),"ff974b",.855,3.12)
 b.light(Vector3(3.962,1.813,6.975),"74b7e4",1.16,4.27)
 b.light(Vector3(5.644,3.166,1.039),"ffd086",1.686,7.41)
 b.light(Vector3(-8.624,2.773,2.379),"ffc38a",2.18,7.579)
 b.light(Vector3(-4.212,2.765,.514),"ffb569",2.672,7.38)
 b.light(Vector3(-4.284,2.936,-1.648),"ff4b28",.78,3.42)
 b.light(Vector3(.599,2.594,1.465),"ffbd7b",1.714,6.82)
 b.light(Vector3(-4.661,2.495,6.831),"66a9df",1.179,6.791)
 b.light(Vector3(-8.552,2.868,-5.412),"ffa763",1.995,6.366)
 b.light(Vector3(-4.249,2.56,-5.525),"ffd498",2.349,5.931)
 b.light(Vector3(.218,2.779,-5.754),"a4d7f3",1.056,5.36)
 b.light(Vector3(3.151,2.749,-5.264),"ffb461",1.289,4.942)
 b.light(Vector3(7.795,3.117,-3.015),"ffae67",1.843,6.45)
 b.light(Vector3(11.411,2.871,-10.806),"71bde8",1.221,7.312)
 _bloom()
func _terrace():
 # Reuse the actual rear of the main building as a distant skyline seen from
 # the fictional terrace. The line of sight is artistic, not a campus survey.
 var source=FileAccess.get_file_as_bytes("res://winter/hall.lsc")
 var view=Hall.exterior(source.slice(source.decode_u32(0)+4),dark,"CampusView")
 view.position=Vector3(-39.,-13.7,-24.87)
 b.add_child(view)
 var north=Hall.exterior(source.slice(4,source.decode_u32(0)+4),dark,"TeachingHallVista")
 north.position=Vector3(-3.561,-11.71,-57.11)
 b.add_child(north)
 q(0,-12.52,-3.,353.,.19,332.,SNOW,"snow")
 # Patches of yellow light fall from the open doors onto a cleared L-shaped
 # path. Banks, sill caps and plant housings carry heavier, undisturbed snow.
 q(7.88,-.112,-7.123,11.563,.214,9.856,"b4cedf","snow")
 q(7.59,.001,-4.35,2.493,.009,4.019,"758393","tile")
 q(4.363,.003,-5.261,4.627,.012,2.037,"737f8a","tile")
 for x in [6.419,8.74]:q(x,.01,-4.339,.047,.015,3.922,"b4904e")
 for z in [-4.478,-6.076]:q(4.275,.012,z,4.137,.013,.042,"ca9d6d")
 _parapet(7.84,-11.981,11.57,.228)
 _parapet(13.605,-7.067,.228,9.99)
 _parapet(2.149,-10.495,.228,3.09)
 _parapet(12.289,-2.261,2.732,.228)
 _mast(11.918,-10.389)
 _plant_room(5.425,-8.129,2.13,1.213)
 _plant_room(9.136,-6.691,1.72,.968)
 _case(11.665,-4.145)
 _case(3.644,-7.316)
 _case(8.317,-10.907)
 # Exterior wall hardware and pipes. Warm metal guides pick out both gates.
 q(5.128,1.758,-2.427,1.932,.763,.092,INK,"metal")
 type(5.125,1.774,-2.493,"广播制作间",.216,PAPER,PI)
 for j in 5:
  var x=2.756+j*.117
  r(x,1.851,-2.468,.038,3.707,"75898e","metal")
  for y in [.335,2.214,3.025]:r(x,y,-2.468,.051,.091,"a69b8d","metal")
 for y in [3.269,3.401]:
  rod(2.304,y,-8.993,2.304,y,-2.452,.043,"b7c2bb")
  rod(2.304,y,-2.452,10.997,y,-2.452,.043,"b7c2bb")
 q(7.572,3.429,-2.532,.831,.368,.206,IRON,"metal")
 q(7.571,3.412,-2.662,.687,.253,.093,WARM,"glow")
 q(2.356,3.47,-5.227,.269,.391,.736,INK,"metal")
 q(2.467,3.421,-5.227,.124,.254,.654,WARM,"glow")
 for j in 22:
  var x=2.631+j*.503
  var u=rng.randf_range(.17,.42)
  o(x,u*.23,-11.606,.875,u,.793,"cedeeb","snow")
 for j in 16:
  var z=-11.393+j*.559
  var u=rng.randf_range(.158,.332)
  o(13.288,u*.27,z,1.051,u,.949,"bacfdf","snow")
 _horizon()
func _parapet(x,z,w,d):
 q(x,.322,z,w,.644,d,"707979","wall",true)
 q(x,.658,z,w+.076,.069,d+.076,"384e57","metal")
 q(x,.748,z,w+.086,.121,d+.086,SNOW,"snow")
 var n=ceili(maxf(w,d)/1.22)
 var a=Vector3(w,0,0) if w>d else Vector3(0,0,d)
 var origin=Vector3(x,0,z)-a*.5
 for j in range(n+1):
  var p=origin+a*float(j)/float(n)
  r(p.x,.988,p.z,.026,.791,"344c58","metal")
  r(p.x,.814,p.z,.049,.083,"877354","metal")
 for y in [1.062,1.315,1.398]:
  var top=origin+Vector3.UP*y
  b.rod(top,top+a,.037 if y!=1.398 else .034,"3e5059" if y!=1.398 else SNOW,"metal" if y!=1.398 else "snow")
func _mast(x,z):
 q(x,.29,z,1.361,.576,1.358,IRON,"metal",true)
 q(x,.642,z,1.417,.148,1.393,SNOW,"snow")
 for i in 3:
  var a=i*TAU/3.;var c=(i+1)*TAU/3.
  var u=Vector3(cos(a),0,sin(a));var v=Vector3(cos(c),0,sin(c))
  var base=Vector3(x,.69,z)+u*.606
  var top=Vector3(x,6.919,z)+u*.133
  var other_base=Vector3(x,.69,z)+v*.606
  var other_top=Vector3(x,6.919,z)+v*.133
  for j in 8:
   var p=base.lerp(top,j*.125)
   var p1=base.lerp(top,(j+1)*.125)
   var p2=other_base.lerp(other_top,(j+1)*.125)
   var color="b34d38" if j%2==1 else "bac8cb"
   b.rod(p,p1,.041,color,"metal")
   b.rod(p,p2,.019,color,"metal")
   b.rod(p1,p2,.023,color,"metal")
 r(x,6.94,z,.23,.105,INK,"metal")
 r(x,7.424,z,.035,.969,SILVER,"metal")
 _bubble(x,7.921,z,.117,"ff3416")
 for y in [2.216,3.78,5.31]:
  rod(x,y,z,x+.951,y,z,.036,"718284")
  r(x+.93,y,z,.088,.93,"bbc1bf","metal")
 q(x,1.28,z-.036,.587,1.123,.55,"4a5962","metal")
 for i in 6:
  q(x,1.209+i*.064,z+.262,.412,.049,.048,"203945","metal")
 _bubble(x+.192,1.657,z+.251,.086,RED)
func _plant_room(x,z,w,h):
 _shade(x,.002,z,w*2.18,2.68)
 q(x,h*.497,z,w,h,1.292,"637079","metal",true)
 q(x,h,z,w+.105,.099,1.32,"374955","metal")
 q(x,h+.075,z,w+.04,.103,1.287,"b8cddd","snow")
 for k in [-1.,1.]:
  var u=x+k*w*.25
  rod(u,h*.51,z+.645,u,h*.51,z+.682,h*.327,"354752","metal",20)
  rod(u,h*.51,z+.677,u,h*.51,z+.69,h*.271,"192d33","metal",20)
  for j in 5:
   var a=j*TAU*.2
   rod(u,h*.51,z+.696,u+h*.218*cos(a),h*(.51+.221*sin(a)),z+.697,.054,"516271")
  for j in range(-4,5):
   var t=j*.063
   var dx=sqrt(.09-t*t)
   rod(u-h*dx,h*(.51+t),z+.741,u+h*dx,h*(.51+t),z+.741,.008,"748895")
 for i in range(4):q(x-w*.5+.108,.153+i*.07,z-.669,.131,.026,.014,"a2a8a9")
 for j in 6:
  o(x+w*(j*.161-.405),h+.123,z+.143*sin(j*1.73),.645,.127,.93,"d0dbe2","snow")
func _case(x,z):
 _shade(x,.002,z,2.529,1.977)
 q(x,.418,z,1.249,.822,.893,"425463","metal",true)
 for y in [.103,.638,.79]:
  q(x,y,z,1.31,.059,.934,"243942","metal")
 for k in [-1.,1.]:
  q(x+k*.48,.411,z,.082,.835,.935,"273844","metal")
  q(x+k*.465,.622,z+.492,.117,.144,.039,BRASS,"metal")
 q(x,.871,z,1.277,.076,.914,SNOW,"snow")
 q(x,.427,z+.458,.562,.181,.016,"7e5733","metal")
 type(x,.427,z+.472,"器  材",.094,PAPER)
func _horizon():
 # Dormitory silhouettes and a few last lamps in the windows.
 for side in [-1.,1.]:
  for j in range(11):
   var x=side*rng.randf_range(35.,62.)
   var z=-62.+j*11.722
   var h=rng.randf_range(9.,21.68)
   q(x,h*.5-12.,z,14.5,h,10.817,"394959","wall")
   q(x,h-11.953,z,14.811,.176,10.964,"aebdcb","snow")
   for i in range(5):
    for f in range(5):
     var c="416077";var glow=false
     if rng.randf()<.193:c="bc854a";glow=true
     q(x-side*7.272,h-13.663-f*2.793,z-4.037+i*2.085,.086,1.318,1.372,c,"glow" if glow else "glass")
   for i in range(5):
    for k in [-1.,1.]:
     q(x,h-14.-i*2.758,z+k*5.417,12.649,.14,.126,"395663","metal")
     for u in range(4):
      var lit=rng.randf()<.139
      q(x-4.865+u*3.25,h-13.494-i*2.758,z+k*5.487,1.48,1.146,.109,"aa754d" if lit else "34485f","glow" if lit else "glass")
   if j%3==1:
    r(x,h-10.487,z,.047,2.926,"303f4e")
    _bubble(x,h-8.981,z,.157,"fe4421")
  for i in 11:
   var x=side*(7.52+i*3.096)
   q(x,-10.844,-31.763,.245,2.711,.244,"394955")
   _bubble(x,-9.496,-31.763,.326,"e6ac63")
   var z=-29.+sin(i*.63)*4.973
   var h=rng.randf_range(7.,12.8)
   r(x,h*.5-12.,z,.183,h,"2c3744","wood")
   for j in range(6):
    var a=j*TAU/6.
    rod(x,h*.42-12.,z,x+2.229*cos(a),h*.923-12.,z+2.271*sin(a),.072,"303840","wood")

func _equipment():
 _mixer()
 _deck()
 _booth()
 _power()
 _archive()
 _sofa(-8.832,-7.866,3.329)
 _sofa(9.778,5.852,1.818)
 _plant(10.121,4.002,.926)
 _plant(-9.911,6.261,1.13)
 _plant(-1.44,-7.897,.87)
func _mixer():
 # Four banks of six inputs, five pots per channel, three bus selectors,
 # worn scribble strips and fader caps. Static geometry is batched by shape.
 var x=-4.274
 q(x,.758,-.136,4.939,.116,1.638,"87532f","wood",true)
 q(x,.707,.673,4.931,.151,.163,"392925","cloth")
 for k in [-1.,1.]:
  q(x+k*1.89,.362,-.136,.708,.709,1.369,WALNUT,"wood")
  q(x+k*1.899,.368,.567,.629,.674,.054,INK,"metal")
  for j in range(7):
   q(x+k*1.9,.11+j*.08,.597,.572,.052,.036,IRON,"metal")
  q(x+k*2.404,.891,-.139,.106,.221,1.587,MAPLE,"wood")
  q(x+k*2.401,.916,.58,.077,.114,.131,BRASS,"metal")
 q(x,.848,.021,4.692,.072,1.166,"37403f","metal")
 var labels=["人声一","人声二","线路","总控"]
 for k in range(4):
  var center=x+(k-1.5)*1.105
  q(center,.89,.063,1.055,.014,1.049,"253236","metal")
  q(center,.906,.514,.965,.011,.088,"e0d2ac","paper")
  # Paper strip labels on the meter bridge face the seated engineer.
  q(center,1.017,-.473,1.053,.269,.195,IRON,"metal")
  _screen(center,1.052,-.37,.946,.135,0,k*.811)
  type(center,.938,-.365,labels[k],.041,PAPER)
  for j in range(6):
   var u=center+(j-2.5)*.16
   var f=rng.randf_range(.122,.405)
   q(u,.899,.264,.022,.007,.339,"101519","matte")
   q(u,.919,f,.098,.043,.048,"da5131" if k==3 else "d3cba8","gloss")
   q(u,.942,f,.073,.005,.009,INK,"matte")
   for t in range(5):
    var v=-.321+.067*t
    var c=["697d7f","538b87","cf8953","5c817a","b86748"][t]
    r(u,.925,v,.029,.058,"19232a","metal")
    r(u,.953,v,.026,.011,c,"gloss")
    q(u,.96,v,.006,.004,.024,PAPER,"paper",false,j*.784+k*.3)
   for n in range(3):
    q(u+(n-1)*.039,.911,.044,.03,.028,.032,[WARM,"68b981","cc4737"][n],"glow" if (j+n+k)%4==1 else "matte")
   for n in range(6):
    q(u+.044,.9,.113+n*.049,.023,.004,.005,"9b9182")
   q(u,.914,.521,.058,.005,.007,IRON,"paper",false,.1*cos(k+j))
 # Dual displays and two wood-cabinet near-field monitors.
 q(x,.885,-.739,4.694,.134,.363,WALNUT,"wood")
 for k in [-1.,1.]:
  var sx=x+k*.819
  q(sx,1.161,-.811,.077,.456,.061,IRON,"metal")
  q(sx,.966,-.735,.337,.049,.206,"223438","metal")
  q(sx,1.507,-.755,1.488,.763,.082,"162326","metal")
  _screen(sx,1.526,-.708,1.394,.652,1 if k<0. else 0,.611)
  type(sx,1.162,-.703,"凌水广播站",.034,"d8b777")
  _speaker(x+k*1.991,.954,-.704)
 _headset(-6.481,.832,.286)
 _paper(-2.1,.911,.29,1)
 # A low swivel chair off-centre keeps the master fader accessible.
 _chair(-6.216,1.401)
 _plant(-7.468,-1.568,.748)
 _plant(-1.202,-1.452,.942)
func _speaker(x,y,z):
 q(x,y+.364,z,.49,.731,.36,WALNUT,"wood")
 q(x,y+.364,z+.188,.46,.697,.026,"222b2c","matte")
 for j in range(2):
  var cy=y+.24+j*.32;var rad=.164 if j==0 else .073
  rod(x,cy,z+.199,x,cy,z+.223,rad,IRON,"matte",20)
  rod(x,cy,z+.22,x,cy,z+.233,rad*.789,"856347" if j==0 else SILVER,"cloth",20)
  rod(x,cy,z+.231,x,cy,z+.251,rad*.645,"313535","cloth",20)
  o(x,cy,z+.244,rad*.715,rad*.715,rad*.271,INK,"gloss")
 o(x+.162,y+.062,z+.208,.017,.017,.012,"77ce9b","glow")
func _deck():
 # Portable reel-to-reel tape machine atop an old mobile archival rack.
 var x=.35;var z=.774
 q(x,.426,z,1.227,.696,.808,"462d23","wood",true)
 q(x,.758,z,1.312,.053,.886,MAPLE,"wood")
 q(x,.442,z+.398,1.136,.562,.041,INK,"metal")
 for k in [-1.,1.]:
  q(x+k*.612,.438,z,.047,.723,.809,"616257","metal")
  for a in [-1.,1.]:
   rod(x+.512*k,.073,z+.31*a,x+.512*k,.073,z+.369*a,.074,INK,"matte",12)
  for j in range(2):
   var cy=.306+.249*j
   q(x+k*.276,cy,z+.429,.534,.19,.026,"313736","metal")
   q(x+k*.301,cy,z+.45,.191,.084,.023,"dac394","paper")
   rod(x+k*.445,cy,z+.461,x+k*.445,cy,z+.5,.044,INK,"metal",12)
   q(x+k*.108,cy,z+.46,.043,.078,.033,"9a4131","gloss")
 _shade(x,.79,z,1.821,.776)
 q(x,1.202,z,1.061,.833,.316,"8f5534","wood",true)
 q(x,1.206,z+.16,.991,.77,.042,"aba08c","metal")
 q(x,1.298,z+.186,.952,.543,.033,"473f36","metal")
 for k in [-1.,1.]:
  var sx=x+k*.24
  rod(sx,1.321,z+.191,sx,1.321,z+.216,.223,"5e5146","metal",24)
  var reel=_screen(sx,1.321,z+.219,.432,.432,2,k*1.218)
  reel.name="StudioSupply" if k<0 else "StudioTakeup"
  rod(sx,1.32,z+.21,sx,1.32,z+.246,.034,BRASS,"metal")
  rod(sx+.138*k,1.208,z+.226,x+k*.171,1.016,z+.226,.006,"1f2020","cloth")
  rod(x+k*.165,1.041,z+.215,x+k*.165,1.041,z+.235,.029,IRON,"metal")
  rod(x+k*.165,1.022,z+.226,x,1.022,z+.226,.008,"231d1a","cloth")
  rod(x+k*.402,.914,z+.192,x+k*.402,.914,z+.248,.046,IRON,"metal",12)
  q(x+k*.273,.915,z+.184,.12,.073,.017,"f1a852","glow")
  q(x+k*.273,.919,z+.198,.073,.004,.016,INK)
 for i in range(6):
  q(x+(i-2.5)*.053,.912,z+.211,.043,.068,.055,RED if i==0 else "4d4e48","metal")
 q(x,.998,z+.221,.302,.051,.04,IRON,"metal")
 type(x,.998,z+.246,"原  声  带",.032,"f9c580")
func _booth():
 var x=-4.241;var z=-5.621
 q(x,.789,z,3.933,.116,1.239,"9a603b","wood",true)
 q(x,.714,z,3.84,.061,1.207,BRASS,"metal")
 q(x,.327,z,2.432,.654,.866,WALNUT,"wood",true)
 q(x,.381,z+.429,2.239,.446,.053,"133536","cloth")
 type(x,.384,z+.462,"凌  水  广  播  站",.169,"ffd28a")
 for k in [-1.,1.]:
  _chair(x+k*1.139,z-1.041)
  _mic(x+k*1.436,z+.161,-k)
  _headset(x+k*.627,.887,z+.195)
  _shade(x+k*.627,.852,z+.13,.574,.501)
  _paper(x+k*.894,.851,z-.162,2)
  var sx=x+1.53*k
  _shade(sx,.85,z-.331,.278,.278)
  r(sx,.961,z-.331,.072,.226,"e6c6a1","gloss")
  r(sx,1.079,z-.331,.065,.012,"452a1e","gloss")
  r(sx,1.081,z-.331,.042,.014,"553221","gloss")
 _shade(x,.852,z+.266,1.06,.77)
 q(x,.891,z+.266,.64,.081,.411,INK,"metal")
 q(x,.932,z+.267,.588,.022,.341,"3d484a","metal")
 flat(x,.952,z+.356,"播  出",.061,PAPER)
 r(x,.976,z+.217,.086,.063,BRASS,"metal")
 r(x,1.023,z+.217,.075,.043,RED,"glow")
 for k in [-1.,1.]:
  for j in range(4):r(x+.198*k,.953,z+.17+j*.04,.012,.024,"6bf3af","glow" if j<3 else "matte")
 q(x,2.488,-8.548,5.039,1.699,.231,WALNUT,"wood")
 q(x,2.488,-8.391,4.904,1.58,.087,"214b48","cloth")
 for t in [-.728,.728]:q(x,2.489+t,-8.332,4.826,.023,.026,BRASS,"metal")
 type(x,2.622,-8.304,"凌 水 广 播 站",.441,"ffdaa1")
 type(x,2.076,-8.302,"L I N G S H U I     R A D I O",.123,"e4b774")
 for k in [-1.,1.]:
  for j in range(5):
   q(x+k*(1.73+j*.098),2.405,-8.299,.054,.139+absf(sin(j*1.3))*.461,.026,WARM,"glow")
 _string(-6.807,-1.742,3.848,3.829,-8.133,.278,18)
func _mic(x,z,k):
 _shade(x,.854,z,.386,.34)
 r(x,.877,z,.095,.062,IRON,"metal")
 r(x,1.018,z,.027,.283,BRASS,"metal")
 for dz in [-.022,.022]:
  rod(x,1.143,z+dz,x+.242*k,1.551,z+dz,.016,IRON)
  rod(x+.242*k,1.556,z+dz,x+.498*k,1.461,z+dz,.016,IRON)
 for c in [Vector2(0.,1.143),Vector2(.242,1.551),Vector2(.498,1.461)]:
  rod(x+c.x*k,c.y,z-.057,x+c.x*k,c.y,z+.058,.038,BRASS,"metal",12)
 rod(x+.498*k,1.46,z,x+.498*k,1.359,z,.031,INK)
 r(x+.498*k,1.251,z,.046,.24,"384245","metal")
 r(x+.498*k,1.23,z,.052,.044,BRASS,"metal")
 o(x+.498*k,1.139,z,.113,.133,.116,"202c30","cloth")
 rod(x+.491*k,1.186,z-.146,x+.491*k,1.186,z-.161,.097,"2229299f","cloth",20)
 rod(x+.411*k,1.198,z-.147,x+.433*k,1.386,z,.009,INK)
func _headset(x,y,z):
 for k in [-1.,1.]:
  rod(x+.091*k,y+.039,z,x+.133*k,y+.039,z,.078,INK,"cloth",14)
  rod(x+.129*k,y+.039,z,x+.156*k,y+.039,z,.055,"445251","metal",14)
  rod(x+.15*k,y+.039,z,x+.151*k,y+.041,z-.102,.013,IRON)
 for i in range(12):
  var a=i*PI/12.;var c=(i+1)*PI/12.
  rod(x+.15*cos(a),y+.045,z-.091-.121*sin(a),x+.15*cos(c),y+.045,z-.091-.121*sin(c),.018,"342e27","cloth")
func _paper(x,y,z,n):
 for j in range(n):
  q(x,y+.001*j+.001,z,.241,.002,.318,PAPER,"paper",false,-.13+j*.1)
 for i in range(8):
  q(x,y+.004+n*.001,z-.113+i*.023,.11+.061*absf(sin(i)),.001,.005,"575d59","paper")
 rod(x-.041,y+.017,z+.113,x+.101,y+.018,z+.097,.006,"5c3226","wood")
func _chair(x,z):
 r(x,.23,z,.046,.446,IRON,"metal")
 r(x,.451,z,.298,.129,"313432","cloth")
 q(x,.787,z-.271,.516,.618,.104,"322d29","cloth")
 q(x,.827,z-.203,.481,.446,.088,"3e3b31","cloth")
 for j in range(5):
  var a=j*TAU/5.
  rod(x,.121,z,x+.284*cos(a),.056,z+.284*sin(a),.024,IRON)
  o(x+.284*cos(a),.052,z+.284*sin(a),.083,.098,.076,IRON,"metal")
 _shade(x,.004,z,1.073,1.02)
 b.block(x,z,.544,.547)
func _power():
 var x=-10.368;var z=2.482
 q(x,.976,z,.513,1.921,1.527,"363938","metal",true)
 q(x+.253,1.519,z,.073,.704,1.372,INK,"metal")
 q(x+.295,1.694,z,.035,.204,1.178,"264549","gloss")
 type(x+.32,1.695,z,"备用电源",.114,"f9d48f",HALF)
 for j in range(4):
  var u=z-.454+j*.304
  q(x+.275,1.34,u,.116,.312,.233,"5f7370","metal")
  q(x+.342,1.343,u,.038,.189,.193,"213533","gloss")
  for i in range(4):q(x+.369,1.285+i*.038,u,.021,.024,.117,"4bedb5" if j!=3 else RED,"glow")
  q(x+.361,.941,u,.172,.283,.258,"ac6833","metal")
  q(x+.454,.954,u,.038,.113,.176,IRON,"metal")
  r(x+.458,.951,u,.028,.061,BRASS,"metal")
 for i in range(8):
  q(x+.271,.156+i*.068,z,.076,.031,1.221,INK,"matte")
 for k in [-1.,1.]:
  rod(x+.281,.771,z+k*.763,x+.211,.019,z+k*1.126,.023,INK)
  rod(x+.211,.019,z+k*1.126,x-.538,.019,z+k*1.216,.023,INK)
  r(x+.143,2.003,z+k*.589,.083,.19,WARM,"glow")
func _archive():
 # Small vinyl and cassette library beside the large arched windows.
 q(.596,.555,6.512,3.571,1.09,.721,"683f2e","wood",true)
 q(.596,1.125,6.47,3.664,.086,.817,MAPLE,"wood")
 var palette=["654633","c89254","9a4d32","9a704a","815147","927851","425953"]
 for i in range(4):
  var x=-.67+i*.841
  q(x,.569,6.149,.777,.91,.067,INK,"matte")
  q(x,.611,6.06,.822,.052,.283,OAK,"wood")
  for k in [-1.,1.]:
   for j in range(15):
    var y=.462+k*.232
    var u=x-.327+j*.047
    var c=palette[rng.randi_range(0,palette.size()-1)]
    q(u,y,6.047,.038,.357,.233,c,"paper")
    q(u,y+.072,5.921,.036,.051,.017,PAPER,"paper")
 for i in range(3):
  var x=.092+i*.342
  q(x,1.376,6.557,.326,.387,.077,palette[i],"paper")
  type(x,1.37,6.508,["冬","日","常"][i],.159,PAPER,PI)
 r(-.764,1.369,6.328,.13,.431,"32524d","gloss")
 r(-.764,1.589,6.328,.123,.065,SILVER,"metal")
 _paper(1.728,1.175,6.392,4)
func _sofa(x,z,w):
 q(x,.287,z,w,.407,.782,"49312b","cloth",true)
 q(x,.661,z-.331,w,.812,.246,"4b3d32","cloth")
 var n=roundi(w/.712)
 for i in range(n):
  var u=x+(i-(n-1)*.5)*(w-.191)/n
  q(u,.517,z+.103,(w-.237)/n,.167,.538,"744836","cloth")
  q(u,.823,z-.201,(w-.237)/n,.483,.198,"733e32","cloth")
 for k in [-1.,1.]:
  q(x+k*(w-.11)*.5,.591,z,.187,.386,.787,"53352a","cloth")
  for t in [-.246,.246]:q(x+k*(w-.254)*.5,.087,z+t,.083,.161,.08,WALNUT,"wood")
func _plant(x,z,h):
 _shade(x,.004,z,1.152,.959)
 b.block(x,z,.551,.545)
 r(x,h*.203,z,h*.211,h*.412,"74412a","tile")
 r(x,h*.397,z,h*.231,h*.095,"aa6538","tile")
 r(x,h*.452,z,h*.212,h*.017,"392f21","matte")
 for i in range(15):
  var a=i*2.399
  var v=h*(.693+.369*(i%5)*.25)
  var u=h*(.268+.093*sin(a*2.43))
  var c="395743" if i%2==0 else "4a694e"
  var p=Vector3(x+u*cos(a),v,z+u*sin(a))
  b.rod(Vector3(x,h*.43,z),p,.009,"294233","wood",6)
  b.rod(p,p+Vector3(cos(a),-.316,sin(a))*h*.144,.047,c,"cloth",8)
var contact:StandardMaterial3D
func _shade(x,y,z,w,d):
 if contact==null:
  contact=StandardMaterial3D.new()
  contact.albedo_color=Color(.014,.019,.023,.763)
  contact.albedo_texture=preload("res://art/contact.png")
  contact.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  contact.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var shape=MeshInstance3D.new()
 shape.mesh=PlaneMesh.new();shape.mesh.size=Vector2(w,d)
 shape.position=Vector3(x,y,z)
 shape.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 shape.material_override=contact
 b.add_child(shape)
