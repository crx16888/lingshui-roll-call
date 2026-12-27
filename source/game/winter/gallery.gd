extends "res://winter/sea.gd"
# 风从海上来 · A temporary seafront exhibition. The light station, gate,
# coffee pavilion, prints and lanterns are an original setting on an imagined
# pier. World origin and all portraits use a common floor at y = 0.
const OAK="86442b"
const CEDAR="a56841"
const COPPER="bc844b"
const BRASS="d9b076"
const CREAM="ffefdf"
const COAL="1c3038"
const BONE="e9d9c5"
const BLUE="1d4c56"
const WINE="ab382a"
const GLASS=preload("res://winter/gallery_glass.gdshader")
const GLOW=preload("res://winter/gallery_lights.gdshader")
const FLOORS=preload("res://winter/gallery_planks.gdshader")
const BEAM=preload("res://winter/gallery_beacon.gdshader")
const IMAGES=[
 preload("res://winter/street_sky.webp"),
 preload("res://art/field1.jpg"),
 preload("res://winter/street_autumn.webp"),
 preload("res://art/field4.jpg"),
 preload("res://art/field6.jpg"),
 preload("res://winter/street_lakeside.webp"),
 preload("res://art/field0.jpg"),
 preload("res://art/field7.jpg"),
 preload("res://art/field2.jpg")]
const PRINTS=["凌水上空","彩虹桥","银杏路","中心体育场","伯川图书馆","湖畔","主楼广场","图书馆前","清晨"]
const LENS=Vector3(-2.39,1.30,8.0)
const PLACES={"lin":Vector3(-10.,0.,2.84),"shen":Vector3(.0,0.,3.10),"tang":Vector3(10.6,0.,4.72)}
const TOWER=Vector3(-22.,.0,-13.5)
var light_points=[]
var depth_marks=[]
var art_cache={}
func view(which):
 # Calling code can cut to any of these compositions, or leave the camera free.
 match which:
  "lin":return [Vector3(-9.22,1.171,5.61),Vector3(-10.27,1.126,2.84),52.7]
  "shen":return [Vector3(-.35,1.274,5.665),Vector3(.168,.927,3.1),44.4]
  "tang":return [Vector3(8.52,1.14,6.618),Vector3(10.914,1.062,4.723),44.]
  "frame","photo":return [LENS,Vector3(-4.57,1.31,2.5),43.5]
  "tripod":return [Vector3(-1.22,1.648,9.822),Vector3(-2.39,1.197,8.18),47.]
  "lamp":return [Vector3(-16.27,1.479,1.426),Vector3(-18.36,4.233,-13.8),50.]
  "cafe":return [Vector3(6.14,1.82,9.2),Vector3(14.85,1.611,5.),60.]
  "exhibit":return [Vector3(-.30,1.53,7.19),Vector3(2.78,1.363,11.67),50.]
  "poster":return [Vector3(-12.57,1.61,11.02),Vector3(-9.1,1.511,2.55),54.]
  _:return [Vector3(-14.,1.64,12.1),Vector3(-10.011,1.762,1.3),60.]
func close_view(which):
 match which:
  "lin":return [Vector3(-9.655,1.556,4.054),Vector3(-10.089,1.409,2.84),35.]
  "shen":return [Vector3(-.216,1.565,4.39),Vector3(.079,1.421,3.1),35.]
  "tang":return [Vector3(9.62,1.561,5.689),Vector3(10.677,1.398,4.72),34.]
  _:return view(which)
func sunset(weather,camera):
 super.sunset(weather,camera)
 var env=weather.env
 env.ambient_light_color=Color("d7c8da")
 env.ambient_light_energy=.749
 env.glow_intensity=.695
 env.glow_strength=.75
 env.tonemap_exposure=.973
 weather.sun.light_color=Color("ffb37b")
 weather.sun.light_energy=1.44
 weather.sun.shadow_opacity=.79
 weather.sun.directional_shadow_max_distance=33.

# Super.build supplies the ocean, bridge, coastal headlands and distant square.
func _deck():
 light_points.clear();depth_marks.clear();art_cache.clear()
 b.marks.clear();b.angles.clear()
 var spawn=view("start")
 var delta=spawn[1]-spawn[0]
 for key in ["start","spawn"]:
  b.mark(key,Vector3(-14.,0.,12.1),atan2(-delta.x,-delta.z))
 for key in PLACES:
  var q=PLACES[key]-view(key)[0]
  b.mark(key,PLACES[key],atan2(q.x,q.z))
 b.mark("frame",Vector3(-4.57,0.,2.5),.0)
 b.mark("photo",LENS)
 b.mark("tripod",Vector3(-2.39,1.22,8.12))
 for j in 4:
  var p=Vector3(-5.74+.78*j,0.,2.5)
  var d=p-LENS
  b.mark(["lin_photo","shen_photo","tang_photo","self_photo"][j],p,atan2(d.x,d.z))
 b.mark("beacon",Vector3(-17.85,.962,.75))
 b.mark("guestbook",Vector3(12.45,1.04,5.916))
 b.mark("prints",Vector3(1.99,1.46,11.52))
 var planks=PlaneMesh.new()
 planks.size=Vector2(45.,16.)
 var plane=_mesh(planks,FLOORS,{"grain":CLOUD})
 plane.position=Vector3(0.,0.,8.)
 _box(.0,-.328,8.,45.,.634,16.,"673933","wood")
 _box(.0,-1.432,.131,45.,1.597,.262,"46414b","wall")
 _box(.0,-.121,17.95,45.,.226,4.,"ad9a85","tile")
 _box(.0,.011,.18,45.,.034,.359,COAL,"metal")
 b.block(0.,.084,45.,.249)
 b.block(0.,15.92,45.,.207)
 for side in [-1.,1.]:b.block(side*22.398,8.,.206,16.03)
 _cordon(Vector3(-22.406,0.,.143),Vector3(22.406,0.,.143),22)
 for x in [-22.406,22.406]:_cordon(Vector3(x,0.,.143),Vector3(x,0.,15.88),8)
 _cordon(Vector3(-22.406,0.,15.88),Vector3(22.406,0.,15.88),22)
 for z in [.62,15.396]:
  _box(0.,.002,z,44.8,.005,.032,"b3946f","metal")
  _box(0.,.005,z+.039,44.8,.008,.012,"c6aa7c","metal")
 for i in range(-10,11):
  for z in [.842,15.079]:
   var x=i*2.036
   _disc(x,.008,z,.072,.016,COAL)
   _disc(x,.016,z,.045,.009,HONEY,"glow")
 for x in [-19.,-10.5,-1.5,7.5,16.5]:
  for z in [1.16,14.64]:
   _box(x,.007,z,.264,.012,.144,"825435","metal")
   for j in range(7):_box(x-.107+.036*j,.014,z,.021,.006,.112,"352e2c","metal")
func _cordon(p0,p1,reps):
 var diff=p1-p0
 for j in reps+1:
  var p=p0+diff*float(j)/reps
  _disc(p.x,.514,p.z,.083,1.068,OAK,"wood",12)
  _disc(p.x,.133,p.z,.114,.225,COAL)
  _disc(p.x,.228,p.z,.12,.032,COPPER)
  _disc(p.x,1.058,p.z,.103,.072,COAL)
  _disc(p.x,1.094,p.z,.093,.024,BRASS)
  for y in [.36,.78,.857]:_disc(p.x,y,p.z,.091,.038,"c1a783","cloth")
  if j%3==2:
   _disc(p.x,1.144,p.z,.06,.082,HONEY,"glow")
   _disc(p.x,1.201,p.z,.088,.025,COAL)
   _aura(Vector3(p.x,1.137,p.z),.447)
  if j<reps:
   var q=p+diff/reps
   _rope(p+Vector3.UP*.852,q+Vector3.UP*.852,.236,.023,"d0ad7c")
   _rope(p+Vector3.UP*.361,q+Vector3.UP*.361,.115,.016,"967759")
func _rope(p,q,dip,r,c):
 var last=p
 for i in range(1,10):
  var u=i/9.
  var here=p.lerp(q,u)-Vector3.UP*(dip*4.*u*(1.-u))
  b.rod(last,here,r,c,"cloth",7)
  last=here
func _aura(p,s,c="ffd495"):
 light_points.append([Transform3D(Basis.from_scale(Vector3.ONE*s),p),Color(c).srgb_to_linear()])
func _contact(x,z,w,d,shade=.412,angle=.0):
 depth_marks.append([Transform3D(Basis(Vector3.UP,angle)*Basis.from_scale(Vector3(w,1.,d)),Vector3(x,.006,z)),Color(.0,.0,.0,shade)])
func _instances(arr,geo,mat):
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D;m.use_colors=true;m.mesh=geo
 m.instance_count=arr.size()
 for i in arr.size():
  m.set_instance_transform(i,arr[i][0]);m.set_instance_color(i,arr[i][1])
 var node=MultiMeshInstance3D.new()
 node.multimesh=m;node.material_override=mat
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(node)
func _finish_instances():
 var glints=ShaderMaterial.new()
 glints.shader=GLOW
 _instances(light_points,QuadMesh.new(),glints)
 var shadow=StandardMaterial3D.new()
 shadow.albedo_texture=preload("res://art/contact.png")
 shadow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shadow.vertex_color_use_as_albedo=true
 shadow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 shadow.cull_mode=BaseMaterial3D.CULL_DISABLED
 var pad=PlaneMesh.new();pad.size=Vector2.ONE
 _instances(depth_marks,pad,shadow)
func _details():
 _tower_house()
 _strings()
 _booth()
 _exhibition()
 _studio()
 _furniture()
 _finish_instances()
func _life():
 _flock();_ferry()
 for x in [-19.44,-17.812,-8.102,2.038,10.182,12.22,18.33]:
  _perch(x,1.106,.144,1. if x<0. else -1.)

func _frustum(x,y,z,r0,r1,h,c,sides=38):
 var geometry=CylinderMesh.new()
 geometry.bottom_radius=r0;geometry.top_radius=r1
 geometry.height=h;geometry.radial_segments=sides;geometry.rings=0
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(c);mat.roughness=.654
 var item=MeshInstance3D.new()
 item.mesh=geometry;item.material_override=mat;item.position=Vector3(x,y,z)
 b.add_child(item)
func _tower_house():
 var x=TOWER.x
 var z=TOWER.z
 var chalk="f8f3de"
 var scarlet="cc312a"
 var lead="253443"
 var m=_surface()
 for i in 53:
  var a=i*TAU/53.
  var r=_rand(3.1,5.72)
  var p=Vector3(x+cos(a)*r,-2.19,z+sin(a)*r)
  _rock(m,p,Vector3(_rand(1.2,2.1),_rand(1.05,2.27),_rand(1.09,2.37)))
 var stones=_mesh(m,preload("res://winter/sea_crag.gdshader"),{"grain":CLOUD})
 stones.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 _disc(x,-1.00,z,4.34,2.74,"676468","brick",32)
 _disc(x,.381,z,4.41,.213,"857c74","wall",32)
 _disc(x,.486,z,4.288,.142,"b2a58d","wall",32)
 for i in 28:
  var a=i*TAU/28.;var q=(i+1)*TAU/28.
  _disc(x+cos(a)*4.1,.984,z+sin(a)*4.1,.048,.864,lead)
  if i in [6,7]:continue
  for h in [.907,1.392]:
   _line(x+cos(a)*4.1,h,z+sin(a)*4.1,x+cos(q)*4.1,h,z+sin(q)*4.1,.028,lead)
 # Tapered, alternating masonry bands, a service gallery, guard rail,
 # Fresnel barrel, storm vane and flagstaff.
 _disc(x,.731,z,2.096,.37,lead,"metal",36)
 _disc(x,1.021,z,1.986,.34,"b5aba0","wall",36)
 for i in 4:
  _frustum(x,1.929+i*1.54,z,1.882-.17*i,1.712-.17*i,1.54,chalk if i%2==0 else scarlet)
 _disc(x,7.346,z,1.292,.197,scarlet,"wall",36)
 _frustum(x,7.62,z,1.283,1.748,.39,lead)
 _disc(x,7.843,z,1.866,.159,chalk,"wall",34)
 _disc(x,7.951,z,1.925,.103,scarlet,"metal",38)
 for i in 24:
  var a=i*TAU/24.;var q=(i+1)*TAU/24.
  var u=x+cos(a)*1.787;var v=z+sin(a)*1.787
  _disc(u,8.404,v,.027,.812,lead)
  for h in [8.373,8.822]:_line(u,h,v,x+cos(q)*1.787,h,z+sin(q)*1.787,.025,lead)
 _disc(x,8.33,z,1.017,.676,chalk,"matte",20)
 _disc(x,8.692,z,1.082,.102,lead,"metal",20)
 for i in 12:
  var a=TAU*i/12.
  _disc(x+cos(a)*.961,9.23,z+sin(a)*.961,.038,1.02,lead)
 for j in 8:_disc(x,8.857+j*.1,z,.443+sin(j*.448)*.126,.086,"ffd789","glow",20)
 _aura(Vector3(x,9.208,z),6.23,"ffbc79")
 _aura(Vector3(x,9.214,z),2.37,"fff2c7")
 _disc(x,9.779,z,1.165,.139,lead,"metal",24)
 _frustum(x,10.192,z,1.223,.237,.717,scarlet,24)
 _disc(x,10.614,z,.205,.178,lead)
 _disc(x,11.081,z,.037,.938,lead)
 _dot(x,11.539,z,.17,.172,.175,BRASS,"glow")
 var cone=_surface()
 for j in 16:
  var u=j*TAU/16.;var v=(j+1)*TAU/16.
  var a=Vector3(.34,cos(u)*.268,sin(u)*.268)
  var q=Vector3(41.,cos(u)*3.896,sin(u)*3.896)
  var r=Vector3(41.,cos(v)*3.896,sin(v)*3.896)
  var o=Vector3(.34,cos(v)*.268,sin(v)*.268)
  _quad(cone,a,q,r,o,Color.WHITE)
 var flash=_mesh(cone,BEAM)
 flash.position=Vector3(x,9.219,z)
 flash.custom_aabb=AABB(Vector3(-42.,-4.,-42.),Vector3(84.,8.,84.))
 for j in 3:
  for a in [-.911,.0,.911,1.822]:
   var r=1.737-j*.165
   var dx=x+r*sin(a);var dz=z+r*cos(a)
   _box(dx,3.081+j*1.613,dz,.413,.76,.118,lead,"metal",a)
   _box(dx+.069*sin(a),3.081+j*1.613,dz+.069*cos(a),.315,.616,.038,"ffd08c","glow",a)
   _box(dx+.098*sin(a),3.081+j*1.613,dz+.098*cos(a),.044,.716,.035,lead,"metal",a)
   _box(dx+.097*sin(a),3.19+j*1.613,dz+.097*cos(a),.366,.046,.035,lead,"metal",a)
 _box(x,1.79,z+1.917,1.093,1.953,.274,lead,"wood")
 _box(x,1.784,z+2.094,.901,1.768,.112,TEAL,"wood")
 _box(x,2.111,z+2.158,.541,.578,.041,"ffb177","glow")
 _box(x,2.979,z+1.851,1.71,.115,.943,lead,"metal")
 for j in 3:_box(x,.626+j*.084,z+2.658-.225*j,1.267,.136,.342,"958473","wall")
 # A narrow causeway joins the light to the other end of the pier.
 for j in 18:
  var p=-9.54+.541*j
  _box(x,.24,p,1.879,.193,.536,"7a6353","wood")
  if j%3!=0:continue
  for side in [-1.,1.]:
   _disc(x+side*.893,-.919,p,.097,3.856,COAL)
   _disc(x+side*.893,1.055,p,.11,.136,HONEY,"glow")
   if j<15:_line(x+side*.893,.91,p,x+side*.893,.91,p+1.623,.034,COAL)
 _buoy(-20.367)
 _buoy(20.369)

func _strings():
 var posts=[-20.58,-13.16,-7.39,-2.68,3.92,9.41,16.53,21.104]
 for j in posts.size():
  var x=posts[j]
  var h=3.34+.113*sin(x)
  var z=.816 if j!=5 else .955
  _mast(x,z,h)
  if j>0:
   var prev=posts[j-1]
   _wire(Vector3(prev,3.34+.113*sin(prev),.955 if j==6 else .816),Vector3(x,h,z),.672,12)
 for pair in [[-20.58,.816,-20.58,14.22],[-20.58,14.22,-9.42,14.22],[-9.42,14.22,2.92,14.22],[2.92,14.22,10.91,14.22],[10.91,14.22,20.43,14.22]]:
  var p=Vector3(pair[0],3.5,pair[1]);var q=Vector3(pair[2],3.5,pair[3])
  _mast(q.x,q.z,q.y)
  _wire(p,q,.793,19)
 for pair in [[-13.16,-9.42],[-2.68,2.92],[9.41,10.91],[21.104,20.43]]:
  _wire(Vector3(pair[0],3.357,.817),Vector3(pair[1],3.501,14.22),.594,26)
func _mast(x,z,h):
 b.block(x,z,.187,.187)
 _contact(x,z,.485,.485)
 _disc(x,.121,z,.131,.234,COAL)
 _disc(x,.242,z,.136,.029,COPPER)
 _disc(x,h*.5,z,.044,h+.05,COAL)
 _disc(x,h+.064,z,.066,.131,COPPER)
 _dot(x,h+.176,z,.132,.156,.132,HONEY,"glow")
 _aura(Vector3(x,h+.176,z),.84)
 for y in [.89,.94,.99,1.04]:_disc(x,y,z,.051,.043,"ac8357","cloth")
func _wire(p,q,dip,steps):
 var last=p
 for j in range(1,steps+1):
  var a=j/float(steps)
  var pos=p.lerp(q,a)-Vector3.UP*(4.*a*(1.-a)*dip)
  b.rod(last,pos,.0095,COAL,"matte",5)
  last=pos
  if j>=steps:continue
  var tilt=.039*sin(pos.x*2.1)
  var d=_rand(.057,.118)
  _line(pos.x,pos.y,pos.z,pos.x+tilt,pos.y-d,pos.z,.008,COAL,"matte",5)
  _disc(pos.x+tilt,pos.y-d,pos.z,.033,.063,COAL,"matte",7)
  var c="ffca78" if j%3 else "ffefac"
  _dot(pos.x+tilt,pos.y-d-.069,pos.z,.099,.131,.099,c,"glow")
  _aura(Vector3(pos.x+tilt,pos.y-d-.069,pos.z),.562,c)

func _pane(x,y,z,w,h,angle=.0):
 var q=QuadMesh.new();q.size=Vector2(w,h)
 var node=_mesh(q,GLASS,{"grain":CLOUD})
 node.position=Vector3(x,y,z);node.rotation.y=angle
func _lamp_shade(x,y,z,size):
 _frustum(x,y,z,size,.214*size,size*.79,"ca794b",17)
 _disc(x,y-size*.38,z,size*.894,.038,"ffcc6b","glow",17)
 _dot(x,y-size*.46,z,size*.63,size*.44,size*.62,"ffe3a3","glow")
 _disc(x,y+size*.469,z,.045,.12,COAL)
 _aura(Vector3(x,y-size*.46,z),size*3.47)
func _booth():
 var west=14.14;var east=20.94
 var z0=2.68;var z1=11.48;var cx=(west+east)*.5
 var center_z=(z0+z1)*.5
 # The nearly transparent pavilion has a low standing seam zinc roof, a
 # continuous oak fascia and deep bronze mullions. Leave two doors open.
 _box(cx,.015,center_z,6.936,.033,8.974,"6c483a","wood")
 _box(cx,3.336,center_z,7.866,.292,9.612,"814d36","wood")
 _box(cx,3.513,center_z,7.941,.111,9.68,"245253","metal")
 for j in range(18):_box(13.631+j*.459,3.603,center_z,.019,.111,9.632,BLUE,"metal")
 _box(cx,3.116,center_z,7.773,.083,9.38,"c68246","wood")
 for j in range(33):_box(cx,3.051,z0-.114+j*.286,7.511,.058,.065,"5a3d35","wood")
 for side in [-1.,1.]:
  var x=cx+3.4*side
  var z=center_z+4.4*side
  for y in [.11,2.581,2.962]:
   _box(x,y,center_z,.116,.089,8.888,COAL,"metal")
   _box(cx,y,z,6.823,.089,.124,COAL,"metal")
  _box(x+side*.453,3.193,center_z,.047,.032,9.488,HONEY,"glow")
  _box(cx,3.193,z+side*.369,7.812,.032,.053,HONEY,"glow")
 for i in 9:
  var z=z0+i*1.1
  _box(east,1.541,z,.113,3.07,.088,COAL,"metal")
  if i!=4:_box(west,1.541,z,.109,3.07,.098,COAL,"metal")
  if i>=8:continue
  _pane(east,1.381,z+.55,1.09,2.605,-HALF)
  if i in [3,4]:continue
  _pane(west,1.353,z+.55,1.087,2.609,-HALF)
  _box(west,1.527,z+.55,.027,.043,1.126,COPPER)
  _box(west,.336,z+.55,.128,.511,1.121,BLUE,"wood")
 for j in 7:
  var x=west+6.8*j/6.
  _box(x,1.519,z0,.086,3.04,.097,COAL,"metal")
  if j!=3:_box(x,1.519,z1,.086,3.04,.097,COAL,"metal")
  if j>=6:continue
  _pane(x+.546,1.37,z0,1.134,2.605)
  if j in [2,3]:continue
  _pane(x+.546,1.37,z1,1.134,2.605)
  _box(x+.56,.356,z1,1.148,.54,.156,BLUE,"wood")
 for x in [west,east]:
  _box(x,2.799,center_z,.104,.377,8.84,TEAL,"wood")
  for i in 8:_box(x+.058 if x>17. else x-.058,2.79,z0+.55+i*1.1,.022,.118,.57,"a97b45","metal")
 for z in [z0,z1]:
  _box(cx,2.797,z,6.855,.378,.121,TEAL,"wood")
 _box(cx,2.787,z1+.111,4.442,.484,.142,COAL,"wood")
 _sign(cx,2.786,z1+.19,"海 风 咖 啡    /    TIDE COFFEE",.221,"ffe1ae")
 _box(west-.134,2.748,5.78,.111,.73,4.96,COAL,"wood")
 _box(west-.211,2.748,5.78,.052,.696,4.915,"295252","wood")
 _sign(west-.24,2.811,5.78,"海 风 咖 啡",.319,"ffdea6",-HALF)
 _sign(west-.24,2.534,5.78,"F I L M   &   C O F F E E",.111,"f1cd91",-HALF)
 _box(west-.26,2.371,5.78,.198,.037,4.972,"935f3b","wood")
 _box(west-.113,1.822,3.726,.167,.637,.995,"a76640","wood")
 _sign(west-.21,1.814,3.726,"OPEN",.222,"ffde9b",-HALF)
 b.block(west,4.31,.179,3.414);b.block(west,9.874,.179,3.386)
 b.block(east,center_z,.177,8.991);b.block(cx,z0,6.94,.194)
 for x in [15.257,19.817]:b.block(x,z1,2.34,.202)
 _contact(cx,center_z,8.79,10.48,.364)
 # Café service and coffee grinder. Main corridor runs along the west wall.
 _box(17.49,.544,4.413,5.484,1.088,.831,"6c493b","wood")
 _box(17.49,1.111,4.413,5.57,.093,.984,"cc9b6c","wood")
 _box(17.49,1.055,4.899,5.541,.057,.053,"fbb36d","glow")
 _box(17.49,.318,4.919,5.316,.031,.018,COPPER)
 for i in 42:_box(14.86+.128*i,.592,4.872,.036,.874,.106,"b5774a","wood")
 _box(17.49,.667,4.962,2.33,.488,.089,BLUE,"wood")
 _sign(17.49,.682,5.014,"T I D E   /   0 1",.176,"eec18d")
 b.block(17.49,3.812,5.538,2.19)
 _box(15.84,1.463,4.35,1.18,.57,.68,COAL,"metal")
 _box(15.84,1.526,4.66,1.245,.287,.192,"8c999a","metal")
 for x in [15.6,15.88,16.16]:
  _disc(x,1.381,4.724,.046,.09,COAL)
  _line(x,1.403,4.769,x-.041,1.353,4.872,.021,COAL)
  _dot(x,1.546,4.77,.039,.041,.022,"ffd588","glow")
  _cup(x,1.162,4.674,0)
 _disc(16.799,1.372,4.486,.139,.427,NAVY)
 _frustum(16.799,1.669,4.486,.061,.168,.194,"8f5742",16)
 _disc(16.799,1.781,4.486,.174,.032,COAL)
 for i in 6:
  for j in 3:
   _cup(17.323+i*.195,1.163+j*.084,4.212,j%2)
 for x in [15.73,17.49,19.25]:
  _line(x,3.04,4.49,x,2.25,4.49,.009,COAL)
  _lamp_shade(x,2.17,4.49,.221)
  b.light(Vector3(x,1.966,4.49),"ffbc81",1.27,3.1)
 # Pastry case.
 for x in [18.822,19.96]:
  for z in [4.079,4.698]:_box(x,1.448,z,.021,.578,.021,COAL)
 for y in [1.195,1.456,1.756]:_box(19.391,y,4.39,1.187,.021,.671,COPPER)
 _pane(19.392,1.46,4.722,1.132,.551)
 for i in 4:
  for j in 2:
   var x=18.986+i*.26
   _disc(x,1.227+j*.26,4.44,.112,.021,BONE)
   _dot(x,1.3+j*.264,4.44,.198,.124,.146,"d08948","cloth")
   for k in [-1.,1.]:_dot(x+.061*k,1.294+j*.264,4.43,.081,.109,.169,"c88d4b","cloth")
 _box(20.723,1.348,8.056,.281,2.49,5.32,"744f3c","wood")
 b.block(20.731,8.055,.412,5.429)
 for j in 4:
  var y=.337+.591*j
  _box(20.537,y,8.056,.391,.072,5.32,BRASS,"wood")
  _box(20.528,y+.502,8.055,.195,.021,5.24,HONEY,"glow")
  for i in 23:
   var z=5.57+i*.223
   var h=_rand(.18,.41)
   var paint=["6a2931","d8b084","4c7578","a26045","ab844d","ddd1b3"][rng.randi()%6]
   if i%8<5:
    _box(20.463,y+.038+h*.5,z,.152,h,.205,paint,"paper")
    _box(20.382,y+h*.821,z,.017,.022,.196,BRASS)
   else:
    _disc(20.49,y+.15,z,.079,.239,paint)
    _disc(20.49,y+.298,z,.046,.158,COPPER)
 _table(15.69,9.12,.656)
 _table(19.022,8.351,.613)
 b.light(Vector3(15.731,2.5,8.562),"ffc783",1.467,4.65)
 b.light(Vector3(19.444,2.62,8.46),"ffb982",1.57,4.74)
 _board_menu(13.41,9.821)
func _board_menu(x,z):
 b.block(x,z,.738,.41)
 _contact(x,z,1.2,.81)
 for dx in [-.317,.317]:
  _box(x+dx,.659,z,.06,1.31,.062,OAK,"wood")
  _line(x+dx,.041,z-.285,x+dx,.968,z,.027,WALNUT)
 _box(x,.773,z,.648,.932,.046,COAL,"wood")
 _box(x,.773,z+.019,.566,.846,.016,"203d40","matte")
 _sign(x,1.051,z+.033,"今日手冲",.092,"f2c792")
 _sign(x,.864,z+.033,"美式  12",.068,BONE)
 _sign(x,.754,z+.033,"拿铁  16",.068,BONE)
 _sign(x,.644,z+.033,"热可可  16",.068,BONE)
 _sign(x,.479,z+.033,"T I D E",.057,"f2c792")
func _cup(x,y,z,palette):
 var c=[CREAM,BLUE,RED][palette]
 _disc(x,y+.003,z,.092,.017,BONE,"gloss")
 _frustum(x,y+.057,z,.044,.052,.102,c,12)
 _disc(x,y+.11,z,.051,.007,"613529","gloss")
 _dot(x,y+.115,z,.041,.004,.039,"ebd4aa","gloss")
 _line(x+.046,y+.076,z,x+.074,y+.074,z,.009,c)
 _line(x+.046,y+.03,z,x+.074,y+.074,z,.009,c)
func _table(x,z,r):
 b.block(x,z,r*1.92,r*1.82)
 _contact(x,z,2.31*r,2.07*r,.62)
 _disc(x,.048,z,.312,.061,COAL)
 _disc(x,.361,z,.053,.667,COAL)
 _disc(x,.687,z,.159,.073,COPPER)
 _disc(x,.739,z,r,.073,OAK,"wood",28)
 _disc(x,.777,z,r*.977,.015,"b7784e","wood",28)
 _cup(x+.285,.793,z+.073,0)
 _cup(x-.272,.793,z-.093,1)
 _disc(x,.813,z,.117,.041,COPPER)
 _frustum(x,.973,z,.064,.117,.252,"607978",12)
 for k in 6:
  var a=k*TAU/6.
  var u=x+.147*cos(a);var v=z+.143*sin(a);var h=_rand(1.217,1.418)
  _line(x,1.,z,u,h,v,.006,"6c825c")
  for j in 6:
   var q=TAU*j/6.
   _dot(u+.03*cos(q),h,v+.03*sin(q),.049,.034,.041,CREAM if k%3 else "e19d6b")
  _dot(u,h+.009,v,.051,.04,.052,"db843b")
 for side in [-1.,1.]:
  var zz=z+side*(r+.112)
  _disc(x,.45,zz,.237,.049,COAL)
  _disc(x,.49,zz,.228,.052,"b97248","cloth")
  for dx in [-.156,.156]:
   for dz in [-.156,.156]:
    _line(x+dx,.043,zz+dz,x+dx*.817,.451,zz+dz*.817,.016,COAL)
   _line(x+dx,.423,zz+side*.157,x+dx,.821,zz+side*.19,.017,COAL)
  _box(x,.826,zz+side*.186,.427,.151,.047,WALNUT,"wood")
  b.block(x,zz,.428,.4)
  _contact(x,zz,.67,.714)

func _picture(p,w,index,angle=.0):
 var node=MeshInstance3D.new()
 var print_quad=QuadMesh.new()
 print_quad.size=Vector2(w,w*.555)
 node.mesh=print_quad;node.rotation.y=angle
 if not art_cache.has(index):
  var mat=StandardMaterial3D.new()
  var image=IMAGES[index].get_image()
  var paper:Texture2D=IMAGES[index]
  if image and not image.is_compressed() and not image.has_mipmaps():
   image.generate_mipmaps()
   paper=ImageTexture.create_from_image(image)
  mat.albedo_texture=paper
  mat.roughness=.79;mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
  mat.albedo_color=Color("efdbc8")
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  art_cache[index]=mat
 node.position=p
 node.material_override=art_cache[index]
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(node)
func _mount(p,w,index,a):
 var normal=Vector3(sin(a),0.,cos(a))
 var span=Vector3(cos(a),0.,-sin(a))
 var h=w*.555
 _box(p.x,p.y,p.z,w+.316,h+.38,.086,"543729","wood",a)
 var v=p+normal*.047
 _box(v.x,v.y,v.z,w+.251,h+.312,.018,"ddc9ac","paper",a)
 v=p+normal*.066+Vector3.UP*.021
 _picture(v,w,index,a)
 v=p+normal*.076+Vector3.DOWN*(h*.5+.066)
 _sign(v.x,v.y,v.z,"0"+str(index+1)+"     /     "+PRINTS[index],w*.037,"433331",a)
 v=p+normal*.083+span*(w*.393)+Vector3.DOWN*(h*.5+.066)
 _box(v.x,v.y,v.z,.053,.052,.009,RED,"paper",a)
func _rack(x,z,j,a=.0):
 var span=Vector3(cos(a),0.,-sin(a))
 var p=Vector3(x,1.441,z)
 b.block(x,z,2.132,.347,a)
 _contact(x,z,2.673,.977,.67,a)
 for side in [-1.,1.]:
  var v=p+span*side*.994
  _box(v.x,1.17,v.z,.064,2.312,.071,COAL,"metal",a)
  _box(v.x,.043,v.z,.233,.081,.733,COAL,"metal",a)
  _box(v.x,.796,v.z,.094,.051,.126,COPPER,"metal",a)
 _box(x,2.332,z,2.105,.061,.261,COAL,"metal",a)
 _box(x,2.287,z,1.911,.03,.212,HONEY,"glow",a)
 _box(x,.677,z,2.041,.021,.064,BRASS,"metal",a)
 _mount(p,1.611,j,a)
 var v=p-Vector3(sin(a),.0,cos(a))*.022
 _mount(v,1.612,(j+5)%IMAGES.size(),a+PI)
 for i in [-1.,1.]:
  var at=p+span*.707*i
  _line(at.x,2.316,at.z,at.x,1.755,at.z,.004,COPPER)
func _exhibition():
 for j in 5:_rack(-6.1+j*2.698,11.86,j,PI)
 for j in 3:_rack(-19.164,4.216+j*2.713,j+5,1.314)
 _rack(3.481,2.1,1,-.232)
 _rack(-15.512,3.125,2,.427)
 _rack(6.354,3.462,0,-.696)
 # Entry photobooth and an outdoor contact sheet.
 var x=-9.396
 var z=8.97
 b.block(x,z,2.61,.502,.0)
 _contact(x,z,3.5,1.321,.616)
 _box(x,1.379,z,2.573,2.698,.161,BLUE,"wood")
 _box(x,1.398,z+.086,2.44,2.554,.033,"163a44","wall")
 for dx in [-1.2,1.2]:
  _box(x+dx,1.379,z+.084,.043,2.722,.077,BRASS,"metal")
  _box(x+dx,.073,z,.205,.152,.644,"76553e","wood")
 _box(x,2.728,z,2.671,.11,.454,CEDAR,"wood")
 _box(x,2.654,z+.111,2.282,.038,.129,HONEY,"glow")
 _sign(x,2.346,z+.122,"风 从 海 上 来",.277,"ffe5c4")
 _sign(x,2.072,z+.122,"L I N G S H U I     /     E X H I B I T I O N",.063,"d6ac75")
 _picture(Vector3(x,1.327,z+.124),2.022,5)
 _sign(x,.541,z+.123,"凌 水 摄 影 展     /     第 一 期",.091,"dfbf92")
 _sign(x,.33,z+.125,"01     —     09       ·       D A L I A N",.056,"ddba84")
 _mount(Vector3(x,1.561,z-.081),1.961,8,PI)
 _sign(x,.605,z-.104,"风 从 海 上 来",.142,"e9cc99",PI)
 b.light(Vector3(x,2.336,z+.61),"ffae67",.996,2.96)
 # Photography darkroom clips, postcards and an amber headboard.
 for i in 3:
  var a=Vector3(-22.121,2.56-i*.522,11.939)
  var v=Vector3(-17.6,2.56-i*.522,11.939)
  _rope(a,v,.236,.009,CEDAR)
  for j in 8:
   var f=(j+.49)/8.
   var q=a.lerp(v,f)-Vector3.UP*(.236*4.*f*(1.-f))
   _box(q.x,q.y-.123,q.z,.357,.267,.019,BONE,"paper")
   _picture(q+Vector3(.0,-.113,.016),.312,(i*7+j)%9)
   _box(q.x,q.y,q.z+.016,.028,.072,.038,CEDAR,"wood")
 for xx in [-22.121,-17.6]:_mast(xx,11.939,2.71)
 b.block(-19.858,11.939,4.53,.156)
func _studio():
 var x=-2.39;var z=8.24
 # Bellows camera, two-screw mahogany tripod, brass iris pointed at the mark.
 var angle=.377
 for i in 3:
  var a=TAU*i/3.+.785
  var dx=.526*cos(a);var dz=.526*sin(a)
  for s in [-1.,1.]:
   var u=-.049*sin(a)*s;var v=.049*cos(a)*s
   _line(x+u+dx*.443,.62,z+v+dz*.443,x+u,1.123,z+v,.017,WALNUT,"wood",6)
  _line(x+dx,.041,z+dz,x+dx*.241,.876,z+dz*.241,.029,CEDAR,"wood",7)
  _disc(x+dx,.049,z+dz,.038,.097,COAL)
  _line(x+dx*.468,.601,z+dz*.468,x+dx*.405,.681,z+dz*.405,.054,BRASS)
  _line(x,.489,z,x+dx*.626,.383,z+dz*.626,.009,COAL)
  _contact(x+dx,z+dz,.193,.192,.68)
 _disc(x,.752,z,.019,.626,COAL)
 _disc(x,1.098,z,.128,.08,COAL)
 _disc(x,1.143,z,.114,.032,COPPER)
 _contact(x,z,1.492,1.25)
 b.block(x,z,.638,.504)
 for j in 8:
  var p=Vector3(x,1.296,z)+Vector3(sin(angle),0.,cos(angle))*(-.089+.024*j)
  _box(p.x,p.y,p.z,.287,.205,.024,COAL if j%2 else "4d453a","cloth",angle)
 _box(x,1.157,z,.358,.041,.296,CEDAR,"wood",angle)
 for side in [-1.,1.]:
  var q=Vector3(x,1.291,z)+Vector3(sin(angle),0.,cos(angle))*.116*side
  _box(q.x,q.y,q.z,.32,.244,.041,"945238","wood",angle)
  for dx in [-.134,.134]:
   var t=q+Vector3(cos(angle),0.,-sin(angle))*dx
   _box(t.x,1.294,t.z,.024,.261,.055,BRASS,"metal",angle)
 var front=Vector3(-sin(angle),0.,-cos(angle))
 var lens=Vector3(x,1.296,z)
 for i in 5:b.rod(lens+front*(.139+i*.019),lens+front*(.158+i*.019),.083-.004*i,[COAL,COPPER,BRASS,COAL,"314858"][i],"metal",16)
 var back=lens-front*.142
 _box(back.x,back.y,back.z,.229,.152,.008,COAL,"cloth",angle)
 _box(back.x,1.421,back.z,.061,.019,.032,BRASS,"metal",angle)
 _dot(x-.122,1.435,z+.061,.024,.029,.024,RED,"glow")
 for sign1 in [-1.,1.]:
  var pos=Vector3(-4.57,0.,2.5)+Vector3(1.856*sign1,0.,0.)
  for j in [-1.,1.]:
   _box(pos.x-.088*sign1,.004,pos.z+.454*j,.186,.008,.028,"dabe8d","metal")
   _box(pos.x,.004,pos.z+.371*j,.028,.008,.167,"dabe8d","metal")
func _furniture():
 for p in [Vector2(-15.72,6.89),Vector2(-18.87,13.775),Vector2(7.553,10.73),Vector2(11.61,11.88),Vector2(5.221,7.97),Vector2(12.397,2.101)]:
  _table(p.x,p.y,.572)
 for x in [-5.939,-.46,5.21,15.15]:
  _bench(x,14.891)
  _contact(x,14.891,2.6,1.29,.468)
 _table(-.077,13.203,.447)
 _guestbook()
 _decor()
func _guestbook():
 var x=12.542;var z=5.614
 _contact(x,z,1.177,1.11,.54)
 b.block(x,z,.921,.616)
 _disc(x,.052,z,.303,.086,COAL)
 _disc(x,.497,z,.064,.811,COAL)
 _box(x,.941,z,1.034,.091,.684,"ac7347","wood")
 _box(x,1.179,z-.294,.896,.424,.087,BLUE,"wood")
 _sign(x,1.237,z-.246,"留 言   /   明 信 片",.066,"ffe2ab")
 _sign(x,1.086,z-.246,"P O S T   C A R D S",.044,"f2bb83")
 for s in [-1.,1.]:
  _box(x-.071+s*.121,1.003,z+.041,.236,.028,.303,BONE,"paper")
  for i in 7:_box(x-.079+s*.121,1.022,z-.046+.023*i,.181,.003,.003,"89775a")
 _line(x-.176,1.029,z+.064,x-.084,1.029,z+.183,.009,BLUE,"metal")
 _disc(x+.314,1.027,z+.071,.063,.084,RED)
 _disc(x+.314,1.119,z+.071,.023,.157,COAL)
 _dot(x+.314,1.203,z+.071,.146,.058,.144,RED)
 for j in 4:_box(x-.375,1.015+j*.008,z+.027,.162,.008,.253,CREAM,"paper",j*.084)
func _decor():
 for x in [-17.461,-7.861,2.473,8.844,16.424]:
  b.light(Vector3(x,2.48,1.68),"ffab65",1.256,4.35)
 for x in [-11.486,-3.996,4.715,11.426]:
  b.light(Vector3(x,2.47,10.83),"ffbd75",1.304,4.638)
 for p in [Vector2(-12.47,8.773),Vector2(-16.64,9.968),Vector2(3.426,11.211),Vector2(13.076,3.324),Vector2(7.871,4.744),Vector2(21.634,10.242)]:
  var x=p.x;var z=p.y
  _disc(x,.189,z,.249,.361,"80503c","wood")
  _disc(x,.394,z,.28,.068,"a47252","wood")
  _disc(x,.429,z,.232,.023,"4a382a")
  _contact(x,z,.834,.823,.527)
  b.block(x,z,.485,.469)
  for j in 27:
   var a=_rand(.0,TAU)
   var radius=_rand(.065,.298)
   var leaf=Vector3(x+radius*cos(a),_rand(.547,1.106),z+radius*sin(a))
   b.rod(Vector3(x,.412,z),leaf,.013,"53735a","matte",4)
   var off=Vector3(cos(a),.442,sin(a))
   b.rod(leaf-off*.072,leaf+off*.078,.033,"486e53" if j%2 else "92a369","matte",5)
   if j%4==0:_dot(leaf.x,leaf.y+.017,leaf.z,.078,.065,.077,"ffd68a")
