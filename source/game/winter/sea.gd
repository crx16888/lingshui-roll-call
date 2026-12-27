extends RefCounted
# 星海湾 · A fictional viewing pier facing south, toward the Yellow Sea.
# Main bridge reference (2015, DUT Department of Civil Engineering)
# https://civil.dlut.edu.cn/info/1002/1366.htm
# 180 + 460 + 180 m, tower height 114.3 m, 30 m clearance, 45 m approaches.
# The visible shore is brought closer for a 1st-person camera. Coastal terrain,
# viewing deck, street furniture and buildings are an artistic reconstruction.
const SKY=preload("res://winter/sea_sky.gdshader")
const WATER=preload("res://winter/sea_swell.gdshader")
const CLOUD=preload("res://art/cloud.png")
const HALF=PI*.5
const SLATE="36465a"
const STEEL="334352"
const WHITE="d9dbcf"
const NAVY="234354"
const TEAL="3b7274"
const RED="c83f30"
const ORANGE="f9622a"
const HONEY="ffd295"
const WALNUT="975e3e"
var b
var foliage
var rng=RandomNumberGenerator.new()
func _rand(lo,hi):return rng.randf_range(lo,hi)
func _box(x,y,z,w,h,d,c,s="matte",a=0.):
 b.box(Vector3(x,y,z),Vector3(w,h,d),c,false,a,s)
func _dot(x,y,z,w,h,d,c,s="matte"):
 b.ball(Vector3(x,y,z),Vector3(w,h,d),c,s)
func _disc(x,y,z,r,h,c,s="metal",sides=12):
 b.cyl(Vector3(x,y,z),r,h,c,false,s,sides)
func _line(x,y,z,u,v,w,r,c,s="metal",k=8):
 b.rod(Vector3(x,y,z),Vector3(u,v,w),r,c,s,k)
func _sign(x,y,z,content,size,color=WHITE,yaw=0.):
 return b.text(Vector3(x,y,z),content,size,color,yaw)
func _mesh(geo,shader,extra={}):
 var m=MeshInstance3D.new()
 var mat=ShaderMaterial.new()
 mat.shader=shader
 for k in extra:mat.set_shader_parameter(k,extra[k])
 m.mesh=geo.commit() if geo is SurfaceTool else geo
 m.material_override=mat
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(m)
 return m
func build(site,_night:bool):
 b=site;rng.seed=20151030
 b.mark("start",Vector3(-20.,0,8.),-.738)
 b.mark("wave",Vector3(-12.,1.03,.42))
 b.mark("rail",Vector3(0.,1.1,.4))
 b.mark("photo",Vector3(15.03,1.46,6.57))
 for key in ["lin","self","zhao","zhou"]:
  var x={"lin":14.6,"self":15.42,"zhao":13.75,"zhou":16.27}[key]
  var p=Vector3(x,0.,1.62)
  b.mark(key,p,atan2(p.x-15.03,p.z-6.57))
 var grid=PlaneMesh.new()
 grid.size=Vector2(2.,2.)
 grid.subdivide_width=237;grid.subdivide_depth=151
 # Softly filter the high-frequency ripples in the distance. The shared
 # cloud texture is imported without mipmaps for the menus and street kits.
 var map=CLOUD.get_image()
 var water_noise:Texture2D=CLOUD
 if map and not map.is_compressed() and not map.has_mipmaps():
  map.generate_mipmaps()
  water_noise=ImageTexture.create_from_image(map)
 var sea=_mesh(grid,WATER,{"grain":water_noise})
 sea.custom_aabb=AABB(Vector3(-4200.,-3.,-2450.),Vector3(8400.,4.,2451.))
 _bridge()
 _shore()
 foliage=_surface()
 _square()
 # Keep long-distance geometry out of the pier shadow pass.
 b.finish()
 _deck()
 _details()
 _life()
 _mesh(foliage,preload("res://winter/sea_needles.gdshader"),{"grain":CLOUD})
 foliage=null
 b=null

# Called after weather.mount and the player's graphics preferences.
func sunset(weather,camera):
 camera.far=2800.
 var e:Environment=weather.env
 var legacy=RenderingServer.get_current_rendering_method()=="gl_compatibility"
 var mat=ShaderMaterial.new()
 mat.shader=SKY;mat.set_shader_parameter("grain",CLOUD)
 mat.set_shader_parameter("legacy",legacy)
 e.sky.sky_material=mat
 e.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 e.ambient_light_color=Color("e4d9e0")
 e.ambient_light_energy=.79
 e.adjustment_saturation=1.07
 e.adjustment_contrast=1.037
 e.tonemap_exposure=.97
 e.fog_enabled=true;e.fog_light_color=Color("c3a1a7")
 e.fog_density=.00039;e.fog_light_energy=.60
 e.fog_sky_affect=.0;e.fog_sun_scatter=.0
 var sun=weather.sun
 sun.light_color=Color("ffbe7e");sun.light_energy=2.19
 sun.rotation_degrees=Vector3(-12.,155.,0.)
 sun.shadow_opacity=.73
 sun.directional_shadow_max_distance=32.
 for node in sun.get_parent().get_children():
  if node is MultiMeshInstance3D:
   if node.material_override==weather.mat:node.visible=false
   elif legacy and node.multimesh.use_colors:
    var m=node.multimesh
    for i in m.instance_count:m.set_instance_color(i,m.get_instance_color(i).linear_to_srgb())
   if node.material_override!=weather.mat and node.multimesh.instance_count>0:
    if node.multimesh.get_instance_transform(0).origin.length()>100.:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Twin pylons, Y foundations, steel stiffening truss and suspended double deck.
func _bridge():
 var grey="8f929f"
 var truss="65748b"
 var accent="e6c392"
 var z=-645.
 for side in [-1.,1.]:
  var x=230.*side
  _box(x,.7,z,33.,5.,68.,SLATE)
  _box(x,3.9,z,24.,2.,60.,grey)
  for off in [-1.,1.]:
   var zz=z+17.25*off
   _box(x,49.,zz,11.25,93.,10.2,"b7aeaf")
   _box(x,101.,zz,10.88,21.6,9.94,"b6b3b7")
   _box(x,110.,zz,11.28,5.3,10.46,"c9c9bc")
   _box(x,113.28,zz,11.64,.84,10.92,accent,"glow")
   _dot(x,114.64,zz,1.76,1.76,1.76,"ff3427","glow")
   _box(x-3.9,63.,zz+5.242,1.12,97.,.25,"efb077","glow")
   _box(x+3.9,63.,zz+5.242,.97,97.,.25,"ecac81","glow")
   _box(x,72.5,zz+5.219,4.72,54.,.19,truss)
  for y in [25.,64.2,99.]:
   _box(x,y,z,8.1,7.1,36.,grey)
  x=410.*side
  _box(x,1.,z,45.,5.8,55.,"474558")
  _box(x,14.,z,37.8,22.,51.,grey)
  _box(x,25.,z,41.,2.6,52.,SLATE)
  _box(x,34.,z,23.,16.,46.,"9b9aac")
  _box(x,42.,z,24.,1.44,46.5,accent)
  _box(x,12.,z+25.61,12.3,9.,.41,SLATE)
  for k in [-1.,1.]:_dot(x+10.4*k,42.74,z+6.,1.35,2.,1.35,"ffda7a","glow")
 for h in [29.6,39.64]:
  _box(0.,h,z,822.,2.47,34.5,truss)
  _box(0.,h+.48,z+17.52,822.,.91,.51,accent if h>31. else "6791ae","glow")
 for i in 82:
  var d=-410.+i*10.
  var y=29.6 if i%2==0 else 39.64
  _line(d,y,z+17.,d+10.,69.24-y,z+17.,.704,truss,"matte",5)
  if i%2==0:_line(d,29.6,z+17.,d,39.64,z+17.,.59,truss,"matte",5)
 for off in [-1.,1.]:
  var zz=z+off*16.4
  var p=Vector3.ZERO
  for i in 165:
   var x=-410.+5.*i
   var u=absf(x)
   var h=48.2+62.9*pow(u/230.,2.) if u<=230. else 43.1+68.*pow((410.-u)/180.,1.536)
   var q=Vector3(x,h,zz)
   if i>0:b.rod(p,q,.847,"423d54","matte",6)
   if i%2==0:
    _line(x,40.,zz,x,h,zz,.444,"697084","matte",5)
    if off>0.:
     _dot(x,h+.51,zz+.76,1.56,1.51,1.53,"ffce88","glow")
     _box(x,41.46,zz+1.11,.86,3.17,.86,SLATE)
     _dot(x,43.17,zz+1.2,1.46,1.21,1.56,"ffd599","glow")
   p=q
 # Gentle bends and diminishing spans of the approach viaducts.
 for side in [-1.,1.]:
  var p=Vector3(side*410.,39.5,z)
  for i in range(1,24):
   var q=Vector3(side*(410.+45.*i),39.5-i*.963,z+side*285.*smoothstep(.0,23.,float(i)))
   var angle=atan2(p.z-q.z,q.x-p.x)
   var middle=(p+q)*.5
   for gap in [0.,-10.]:
    _box(middle.x,middle.y+gap,middle.z,p.distance_to(q)+.55,2.29,34.,truss,"matte",angle)
   _box(q.x,.46*q.y,q.z,4.76,q.y+1.94,29.,grey)
   _line(p.x,p.y+.4,p.z+16.66,q.x,q.y+.4,q.z+16.66,.6,accent,"glow",5)
   _dot(q.x,q.y+2.4,q.z+16.4,1.77,1.69,1.84,"ffba6b","glow")
   p=q

func _surface():
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 return mesh
func _face(m,a,q,r,tone,uv=Vector2.ONE):
 var normal=(q-a).cross(r-a).normalized()
 var tint=tone.srgb_to_linear()
 m.set_color(tint);m.set_normal(normal)
 m.set_uv(Vector2.ZERO);m.add_vertex(a)
 m.set_uv(Vector2(uv.x,0));m.add_vertex(q)
 m.set_uv(uv);m.add_vertex(r)
func _quad(m,a,q,r,s,tone,uv=Vector2.ONE):
 _face(m,a,q,r,tone,uv)
 m.set_uv(Vector2.ZERO);m.add_vertex(a)
 m.set_uv(uv);m.add_vertex(r)
 m.set_uv(Vector2(0,uv.y));m.add_vertex(s)
func _shore():
 var terrain=_surface()
 # Distant headlands around both ends of the bay. Keep the central horizon open.
 for layer in 3:
  var radius=[1980.,1248.,845.][layer]
  var prev=[]
  var tone=Color(["61657c","45475e","343d4b"][layer])
  for i in 505:
   var a=i*TAU/504.
   var bearing=absf(wrapf(a,-PI,PI))
   var gate=smoothstep(.109+.353*layer,1.39,bearing)
   var detail=cos(a*11.+layer*5.)*.026+sin(a*23.-layer)*.012+cos(a*4.+layer*1.8)*.031
   var amp=clampf(.17-.035*layer+detail+_rand(-.005,.005),.008,.32)
   var x=sin(a);var z=-cos(a)
   var point=Vector3(x,.0,z)*radius
   var y=radius*gate*amp-2.1
   var top=point+Vector3.UP*y
   var mid=point*_rand(.882,.94)+Vector3.UP*(y*_rand(.53,.78)-.4)
   var bot=point*_rand(.72,.775)-Vector3.UP*4.3
   if i>0:
    _quad(terrain,prev[0],top,mid,prev[1],tone*_rand(.88,1.12))
    _quad(terrain,prev[1],mid,bot,prev[2],tone*.641)
   prev=[top,mid,bot]
 _mesh(terrain,preload("res://winter/sea_distance.gdshader"),{"grain":CLOUD})
 _district()
 _rocks()

func _district():
 var facades=_surface()
 # A broken skyline behind the square. Lanes of glass high rises taper
 # toward the approaches instead of encircling the bridge.
 for side in [-1.,1.]:
  for band in range(2):
   var i=0
   while i<58:
    var angle=side*(1.056+i*.037+_rand(-.01,.01))
    i+=1
    if side<0 and absf(angle)>1.45 and absf(angle)<2.041:continue
    var r=(615.-band*218.)*_rand(.876,1.091)
    var p=Vector3(sin(angle)*r,0.,-cos(angle)*r)
    var width=_rand(11.,27.)
    var level=clampf((absf(angle)-1.05)*2.,.25,1.)
    var h=roundf(_rand(24.,143.)*level*(1.-band*.44)/3.45)*3.45
    var tone=Color(["808599","cba78b","83849a","b4abac","817d82","aaa8a2"][i%6])
    _tower(facades,p.x,p.z,width,h,width*.7,tone)
    _box(p.x,h+.536,p.z,width*1.04,1.072,width*.732,"b6ada5")
    if i%4==0:
     _box(p.x,h+2.,p.z,width*.53,3.35,width*.31,SLATE)
    if i%9==0:
     _disc(p.x,h+6.,p.z,.37,11.5,STEEL)
     _dot(p.x,h+11.9,p.z,1.66,1.7,1.66,ORANGE,"glow")
    if i%6==1:
     _box(p.x,h+.12,p.z,width*1.04,.82,width*.861,HONEY,"glow")
  _box(side*511.,-2.51,125.,528.,5.12,920.,SLATE)
  _box(side*135.,-2.76,43.,216.,5.39,84.,"c4b7a2","tile")
 _box(0.,-2.531,152.,482.,4.91,282.,"beb5ae","tile")
 # East headland. A deliberately compressed castle silhouette recalls
 # the familiar cluster of copper roofs below Lianhuashan.
 _box(-325.,12.,86.,94.,29.,254.,"544d57")
 _tower(facades,-329.,105.,47.,68.,146.,Color("b29980"))
 _tower(facades,-316.,65.,44.,64.,86.,Color("ae987e"))
 for i in 13:
  var z=-5.+17.*i
  var x=-311.-_rand(-8.,12.)
  var roof=64.+(21. if i==5 else _rand(-15.,9.))
  var r=8.2 if i%3!=0 else 11.
  _disc(x,roof*.5,z,r,roof,"c3a281","wall",8)
  for j in 10:
   var a=j*TAU/10.
   var xx=x+cos(a)*r
   var zz=z+sin(a)*r
   _box(xx,roof-9.6,zz,2.21,10.72,2.23,"534756")
   _box(xx+.26,roof-8.3,zz,1.682,7.9,1.7,HONEY if j%3 else "554653","glow")
  _disc(x,roof-.24,z,r*1.12,1.43,"e8c998","matte",8)
  var cone=CylinderMesh.new()
  cone.top_radius=.34;cone.bottom_radius=r*1.142;cone.height=r*2.862;cone.radial_segments=8;cone.rings=0
  var cap=MeshInstance3D.new()
  cap.mesh=cone
  cap.position=Vector3(x,roof+cone.height*.5,z)
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color("32505a")
  cap.material_override=mat;b.add_child(cap)
  _disc(x,roof+cone.height+1.2,z,.22,4.2,HONEY,"glow",6)
  _dot(x,roof+cone.height+3.31,z,1.24,1.55,1.24,HONEY,"glow")
 _mesh(facades,preload("res://winter/sea_harbor.gdshader"),{"grain":CLOUD})
func _tower(m,x,z,w,h,d,c):
 var a=Vector3(x-w*.5,0.,z+d*.5)
 var q=Vector3(x+w*.5,0.,z+d*.5)
 var r=Vector3(x+w*.5,0.,z-d*.5)
 var u=Vector3(x-w*.5,0.,z-d*.5)
 var top=Vector3.UP*h
 var uv=Vector2(roundf(w/2.24),roundf(h/3.45))
 var edges=[a,q,r,u]
 for i in 4:
  var first=edges[i]
  var last=edges[(i+1)%4]
  _quad(m,first,last,last+top,first+top,c,uv)
func _rocks():
 var rock=_surface()
 for j in 151:
  var p=Vector3(-49.+j*.65,-1.94,-_rand(.05,1.27))
  _rock(rock,p,Vector3(_rand(.45,1.42),_rand(.43,1.43),_rand(.47,1.23)))
 for set0 in [Vector3(-14.1,1.42,-2.6),Vector3(9.5,1.925,-5.7),Vector3(21.1,1.78,-3.35),Vector3(-2.83,.9,-1.32)]:
  var radius=set0.y
  var p=Vector3(set0.x,-1.91,set0.z)
  for k in 23:
   var angle=k*TAU/23.
   var q=p+Vector3(cos(angle)*1.21,0.,sin(angle)*.874)*radius*_rand(.11,1.186)
   var s=_rand(.19,.729)*radius
   _rock(rock,q,Vector3(s*1.228,s*_rand(.7,1.51),s))
  _rock(rock,p,Vector3(radius*.976,radius*.87,radius*.695))
 for side in [-1.,1.]:
  for k in 67:
   var p=Vector3((32.+k*.87)*side,-2.1,-_rand(2.,8.55))
   var r=_rand(1.32,4.07)
   _rock(rock,p,Vector3(r*.89,_rand(.9,2.41),r))
 var stones=_mesh(rock,preload("res://winter/sea_crag.gdshader"),{"grain":CLOUD})
 stones.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
func _rock(m,p,size):
 var off=_rand(.0,TAU)
 var c=Color(["514b4e","575257","6e6261","655b57","504d52","4d5158"][rng.randi()%6])
 var lean=Vector3(_rand(-.25,.25),0.,_rand(-.244,.244))*size
 var tilt=_rand(-.17,.17)
 var lower=[]
 var width=[]
 for j in 9:width.append(_rand(.876,1.13))
 for level in 4:
  var upper=[]
  var radius=[1.108,.961,.758,.412][level]
  var ratio=[.0,.554,.838,.953][level]
  for j in 9:
   var a=off+j*TAU/9.+_rand(-.081,.076)
   var u=Vector3(cos(a),0.,sin(a))*size
   upper.append(p+u*radius*width[j]*_rand(.914,1.094)+Vector3.UP*size.y*(ratio+tilt*sin(a)*radius+_rand(-.068,.066))+lean*ratio)
  if not lower.is_empty():
   for j in 9:
    var k=(j+1)%9
    _quad(m,lower[j],upper[j],upper[k],lower[k],c*_rand(.91,1.033))
  lower=upper
 var high=p+lean+Vector3.UP*size.y
 for j in 9:_face(m,lower[(j+1)%9],lower[j],high,c*_rand(.85,1.036))

func _square():
 # Two curved granite leaves of 星海广场百年城雕, seen from the promenade.
 # The viewer can turn away from the water and recognise the open book.
 for side in [-1.,1.]:
  var wall=_surface()
  var last=Vector3(0,-.02,31.)
  var first=Vector3.ZERO
  for i in range(1,65):
   var k=i/64.
   var h=pow(k,2.65)*10.71
   var p=Vector3(27.*k*side,h,31.+1.34*k)
   var deep=Vector3(0.,0.,15.23)
   var foot=Vector3(0.,-1.,0.)
   var tone=Color("94847a" if i%2==0 else "908178")
   _quad(wall,foot+Vector3(last.x,0,last.z),foot+Vector3(p.x,0,p.z),p,last,tone)
   _quad(wall,last,p,p+deep,last+deep,Color("c3b4a7"))
   for t in [0.,-.488,-.968]:
    _line(last.x,last.y+t,last.z-.071,p.x,p.y+t,p.z-.071,.091,"ebd1b8","wall",6)
   last=p;first=p+deep
  _quad(wall,Vector3(last.x,-.51,last.z),Vector3(first.x,-.51,first.z),first,last,Color("8c7d76"))
  _mesh(wall,preload("res://winter/sea_masonry.gdshader"),{"grain":CLOUD})
  for j in 11:
   _lamp(side*(5.7+j*4.75),15.44,true)
  for i in 21:
   var x=side*(6.+i*4.86)
   _disc(x,2.12,24.9,.134,4.25,NAVY)
   for k in [-1.,1.]:
    _line(x,3.71,24.9,x+.41*k,4.63,24.9,.047,NAVY)
    _dot(x+.41*k,4.68,24.9,.36,.43,.358,"ffe4b3","glow")
  for k in 20:
   var x=side*_rand(32.,139.)
   var z=_rand(15.,56.)
   _pine(x,z,_rand(4.05,10.4))
  for i in 23:
   var z=25.+i*6.1
   _lamp(side*4.79,z,true)
func _pine(x,z,h):
 _disc(x,h*.401,z,.108,h*.782,"684e43","wood",7)
 for level in 9:
  var p=Vector3(x,h*(.256+.088*level),z)
  var r=h*(.226-level*.0214)
  var top=p+Vector3.UP*h*.217
  var last
  for j in 24:
   var a=TAU*(j+level*.44)/23.
   var tip=p+Vector3(cos(a),_rand(-.23,.19),sin(a))*r*_rand(.644,1.127)
   var tone=Color("32504c")*_rand(.58,1.18)
   if j>0:
    _face(foliage,last,tip,top,tone)
    if (j+level)%6==0:
     var snow=Vector3.UP*.03
     _face(foliage,last+snow,tip+snow,top.lerp(tip,.679)+snow,Color("d9e3ed"))
   last=tip
func _deck():
 # Salt-stained granite and brass set into the pavement.
 _box(0,-1.033,5.97,64.,2.066,12.01,"a3978b","tile")
 _box(0,-1.58,.26,64.25,3.01,1.066,"524f51","brick")
 _box(0,.054,.133,63.9,.126,.311,"787574","wall")
 b.block(0.,.087,61.,.322)
 b.block(0.,10.64,60.,.583)
 for x in [-29.4,29.4]:
  b.block(x,5.36,.36,10.95)
  for z in [.91,2.31,3.71,5.11,6.51,7.91,9.31]:
   _disc(x,.342,z,.139,.68,"534f4f","metal")
   _disc(x,.631,z,.143,.046,HONEY,"glow")
   _disc(x,.614,z,.145,.086,RED,"metal")
   if z<9.:_line(x,.572,z,x,.572,z+1.4,.024,"594d47")
 for i in range(-21,21):
  var x=i*1.5
  _box(x+.75,.003,1.49,1.493,.011,.343,"616269","wall")
  _box(x+.75,.003,7.17,1.491,.012,.461,"6f6962","wall")
  for z in [1.245,1.717,6.849,7.502]:
   _box(x+.75,.006,z,1.495,.012,.026,"b5a18a","metal")
  if i%3==0:
   _box(x,.008,1.49,.223,.015,.22,"403d3d")
   _box(x,.014,1.49,.141,.017,.144,HONEY,"glow")
   _box(x,.009,7.165,.282,.014,.437,"373536")
   for j in 9:_box(x,.021,6.976+.046*j,.275,.013,.016,"797270","metal")
  _box(x,.121,.128,.011,.012,.309,"4f4b4b")
  # Cast metal posts, timber handrail and tension cables.
  _disc(x,.198,.149,.092,.158,"2d3f49")
  _disc(x,.579,.149,.046,.815,NAVY)
  for h in [.279,.933]:
   _disc(x,h,.149,.062,.041,"ad8e61")
  _disc(x,.984,.149,.071,.079,NAVY)
  for h in [.337,.481,.639,.785,.907]:
   _line(x,h,.149,x+1.499,h,.149,.0089,"93918a","metal",5)
  _line(x,1.029,.149,x+1.497,1.029,.149,.049,"835137","wood",12)
  if i%4==1:
   _box(x,.72,.204,.156,.188,.035,NAVY)
   _box(x,.719,.224,.096,.131,.018,"e9bf76","glow")
 for x in [-26.,-15.,-4.,6.,18.4,27.]:
  _lamp(x,8.98)
  b.block(x,8.98,.412,.412)
 for x in [-23.,-9.,1.,11.2,23.]:_bench(x,9.285)
 for i in range(-13,14):
  var x=i*2.26
  _disc(x,.394,10.565,.148,.798,"655f5a","wall")
  _disc(x,.781,10.565,.162,.103,"4b484a","metal")
  _dot(x,.877,10.565,.192,.138,.191,"957548","metal")
  if i<13:
   for j in 8:
    var a=j/8.;var q=(j+1)/8.
    _line(x+a*2.26,.726-.284*sin(a*PI),10.565,x+q*2.26,.726-.284*sin(q*PI),10.565,.017,STEEL,"metal",5)
 for side in [-1.,1.]:
  _box(side*19.31,.018,18.05,12.72,.126,6.29,"89857e","wall")
  for j in 4:
   _pine(side*(12.72+j*4.04),19.39,_rand(6.,7.46))
 for x in [-26.,-8.8,11.2]:
  _journal(x,9.199)
func _journal(x,z):
 # Two paper cups, a closed notebook with an edge bookmark and an instant print.
 var rx=x-.216
 _box(rx,.499,z,.211,.03,.267,"aa5c3e","cloth",-.179)
 _box(rx+.005,.514,z,.204,.023,.259,"f3dec1","paper",-.179)
 _box(rx,.529,z,.212,.006,.267,"604a44","cloth",-.179)
 _box(rx+.013,.531,z-.145,.013,.003,.079,"a43525","cloth",-.179)
 _box(rx+.025,.535,z,.097,.007,.133,"ffebce","paper",-.251)
 _box(rx+.019,.54,z+.006,.083,.003,.102,"345764","gloss",-.251)
 _box(rx+.012,.543,z+.036,.083,.003,.045,"dd9778","paper",-.251)
 _box(rx+.015,.546,z+.029,.048,.003,.014,"64515a","paper",-.251)
 for n in 2:
  var xx=x+.064+n*.138
  var zz=z+.068-n*.073
  _disc(xx,.544,zz,.037,.122,"e4b98b","paper")
  _disc(xx,.545,zz,.039,.064,TEAL if n==0 else RED,"cloth")
  _disc(xx,.611,zz,.043,.014,"ebd9c5","matte")
  _disc(xx,.622,zz,.038,.014,"cfc3b9","matte")
  _disc(xx,.633,zz+.028,.005,.004,STEEL)
func _lamp(x,z,far=false):
 _disc(x,.066,z,.312,.145,"716768","wall")
 _disc(x,.391,z,.201,.62,STEEL)
 _disc(x,.773,z,.14,.29,NAVY)
 _disc(x,2.46,z,.072,3.47,NAVY)
 for y in [.61,.853,3.51,4.11]:_disc(x,y,z,.102,.065,"b48d54")
 for side in [-1.,1.]:
  var xx=x+.67*side
  _line(x,3.64,z,xx,4.31,z,.032,NAVY)
  _line(x,4.18,z,xx,4.308,z,.048,NAVY)
  _disc(xx,4.326,z,.168,.092,NAVY)
  _dot(xx,4.545,z,.389,.467,.38,"ffda9d","glow")
  _disc(xx,4.752,z,.182,.062,NAVY)
  _disc(xx,4.838,z,.055,.141,"b88e50")
 if not far:
  b.light(Vector3(x,4.21,z),"ffc88f",2.22,7.2)
 _dot(x,4.363,z,.185,.278,.186,"be9364","metal")
func _bench(x,z):
 b.block(x,z,2.234,.67)
 for side in [-1.,1.]:
  var xx=x+.857*side
  for t in [-1.,1.]:
   _box(xx,.21,z+.217*t,.065,.411,.08,NAVY,"metal")
   _box(xx,.028,z+.217*t,.118,.046,.134,SLATE)
  _box(xx,.406,z,.062,.091,.646,NAVY)
  _line(xx,.274,z+.227,xx,.984,z+.393,.038,STEEL)
  _line(xx,.463,z-.219,xx,.648,z-.163,.028,NAVY)
  _line(xx,.648,z-.163,xx,.648,z+.296,.03,NAVY)
  _box(xx,.669,z+.063,.068,.035,.511,WALNUT,"wood")
 for j in 6:_box(x,.458,z-.273+.097*j,2.137,.052,.088,WALNUT,"wood")
 for j in 4:
  _box(x,.588+.118*j,z+.254+.027*j,2.141,.105,.041,WALNUT,"wood")
  for side in [-1.,1.]:_dot(x+.855*side,.59+.118*j,z+.221+.027*j,.02,.02,.014,"b5935d","metal")
func _details():
 for x in [-24.,-12.,9.,24.]:_buoy(x)
 _info()
 _tripod()
 _viewfinder(2.25)
 _rose(-5.875,4.416)
 _rose(19.49,4.445)
 for x in [-23.8,19.]:_board(x)
func _buoy(x):
 _box(x,.74,.227,.426,.129,.116,"593f37","wood")
 _box(x,.794,.262,.145,.653,.073,"693741","metal")
 for j in 56:
  var a=j*TAU/56.-.014;var z=(j+1)*TAU/56.+.014
  var c=WHITE if j%14 in [5,6,7,8] else ORANGE
  _line(x+.303*cos(a),.756+.303*sin(a),.348,x+.303*cos(z),.756+.303*sin(z),.348,.075,c,"gloss",16)
  var ra=.395+.027*cos(a*4.)
  var rz=.395+.027*cos(z*4.)
  _line(x+ra*cos(a),.756+ra*sin(a),.353,x+rz*cos(z),.756+rz*sin(z),.353,.011,"f3dbac","cloth",6)
 for j in range(7,56,14):
  var a=j*TAU/56.
  _line(x+.315*cos(a),.756+.315*sin(a),.339,x+.376*cos(a),.756+.376*sin(a),.361,.03,ORANGE)
 _box(x,.237,.299,.432,.126,.029,RED,"metal")
 _sign(x,.234,.319,"救 生 圈",.068,"fff4dc")
func _info():
 # Main elevation etched on the plaque and number plate.
 _box(0.,.666,.267,1.606,.534,.068,"aa8053","metal")
 _box(0.,.666,.306,1.573,.506,.023,NAVY)
 _sign(0.,.823,.324,"星 海 湾 跨 海 大 桥",.104,"ffe5ad")
 _sign(0.,.703,.324,"大连理工大学设计   ·   主跨 460 m",.052)
 for x in [-.373,.0,.373]:_sign(x,.489,.324,"460 m" if x==0. else "180 m",.029,"e4cc9e")
 for x in [-.266,.266]:_box(x,.583,.327,.013,.116,.007,"e2cb98")
 _box(0.,.546,.327,.967,.005,.007,WHITE)
 for k in 32:
  var x=-.48+.03*k
  var y=minf(.48,x+.03)
  _line(x,_cable(x),.328,y,_cable(y),.328,.0028,HONEY,"metal",4)
 for x in [-.756,.756]:
  for y in [.451,.877]:_dot(x,y,.321,.019,.019,.012,"aa8053")
func _cable(x):
 return .567+.064*pow(x/.266,2.) if absf(x)<.266 else .546+.085*pow(maxf(.0,.48-absf(x))/.214,1.35)
func _tripod():
 var x=15.03;var z=6.57
 b.block(x,z,.69,.69)
 for j in 3:
  var a=TAU*j/3.
  var dx=sin(a)*.374;var dz=cos(a)*.374
  _line(x,.926,z,x+dx,.043,z+dz,.013,SLATE)
  _line(x,.925,z,x+.53*dx,.456,z+.53*dz,.02,STEEL)
  _line(x,.544,z,x+.74*dx,.269,z+.74*dz,.01,NAVY)
  _disc(x+dx,.032,z+dz,.029,.062,STEEL)
 _disc(x,.925,z,.049,.096,SLATE)
 _disc(x,.902,z,.015,.824,NAVY)
 _disc(x,1.326,z,.044,.095,STEEL)
 _box(x,1.419,z+.094,.204,.137,.101,"2b3035","cloth")
 _box(x,1.487,z+.094,.211,.037,.103,"877c70","metal")
 _line(x,1.428,z+.051,x,1.428,z+.006,.052,"202637","metal",16)
 _line(x,1.428,z+.01,x,1.428,z+.004,.041,"43687a","gloss",16)
 _box(x,1.416,z+.149,.149,.098,.01,"435463","glass")
 _box(x,1.419,z+.156,.137,.079,.003,"8fb3b1","glow")
 _dot(x+.071,1.474,z+.036,.014,.016,.014,"ff352d","glow")
func _viewfinder(x):
 var z=.773
 b.block(x,z,.485,.47)
 _disc(x,.035,z,.288,.068,STEEL)
 _disc(x,.632,z,.083,1.241,NAVY)
 for y in [.111,1.074,1.201]:_disc(x,y,z,.124,.044,"ac8a5c")
 for s in [-1.,1.]:
  _box(x+.193*s,1.33,z,.039,.31,.096,"a8834f","metal")
  _line(x+.186*s,1.465,z,x+.226*s,1.465,z,.066,NAVY)
  var xx=x+.08*s
  _line(xx,1.486,z-.227,xx,1.443,z+.119,.082,"a68c62","metal",12)
  _line(xx,1.496,z-.254,xx,1.484,z-.19,.089,NAVY,"metal",12)
  _line(xx,1.445,z+.112,xx,1.43,z+.178,.037,SLATE)
 _box(x,1.263,z,.42,.062,.081,"a18b59","metal")
 _box(x,1.468,z,.36,.084,.077,"8f754e","metal")
func _board(x):
 var z=8.21
 b.block(x,z,1.89,.186)
 for v in [-.797,.797]:
  _box(x+v,.918,z,.065,1.826,.09,STEEL)
  _box(x+v,.091,z,.218,.181,.237,"877f75","wall")
 _box(x,1.45,z,1.935,.754,.151,"ac8a61","wood")
 for side in [-1.,1.]:
  var a=.0 if side>0 else PI
  _box(x,1.45,z+side*.075,1.899,.721,.036,NAVY)
  _sign(x,1.571,z+side*.097,"星 海 广 场",.206,"f9dfb6",a)
  _sign(x,1.369,z+side*.097,"XINGHAI   SQUARE",.066,WHITE,a)
  _sign(x,1.188,z+side*.097,"百年城雕     /     海滨步道     /     星海湾",.057,"e19b6c",a)
func _rose(x,z):
 # Inlaid compass medallions. South points toward the sea in this scene.
 for j in 48:
  var a=TAU*j/48.;var q=TAU*(j+1)/48.
  var d=.993 if j%3==0 else 1.07
  _line(x+cos(a)*1.12,.005,z+sin(a)*1.12,x+cos(q)*1.12,.005,z+sin(q)*1.12,.018,"a57b45","metal",6)
  _line(x+d*cos(a),.005,z+d*sin(a),x+cos(a)*1.1,.005,z+sin(a)*1.1,.012,"614c3e","metal",6)
  if j%6==0:
   var reach=.83 if j%12==0 else .47
   for side in [-1.,1.]:
    _line(x+cos(a+side*HALF)*.169,.005,z+sin(a+side*HALF)*.169,x+cos(a)*reach,.005,z+sin(a)*reach,.014,"75583a","metal",6)
 for i in 4:
  var a=i*HALF
  var t=_sign(x+cos(a)*.926,.022,z+sin(a)*.926,["W","N","E","S"][i],.094,"433734")
  t.rotation.x=-HALF


func _life():
 _flock()
 _ferry()
 for x in [-25.75,-22.23,-16.7,-14.2,-11.35,-8.39,-2.02,5.88,6.4,11.42,17.61,20.64,20.99,25.77]:
  _perch(x,1.075,.149,1. if x>0. else -1.)
 for x in [-19.85,-16.41,-15.65,10.73,11.74,22.41,23.04]:
  _perch(x,.0,_rand(1.075,2.255),1. if x>0. else -1.)
func _perch(x,y,z,s):
 var ivory="e6e7e4"
 var orange="f28037"
 var tip="263048"
 # Standing gulls on the rail, made at life size.
 for t in [-1.,1.]:
  var zz=z+t*.036
  _line(x,y+.009,zz,x-.014*s,y+.129,zz,.007,orange)
  _line(x-.018*s,y+.011,zz,x+.048*s,y+.006,zz,.008,orange)
 _dot(x,y+.153,z,.317,.164,.143,ivory)
 _dot(x+.086*s,y+.206,z,.147,.157,.119,ivory)
 _dot(x+.128*s,y+.257,z,.118,.113,.104,"fff7eb")
 _line(x+.163*s,y+.257,z,x+.232*s,y+.249,z,.013,orange)
 _line(x+.177*s,y+.264,z,x+.235*s,y+.259,z,.009,"e68743")
 _dot(x+.229*s,y+.248,z,.018,.02,.02,RED)
 for t in [-1.,1.]:
  _dot(x+.147*s,y+.267,z+.048*t,.011,.011,.009,"1b222b")
  _dot(x+.106*s,y+.247,z+.047*t,.016,.016,.007,"4f505d")
  _dot(x-.045*s,y+.171,z+.051*t,.261,.104,.059,"8492a2")
  for j in 4:
   _line(x-(.041+j*.012)*s,y+.176-j*.012,z+.078*t,x-(.108+j*.014)*s,y+.153-j*.005,z+.067*t,.0033,"53657d","matte",5)
  _dot(x+.152*s,y+.269,z+.052*t,.0035,.0035,.0023,"ffffff","glow")
  _line(x-.113*s,y+.177,z+.051*t,x-.226*s,y+.162,z+.021*t,.019,tip)
  _line(x-.141*s,y+.191,z+.047*t,x-.179*s,y+.18,z+.061*t,.008,WHITE)
 _line(x-.059*s,y+.153,z,x-.239*s,y+.148,z,.026,WHITE)
func _flock():
 var v=_surface()
 var body=Color("ece2d1")
 var upper=Color("bebbc1")
 var gray=Color("9aa0b2")
 var black=Color("333240")
 var bill=Color("d67d4c")
 for s in [-1.,1.]:
  var root=Vector3(.012*s,.015,.066)
  var hip=Vector3(.024*s,0.,-.118)
  var joint=Vector3(.318*s,.035,.121)
  var elbow=Vector3(.364*s,.023,-.085)
  var wrist=Vector3(.499*s,.029,.039)
  var bend=Vector3(.511*s,.008,-.123)
  var end=Vector3(.681*s,-.034,-.157)
  _quad(v,root,hip,elbow,joint,upper)
  _quad(v,joint,elbow,bend,wrist,gray)
  _face(v,wrist,end,bend,black)
  _face(v,bend,elbow,Vector3(.604*s,.0,-.151),black)
  var tail=Vector3(.073*s,.0,-.241)
  _face(v,hip,tail,Vector3(0.,.019,-.226),body)
  _face(v,hip,Vector3(0.,.014,-.133),Vector3(0.,.019,-.226),body)
  var brow=Vector3(.026*s,.059,.202)
  var throat=Vector3(.03*s,-.018,.165)
  var rib=Vector3(.059*s,.0,.016)
  var base=Vector3(0.,-.061,.023)
  _quad(v,root,rib,throat,brow,body)
  _face(v,base,throat,rib,body)
  _face(v,base,rib,Vector3(.0,.0,-.181),body)
  _face(v,brow,throat,Vector3(.0,.018,.263),bill)
 _quad(v,Vector3(.035,.017,.18),Vector3(.029,.015,-.211),Vector3(-.029,.016,-.211),Vector3(-.035,.017,.18),body)
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_custom_data=true;m.use_colors=true;m.mesh=v.commit();m.instance_count=31
 for i in m.instance_count:
  m.set_instance_transform(i,Transform3D.IDENTITY)
  m.set_instance_color(i,Color.WHITE)
  var offset=_rand(.0,1.) if i>=7 else _rand(.41,.59)
  m.set_instance_custom_data(i,Color(offset,_rand(.054,1.),_rand(.0,1.),_rand(.0,1.)))
 var f=MultiMeshInstance3D.new()
 f.multimesh=m
 var wing=ShaderMaterial.new()
 wing.shader=preload("res://winter/sea_gull.gdshader")
 f.material_override=wing
 f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 f.custom_aabb=AABB(Vector3(-62.,.0,-139.),Vector3(124.,27.,134.))
 b.add_child(f)
var ferry_layer=.0
func _panel(m,x,y,w,h,c):
 ferry_layer+=.024
 var p=Vector3(x-w*.5,y-h*.5,ferry_layer)
 var q=Vector3(w,0.,0.)
 var r=Vector3(0.,h,0.)
 _quad(m,p,p+q,p+q+r,p+r,Color(c))
func _ferry():
 ferry_layer=.0
 var m=_surface()
 var bright="ffe6ba"
 var navy="273748"
 var sand="d9c2a6"
 _quad(m,Vector3(-6.,-.57,0),Vector3(6.45,-.57,0),Vector3(6.45,1.47,0),Vector3(-7.821,1.72,0),Color(navy))
 _panel(m,-.238,1.411,13.41,.29,"cb4e36")
 _panel(m,.12,2.188,9.77,1.314,sand)
 _panel(m,.115,2.997,10.689,.322,"ae927f")
 _panel(m,.153,2.883,10.69,.175,bright)
 _panel(m,-2.821,3.492,3.048,1.292,sand)
 _panel(m,-2.883,3.681,2.84,.587,navy)
 _panel(m,-2.811,4.161,3.633,.201,bright)
 _panel(m,-1.568,4.895,.102,3.692,navy)
 _panel(m,-1.534,5.652,1.656,.083,navy)
 _panel(m,-1.612,6.743,.221,.241,"ff885a")
 _panel(m,3.888,3.693,.795,1.156,navy)
 _panel(m,4.946,3.862,.658,1.52,navy)
 for j in 9:_panel(m,j*1.026-4.09,2.276,.811,.733,"eab36f" if j in [4,7] else "4b5866")
 var craft=_mesh(m,preload("res://winter/sea_ferry.gdshader"))
 craft.custom_aabb=AABB(Vector3(-277.,-3.,-115.),Vector3(554.,12.,23.))
