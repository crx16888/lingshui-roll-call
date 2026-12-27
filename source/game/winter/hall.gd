extends RefCounted
# First Teaching Hall. South facade and the view across campus derive from
# DUT-Modeling v1.0. Interior, props and walkable layout are original gameplay sets.
# The two study levels are connected by a cut at the stairs, not a height sampler.
const Builder=preload("res://winter/build.gd")
const STONE=preload("res://winter/hall_shell.gdshader")
const FROST=preload("res://winter/hall_ice.gdshader")
const OAK_GRAIN=preload("res://winter/hall_oak.gdshader")
const CONTACT=preload("res://art/contact.png")
const PAPER="dbd6bb"
const OAK="835334"
const CREAM="cdc2aa"
const SLATE="486563"
const LOCK="344445"
const TRIM="aaa38d"
const INK="25413d"
const PALE="b7c4c5"
const BRASS="c88846"
const PEWTER="a8a292"
const SNOW="d8e3ec"
const HALF=PI*.5
var b
var dark=false
var rng=RandomNumberGenerator.new()
func build(site,night:bool):
 b=site;dark=night;rng.seed=90325
 _marks()
 _mesh()
 _garden()
 _pines_finish()
 _lobby()
 _passage()
 _classroom()
 _upstairs()
 _lamps()
 _period_detail()
 _study_detail()
 b=null
func _marks():
 b.mark("start",Vector3(0,0,21))
 b.mark("entrance",Vector3(0,1.45,0))
 b.mark("notice",Vector3(11.62,1.48,-11.11),PI)
 b.mark("door",Vector3(13,1.30,-11),PI)
 b.mark("desk",Vector3(16.54,.82,-3.82),-HALF)
 b.mark("lin",Vector3(15.88,0,-2.83),-HALF)
 b.mark("sit",Vector3(15.84,0,-3.83),-HALF)
 b.mark("card",Vector3(16.46,.815,-4.08),-HALF)
 b.mark("pen",Vector3(16.54,.84,-3.28),-HALF)
 b.mark("orange",Vector3(16.64,.855,-2.99),-HALF)
 b.mark("window",Vector3(14.98,1.61,-1.36),PI)
 b.mark("board",Vector3(25.66,1.55,-5.94),-HALF)
 b.mark("stairs",Vector3(0,1.2,-15.67))
 b.mark("upper",Vector3(-13.08,0,-9.61),PI)
 b.mark("charge",Vector3(-18.2,.81,-4.9),HALF)
 b.mark("down",Vector3(-13,1.2,-10.59))
 b.mark("lower",Vector3(0,0,-14.6),-HALF)
 b.mark("room",Vector3(13,0,-9.3),PI)
 b.mark("sync",Vector3(1.85,1.1,-5.1))
 b.mark("exit",Vector3(0,0,7),PI)
 var spawn=[Vector3(-2.65,0,-2),Vector3(-3.8,0,-13.1),Vector3(2.7,0,-14),Vector3(7.,0,-13.),Vector3(26.5,0,-13.8),Vector3(24.1,0,-4.1),Vector3(3.,0,8.),Vector3(-2.,0,15.)]
 for i in spawn.size():b.mark("foe"+str(i),spawn[i])
func _mesh():
 var source=FileAccess.get_file_as_bytes("res://winter/hall.lsc")
 var split=source.decode_u32(0)+4
 b.add_child(exterior(source.slice(4,split),dark,"TeachingHall"))
 b.add_child(exterior(source.slice(split),dark,"MainBuilding"))
static func exterior(buf:PackedByteArray,night:bool,label:String):

 var count=buf.decode_u32(0)
 var raw=buf.slice(4).decompress(count*28,FileAccess.COMPRESSION_DEFLATE)
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=raw.slice(0,count*12).to_vector3_array()
 arrays[Mesh.ARRAY_NORMAL]=raw.slice(count*12,count*24).to_vector3_array()
 arrays[Mesh.ARRAY_CUSTOM0]=raw.slice(count*24)
 var shell=MeshInstance3D.new()
 shell.name=label
 shell.mesh=ArrayMesh.new()
 shell.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var mat=ShaderMaterial.new()
 mat.shader=STONE;mat.set_shader_parameter("night",night)
 mat.set_shader_parameter("pat",Builder.NOISE)
 shell.material_override=mat
 shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return shell
# Sizes below are full extents in metres. Keep decorative trim out of collision.
func q(x,y,z,w,h,d,t,s="matte",hit=false,a=0.):
 b.box(Vector3(x,y,z),Vector3(w,h,d),t,hit,a,s)
func r(x,y,z,rad,h,t,s="matte"):
 b.cyl(Vector3(x,y,z),rad,h,t,false,s,12)
func o(x,y,z,w,h,d,t,s="matte"):
 b.ball(Vector3(x,y,z),Vector3(w,h,d),t,s)
func pole(x,y,z,u,v,w,rad,t,s="metal"):
 b.rod(Vector3(x,y,z),Vector3(u,v,w),rad,t,s)
func type(x,y,z,s,h,c,angle=0.):
 return b.text(Vector3(x,y,z),s,h,c,angle)
func _garden():
 # Cleared path and scalloped banks. The cornice and plant tubs are baked geometry.
 q(0,-.135,48,402,.24,115,SNOW,"snow")
 q(0,-.061,11.3,15.75,.12,22.6,"a0aab2","tile")
 q(0,-.019,13.2,4.25,.048,19.05,"989fa5","tile")
 q(0,-.055,32,270,.1,14,"677b8d","asphalt")
 for j in range(-14,15):
  q(j*6,.012,32,3.5,.012,.095,"cdccba")
 for side in [-1.,1.]:
  b.block(side*11.05,12.85,.30,25.68)
  b.block(side*5.96,.18,10.1,.83)
  b.block(side*8.2,3.7,4.15,2.55)
  b.block(side*5.86,3.24,.54,5.43)
  q(side*32.84,.115,9.85,43.18,.18,18.7,SNOW,"snow")
  q(side*8.2,.843,3.7,4.09,.04,2.53,SNOW,"snow")
  q(side*8.2,.876,3.7,3.72,.032,1.77,"394e53")
  for j in range(7):
   o(side*(6.78+j*.46),1.24,3.6,.93,.39,.97,"ccdce7","snow")
  for j in range(34):
   var dz=6.3+j*.468
   var st=rng.randf_range(.13,.29)
   o(side*(8.24+rng.randf_range(-.28,.3)),st*.44,dz,1.65,st,1.07,"ced9de","snow")
   o(side*(9.12+rng.randf_range(-.08,.16)),.075,dz,2.22,.22,1.11,"e0e5e4","snow")
  for j in range(15):
   var x=side*(9.1+j*2.82)
   o(x,.13,21.52,4.6,.56,1.23,SNOW,"snow")
  for j in range(9):
   var x=side*(16.+j*5.12)
   _tree(x,12.5+rng.randf_range(-5.,5.),rng.randf_range(5.2,8.7),j<3)
   if j<4:_tree(side*(21.+j*9.2),24.9,rng.randf_range(7.3,10.6),false)
  for j in range(13):
   var x=side*(3.21+j*8.)
   _tree(x,44.+rng.randf_range(-3.,5.),rng.randf_range(6.,12.2),false)
   if j%2==0:_pole(x+3.91,39.1)
  for j in range(4):
   _pine(side*(12.42+j*8.6),5.4+rng.randf_range(-1.,2.2),rng.randf_range(4.9,8.7))
  _pole(side*8.9,10.3)
  b.block(side*8.9,10.3,.62,.62)
  _pole(side*17.1,19.4)
  _pole(side*25.4,13.6)
  q(side*11.62,4.,18.14,.55,.21,.55,"ffc884","glow")
  for j in range(2):
   var x=side*(4.99+j*.15)
   q(x,.022,9.2,.03,.02,17.4,"b7bdb9")
  for j in range(10):
   var x=side*(11.87+j*1.08)
   o(x,.52,18.34,1.5,.35,.85,"ccd8e3","snow")
 b.block(0,25.,23.,.5)
 _tree(9.4,16.4,7.43,true); _tree(-9.4,16.4,7.78,true)
 for side in [-1.,1.]:
  b.block(side*9.4,16.4,.73,.73)
  q(side*9.4,.142,16.4,1.77,.21,1.74,SNOW,"snow")
  # Tall poles and lanterns flank the entry.
  r(side*4.68,.68,5.45,.16,1.38,"665c4e","metal")
  r(side*4.68,1.32,5.45,.27,.14,"494039","metal")
  r(side*4.68,1.58,5.45,.205,.45,"ffbc68","glow")
  r(side*4.68,1.83,5.45,.255,.089,"463c34","metal")
  o(side*4.68,1.91,5.45,.52,.17,.53,SNOW,"snow")
  b.block(side*4.68,5.45,.46,.46)
  # The open central double door retains two glazed side leaves.
  q(side*.953,1.325,.848,.077,2.65,1.78,"492e22","wood",true)
  for j in range(4):
   q(side*.953,.421+j*.586,.9,.088,.456,1.46,"3f534f","glass")
   q(side*.953,.395+j*.586,.9,.095,.39,1.38,"6a7064","glass")
  pole(side*.885,.94,1.54,side*.885,1.65,1.54,.027,BRASS)
  for h in [.94,1.65]:pole(side*.885,h,1.54,side*.948,h,1.54,.024,BRASS)
 q(0,4.242,.748,5.94,.82,.153,"274447","metal")
 for y in [3.87,4.614]:q(0,y,.833,5.86,.028,.026,BRASS,"metal")
 for t in [-1.,1.]:
  q(t*2.925,4.242,.833,.024,.752,.026,BRASS,"metal")
  o(t*2.642,4.242,.836,.126,.126,.061,"d6b472","metal")
 q(0,4.674,.752,6.02,.063,.224,SNOW,"snow")
 type(0,4.263,.866,"第   一   教   学   馆",.45,"ffda9a")
 q(-1.701,2.456,.791,.758,.498,.061,"bba372","metal")
 q(-1.701,2.456,.827,.717,.456,.029,"243f44")
 type(-1.701,2.549,.85,"第一教学馆",.091,"f6d394")
 type(-1.701,2.36,.85,"A1 区 08",.096,"f9ecd0")
 for i in [-1.,1.]:
  for j in [-1.,1.]:o(-1.701+i*.317,2.456+j*.185,.85,.021,.021,.014,"d2b572","metal")
 q(0,.014,2.08,3.25,.028,3.92,"46362e","cloth")
 for j in range(9): q(0,.032,.42+j*.4,2.96,.01,.013,"997456")
func _pole(x,z):
 r(x,.25,z,.188,.49,LOCK,"metal")
 r(x,1.81,z,.077,3.61,LOCK,"metal")
 r(x,3.48,z,.295,.101,"3c4539","metal")
 r(x,3.67,z,.186,.296,"ffbe71","glow")
 r(x,3.893,z,.295,.128,"3c4539","metal")
 o(x,3.99,z,.66,.125,.67,SNOW,"snow")
 for i in 4:
  var ang=i*HALF
  r(x+.193*cos(ang),3.67,z+.193*sin(ang),.018,.351,"37484b","metal")
# Tapered evergreen boughs share one mesh. The overlapping branch spires lean
# under their snow caps. Their sharp silhouette reads through the frosted glass.
var boughs=[]
func _pine(x,z,h):
 r(x,h*.45,z,h*.02,h*.90,"392d26","wood")
 for i in 12:
  var ratio=float(i)/12.
  var reach=h*(.235-ratio*.207)
  var y=h*(.287+i*.059)
  var start=Vector3(x,y,z)
  var branches=12-int(ratio*7.)
  for j in branches:
   var a=i*2.931+j*TAU/branches
   var dir=Vector3(cos(a),0,sin(a))
   var toward=start+dir*reach*(1.+cos(a*12.3+i)*.18)
   toward.y-=reach*(.39-.315*ratio+.1*sin(a*8.))
   var w=reach*.786
   _sprig(start,toward,w,w*.546,"1f4544")
   _sprig(start+Vector3.UP*w*.22,toward+Vector3.UP*w*.084,w*.941,w*.274,"c2d6dd")
   if i<6:
    var source=start.lerp(toward,.54)
    var offset=Vector3(-dir.z,0,dir.x)
    var dest=toward+offset*reach*.237+Vector3.UP*reach*.07
    _sprig(source,dest,w*.433,w*.39,"284e49")
    _sprig(source+Vector3.UP*w*.13,dest+Vector3.UP*w*.061,w*.417,w*.17,"d6e2e3")
 var tip=Vector3(x,h*.874,z)
 boughs.append([Transform3D(Basis.from_scale(Vector3(.14,.211,.14)*h),tip),"224944"])
 boughs.append([Transform3D(Basis.from_scale(Vector3(.123,.187,.123)*h),tip+Vector3.UP*h*.037),"cde0e8"])
func _sprig(a,to,width,thick,c):
 var y=(to-a).normalized()
 var x=y.cross(Vector3.UP).normalized()
 var z=x.cross(y)
 boughs.append([Transform3D(Basis(x*width,to-a,z*thick),(a+to)*.5),c])
func _pines_finish():
 var cone=CylinderMesh.new()
 cone.height=1.;cone.radial_segments=6;cone.rings=0
 cone.top_radius=.065
 var m=MultiMesh.new();m.transform_format=MultiMesh.TRANSFORM_3D
 m.mesh=cone;m.use_colors=true;m.instance_count=boughs.size()
 for j in boughs.size():
  m.set_instance_transform(j,boughs[j][0])
  m.set_instance_color(j,Color(boughs[j][1]).srgb_to_linear())
 var branch=MultiMeshInstance3D.new()
 branch.multimesh=m
 var mat=ShaderMaterial.new();mat.shader=Builder.SHADER
 mat.set_shader_parameter("night",dark);mat.set_shader_parameter("grain",Builder.NOISE)
 branch.material_override=mat
 b.add_child(branch)
 boughs.clear()
func _tree(x,z,h,hero):
 var p=Vector3(x,0,z)
 var trunk="493e37"
 var u=p+Vector3(.06,h*.346,.16)
 b.rod(p,u,h*.026,trunk,"wood")
 b.rod(u,p+Vector3(-.38,h*.75,.18),h*.015,trunk,"wood")
 o(x,.023,z,1.58,.57,1.32,"b5c5cb","snow")
 for i in (10 if hero else 6):
  var theta=i*2.4+x
  var v=Vector3(cos(theta),0,sin(theta))
  var start=u+Vector3(-.38,.404*h,0)*(.07*i)
  var joint=start+(v*.165+Vector3(0,rng.randf_range(.103,.297),0))*h
  var end=joint+(v*.12+Vector3(0,rng.randf_range(.051,.25),0))*h
  b.rod(start,joint,h*.0105,trunk,"wood")
  b.rod(joint,end,h*.0055,trunk,"wood")
  if i%2==0:b.rod(start+Vector3.UP*.087,joint+Vector3.UP*.087,h*.005,SNOW,"snow")
  if hero:
   for j in range(4):
    var a=theta+2.345*j
    var src=joint.lerp(end,j*.25)
    var twig=src+Vector3(cos(a)*.8,1.,sin(a)*.8)
    b.rod(src,twig,.023,trunk,"wood",6)
    b.rod(twig,twig+Vector3(-sin(a)*.43,.39,cos(a)*.45),.011,trunk,"wood",5)
# Buff plaster over a wainscot and stone plinth. The coat of paint continues
# around both sides, so an open door never reveals a hollow wall.
func _wall(x,z,w,d,height=4.33):
 var dx=.023 if w<d else 0.;var dz=.023 if d<w else 0.
 q(x,height*.5,z,w,height,d,CREAM,"wall",true)
 q(x,.638,z,w+dx,1.275,d+dz,SLATE,"wall")
 q(x,.102,z,w+dx*3.,.204,d+dz*3.,"293e3e","tile")
 q(x,1.274,z,w+dx*2.,.056,d+dz*2.,LOCK,"wood")
 q(x,1.314,z,w+dx*1.5,.016,d+dz*1.5,TRIM)
 q(x,height-.085,z,w+dx*7.,.163,d+dz*7.,TRIM)
 q(x,height-.211,z,w+dx*10.,.078,d+dz*10.,"c4bba8")
func _column(x,z,height=4.33):
 q(x,height*.5,z,.51,height,.49,"c8bc9e","wall",true)
 q(x,.665,z,.533,1.32,.52,"5a7063","wall")
 q(x,.13,z,.65,.26,.646,LOCK,"tile")
 q(x,1.37,z,.576,.08,.568,LOCK,"wood")
 for j in range(4):
  var w=.6+j*.10
  q(x,height-.431+j*.107,z,w,.115,w,CREAM if j%2==1 else TRIM,"wall")
func _lamp(x,z,lit,across=false):
 var w=1.82 if across else .285
 var d=.285 if across else 1.82
 for i in [-1.,1.]:
  r(x+w*.391*i,3.98,z+d*.391*i,.013,.69,"3b4447","metal")
 q(x,3.621,z,w,.112,d,"4a5455","metal")
 q(x,3.542,z,w*.967,.055,d*.967,"ffdfa6" if lit else "7c8985","glow" if lit else "matte")
 for i in [-1.,0.,1.]:q(x+w*.33*i,3.514,z+d*.33*i,.014 if across else w,.013,d if across else .014,"756354")
func _coffer(x,z,w,d):
 q(x,4.168,z,w,.28,d,"c5b8a1","wall")
 q(x,4.015,z,w+.042,.052,d+.042,CREAM)
func _lobby():
 b.indoor(0,-8.58,11.26,17.5)
 b.indoor(0,-18.39,9.,6.8)
 q(0,-.116,-8.1,11.25,.23,17.48,"989a91","tile")
 q(0,4.451,-8.1,11.25,.23,17.48,CREAM,"wall")
 # The doorway collision follows its open leaves. Both closed sidelights
 # are kept as in the source entrance, with an insulated timber vestibule.
 for k in [-1.,1.]:
  _wall(k*5.45,-5.54,.22,11.08)
  _wall(k*3.24,-.44,4.48,.22)
  q(k*1.031,1.29,-.361,.127,2.58,.681,OAK,"wood")
  q(k*3.,1.73,-.59,2.79,2.31,.078,OAK,"wood")
  for j in range(3):
   var yy=.99+j*.73
   q(k*3.,yy,-.632,2.56,.626,.04,"2a3f45","gloss")
   for h in [-1.,1.]:q(k*3.+h*.48,yy,-.68,.054,.678,.056,OAK,"wood")
  for z in [-2.77,-8.41,-13.61]:
   _column(3.36*k,z)
   _coffer(3.36*k,z,4.21,.253)
  for x in [3.36,5.28]:
   _coffer(x*k,-8.25,.248,15.1)
   q(x*k,.003,-7.96,.136,.007,14.5,"515e58","tile")
 q(0,3.44,-.434,2.1,1.596,.23,CREAM,"wall")
 q(0,2.666,-.423,2.23,.115,.686,OAK,"wood")
 q(0,2.98,-.586,1.168,.298,.051,"1a7661","glow")
 type(0,2.985,-.62,"出   口   EXIT",.137,"c0ffd9",PI)
 q(0,.019,-1.78,3.7,.026,2.55,"353e42","cloth")
 for j in range(11):q(0,.035,-2.84+j*.21,3.55,.006,.009,"747673")
 # Carried-in snow and wet steps.
 for j in range(8):
  var x=(.21 if j%2==0 else -.21)-.55+j*.035
  var z=-.746-j*.74
  q(x,.042 if j<4 else .012,z,.118,.006,.21,"9daeb3" if j<4 else "737c7c","gloss",false,.02-j*.023)
  q(x,.042 if j<4 else .012,z+.16,.118,.006,.078,"919b9d" if j<4 else "717a77","gloss",false,.013-j*.023)
 for z in [-3.7,-8.42,-13.61]:
  _coffer(0,z,6.44,.34)
  _lamp(.0,z,dark==false or z==-8.42,true)
 for z in [-2.2,-8.18]:q(0,.008,z,6.66,.009,.136,"566661","tile")
 # A portable check-in desk, removable after the signal.
 q(2.36,.446,-5.1,1.928,.889,.819,"734c31","wood",true)
 q(2.36,.905,-5.1,2.02,.058,.89,"a16f43","wood")
 q(2.36,.478,-4.686,1.752,.592,.022,"264744")
 type(2.35,.48,-4.668,"一 馆   /   值 班 台",.14,"ebc28b")
 q(1.903,1.057,-5.093,.486,.246,.31,"23363a","metal")
 q(1.903,1.067,-4.927,.401,.154,.039,"2a7568","glow")
 for j in range(12):
  q(1.765+j*.024,1.062,-4.901,.012,.032+fmod(j*23.,14.)*.005,.01,"95ffce","glow")
 pole(2.,1.085,-5.185,2.16,1.654,-5.23,.01,LOCK)
 _pile(2.471,.945,-5.147,5)
 q(3.054,.966,-5.13,.414,.068,.297,"292e30","metal")
 r(3.055,1.12,-5.13,.11,.26,"ffad48","glow")
 r(3.055,1.269,-5.13,.131,.031,LOCK,"metal")
 _bench(-4.794,-5.633)
 _bench(4.794,-7.479)
 _noticeboard(-5.231,-5.76)
 _noticeboard(5.231,-4.13,-1.)
 # The double stair has a real landing and lit balusters. The interactable
 # transition is at its foot to keep the legacy height field flat.
 _wall(-5.45,-13.54,.22,5.08)
 _wall(-3.81,-15.97,3.29,.22)
 _wall(3.81,-15.97,3.29,.22)
 q(0,4.414,-18.47,5.21,.29,5.38,CREAM,"wall")
 for side in [-1.,1.]:_wall(side*2.32,-18.33,.22,4.8)
 b.block(0.,-15.976,4.84,.4)
 for j in range(12):
  var y=.09+.166*j
  var z=-16.-j*.306
  q(0,y,z,4.41,.181,.325,"9b9e98","tile")
  q(0,y+.072,z+.149,4.415,.031,.048,"d5c8a7","metal")
  for k in [-1.,1.]:
   r(k*2.,y+.57,z,.052,.946,"855136","wood")
   r(k*2.,y+.819,z,.085,.115,BRASS,"metal")
 for side in [-1.,1.]:
  pole(side*2.,.966,-15.67,side*2.,3.069,-19.57,.083,"683c27","wood")
  r(side*2.,.538,-15.733,.099,1.07,OAK,"wood")
  o(side*2.,1.117,-15.73,.211,.211,.211,BRASS,"metal")
 q(0,1.87,-20.2,4.58,.391,1.669,"877d68","tile")
 _wall(0,-20.906,4.51,.17)
 q(0,3.144,-20.795,2.68,1.21,.066,"224548","metal")
 type(0,3.34,-20.731,"4F",.427,"ffcc81")
 type(0,2.893,-20.732,"共享自习空间",.183,"d4e1d5")
 q(0,3.362,-15.6,3.76,.568,.154,"2a514e","matte")
 type(0,3.373,-15.497,"中厅  4F     ↑       201    →",.224,"f8e7c3")
func _bench(x,z):
 var dir=-signf(x)
 q(x,.442,z,.48,.09,2.98,OAK,"wood",true)
 for j in range(3):
  q(x-dir*.214,.577+j*.146,z,.085,.124,2.98,"946340","wood")
 for t in [-1.25,.0,1.25]:
  for k in [-.21,.21]:q(x+k,.213,z+t,.066,.426,.086,LOCK,"metal")
func _noticeboard(x,z,k=1.):
 q(x,1.961,z,.128,1.449,3.57,"865539","wood")
 q(x+k*.068,1.964,z,.04,1.326,3.442,"214442","cloth")
 type(x+k*.103,2.48,z,"学习空间   /   本周安排",.118,"ffe6a7",k*HALF)
 for j in range(7):
  var zz=z-1.349+j*.449
  q(x+k*.11,1.974,zz,.018,.654,.387,PAPER if j!=3 else "d5b975","paper")
  for i in range(8):
   var w=.21+rng.randf_range(.0,.071)
   q(x+k*.123,2.171-i*.048,zz,.012,.008,w,"626e68","paper")
  o(x+k*.137,2.239,zz,.038,.029,.031,"ad4734")
func _passage():
 b.indoor(17.5,-13.52,24.76,5.40)
 _wall(17.4,-15.97,24.13,.22)
 _wall(29.51,-13.51,.221,4.96)
 _wall(8.734,-11.,6.784,.22)
 _wall(18.486,-11.,9.148,.22)
 _wall(27.22,-11.,4.479,.22)
 q(17.42,-.11,-13.56,24.25,.216,5.276,"a7a69a","tile")
 q(17.42,4.45,-13.56,24.25,.23,5.276,CREAM,"wall")
 for x in [8.03,13.,18.,23.7,28.]:
  _coffer(x,-13.48,.253,4.74)
  _lamp(x,-13.52,!dark or x==13.,false)
 for z in [-11.44,-15.38]:
  q(17.4,.006,z,24.12,.008,.084,"546766","tile")
  q(17.4,3.632,z,24.12,.046,.046,"968f80","metal")
 # Paired front and rear entrances enable circular movement.
 for x in [13.,24.]:
  q(x,3.689,-11.,2.139,1.358,.22,CREAM,"wall")
  q(x,2.736,-11.,1.862,.538,.174,"9fac9e","glass")
  for k in [-1.,1.]:
   q(x+.901*k,1.534,-11.,.116,3.064,.353,OAK,"wood")
   q(x+.338*k,2.755,-11.,.061,.485,.195,OAK,"wood")
  for y in [2.485,3.017]:q(x,y,-11.,2.01,.109,.349,OAK,"wood")
  q(x,.021,-11.,1.84,.039,.248,"a89977","metal")
  q(x,3.441,-11.137,1.421,.422,.051,"295757","metal")
  type(x,3.444,-11.183,"201",.267,"f7e6be",PI)
  var door=preload("res://winter/hall_door.gd").new()
  b.add_child(door)
  door.name="Hall201" if x==13. else "Hall201Front"
  door.configure(x,dark)
 # Academic poster, curled lower corner, dated amber stamp and pushpins.
 q(11.621,1.56,-11.154,.826,1.173,.051,"654b33","wood")
 q(11.621,1.56,-11.19,.745,1.091,.02,PAPER,"paper")
 q(11.621,1.975,-11.201,.743,.235,.006,"13514f")
 type(11.627,1.966,-11.216,"有声自习室",.101,"fff2d1",PI)
 q(11.621,1.84,-11.204,.743,.014,.006,"bc742d")
 q(11.621,1.624,-11.206,.60,.005,.005,"af9781")
 type(11.628,1.754,-11.214,"第一教学馆  ·  201",.057,"833424",PI)
 type(11.628,1.116,-11.214,"教学运行保障中心     2025.12",.033,"634837",PI)
 type(11.628,1.465,-11.217,"无课时开放，无需预约\n朗读、背诵、小组讨论\n请优先留给有声自习的同学",.044,"273c3e",PI)
 q(11.619,1.233,-11.212,.623,.088,.008,"9e4931")
 type(11.619,1.237,-11.223,"轻声开门",.051,"f1dfbc",PI)
 for t in [-.311,.311]: o(11.62+t,2.055,-11.211,.025,.025,.02,"be5f35")
 # The torn-orange doodle recurs on the coffee sleeve and outside the gate.
 q(11.036,1.57,-11.141,.259,.227,.012,"ffe1a1","paper")
 q(11.038,1.684,-11.152,.119,.033,.006,"c89b61","paper")
 for j in range(21):
  var a=1.215+j*.258
  var c=a+.258
  var x=11.036+.067*cos(a);var y=1.553+.061*sin(a)
  var u=11.036+.067*cos(c);var v=1.553+.061*sin(c)
  pole(x,y,-11.154,u,v,-11.154,.005,"c55626","paper")
  if j==0:pole(x,y,-11.154,11.036,1.553,-11.154,.005,"c55626","paper")
  if j==20:pole(u,v,-11.154,11.036,1.553,-11.154,.005,"c55626","paper")
 pole(11.034,1.614,-11.154,11.025,1.635,-11.154,.004,"5a6d4b","paper")
 o(11.005,1.634,-11.155,.048,.017,.01,"5b773e","paper")
 q(17.6,1.88,-15.821,3.95,1.59,.076,"3e534a")
 q(17.6,1.88,-15.772,3.71,1.381,.039,"6c857c")
 type(17.6,2.291,-15.739,"考研加油站",.214,"ffdf94")
 type(17.6,1.786,-15.738,"定理不熟，多背一遍。\n冷了就去喝点热的。",.131,"ffefd2")
 for x in [7.43,12.33,21.02,25.5]:
  q(x,.442,-15.463,2.71,.086,.482,OAK,"wood",true)
  for z in [-15.647,-15.286]:
   for side in [-1.,1.]:q(x+side*1.146,.221,z,.092,.438,.074,LOCK,"metal")
  for i in range(3):q(x,.607+i*.152,-15.684,2.71,.131,.064,OAK,"wood")
  _pile(x+.416,.492,-15.446,2)
 q(29.362,1.439,-13.52,.073,2.785,1.94,"72513b","wood")
 q(29.295,1.784,-13.52,.092,.738,1.622,"628088","glass")
 type(29.225,1.818,-13.52,"202  /  课程进行中",.097,"f4e1c1",-HALF)
# Window bays align to the recovered source mesh. The 4F cut uses the mirrored
# wing as a deliberately isolated set, keeping a shared exterior and snow field.
func _shell(k):
 var mid=k*18.36
 b.indoor(mid,-6.111,15.44,10.02)
 _wall(k*10.93,-6.14,.214,9.883,4.03)
 _wall(k*25.812,-6.14,.211,9.883,4.03)
 _oak(mid,0.,-6.12,14.858,9.715,false)
 q(mid,4.121,-6.12,14.922,.217,9.762,"d8cfbb","wall")
 _coffer(mid,-1.555,14.886,.268)
 _coffer(mid,-10.704,14.886,.282)
 for j in range(5):
  _bay(k*(12.36+j*3.),k==1. and j==1)
 for i in range(6):
  var x=k*(11.007+2.94*i)
  _coffer(x,-6.12,.195,9.712)
  if i>0 and i<5:
   q(x,1.98,-1.531,.51,3.986,.357,CREAM,"wall")
   q(x,.621,-1.548,.526,1.24,.359,SLATE)
   q(x,1.275,-1.56,.591,.053,.406,LOCK)
 for x in [13.06,18.21,23.57]:
  for z in [-3.65,-8.594]:
   _lamp(k*x,z,!dark or (x==18.21 and z==-3.65))
 for z in [-10.533,-1.755]:
  q(mid,3.661,z,14.792,.044,.044,"9a9689","metal")
  q(mid,3.764,z,14.792,.031,.031,"b1b0a0","metal")
 for x in [11.095,25.634]:
  q(k*x,3.533,-5.866,.058,.065,8.919,"a09781","metal")
 for j in range(5):
  var x=k*(12.36+j*3.)
  q(x,.012,-1.753,2.8,.011,.705,"524939","wood")
func _bay(x,hero):
 # Slender enamel window mounts, old iron latch and sixteen radiator fins.
 q(x,.352,-1.247,3.,.714,.242,SLATE,"wall")
 q(x,3.583,-1.247,3.,.784,.242,CREAM,"wall")
 b.block(x,-1.254,3.,.237)
 for k in [-1.,1.]:
  q(x+k*1.147,2.01,-1.228,.72,2.63,.253,CREAM,"wall")
  q(x+k*1.147,.951,-1.234,.72,.609,.285,SLATE)
  q(x+k*1.147,1.277,-1.3,.72,.053,.206,LOCK)
  q(x+k*.806,1.976,-1.255,.084,2.592,.192,"c9c0aa","wood")
  r(x+k*.796,1.587,-1.358,.027,.152,"5c5751","metal")
  if not hero:r(x+k*.411,1.572,-1.292,.022,1.695,TRIM)
 q(x,1.984,-1.232,.062,2.55,.213,"d0c9b5","wood")
 for y in [.74,2.393,3.207]:
  q(x,y,-1.262,1.644,.068,.213,"cec2a2","wood")
 q(x,.72,-1.38,2.288,.079,.459,"c2b49f","tile")
 q(x,.672,-1.418,2.154,.042,.27,"918574","tile")
 q(x,1.561,-1.377,.045,.217,.039,BRASS,"metal")
 q(x+.074,1.61,-1.407,.172,.034,.031,"6e5a45","metal")
 var frost=MeshInstance3D.new()
 var plane=QuadMesh.new()
 plane.size=Vector2(1.597,2.443)
 frost.mesh=plane
 frost.position=Vector3(x,1.975,-1.259)
 frost.rotation.y=PI
 var mat=ShaderMaterial.new();mat.shader=FROST
 mat.set_shader_parameter("pat",b.NOISE)
 mat.set_shader_parameter("clue",hero);mat.set_shader_parameter("night",dark)
 mat.set_shader_parameter("trace",1. if dark else .3)
 frost.material_override=mat
 frost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if hero:frost.name="HallFrost"
 b.add_child(frost)
 for j in range(16):
  var c=x-.753+j*.1004
  q(c,.378,-1.501,.079,.471,.175,"c6c0ae","metal")
  r(c,.378,-1.577,.04,.432,"eee4d1","gloss")
 for y in [.182,.594]:
  pole(x-1.52,y,-1.492,x+1.52,y,-1.492,.038,"d2cbbb")
  for k in [-1.,1.]:
   q(x+k*.792,y,-1.492,.096,.106,.141,"958574","metal")
 r(x+.824,.57,-1.549,.058,.033,"a0583c","metal")
func _classroom():
 _shell(1.)
 # Transom windows towards the corridor.
 for x in [15.65,18.5,21.35]:
  for k in [-1.,1.]:
   q(x,2.448,-11.+k*.141,2.382,1.034,.082,"71442a","wood")
   q(x,2.448,-11.+k*.187,2.215,.853,.023,"536f75","glass")
   for j in range(5):q(x-.785+j*.397,2.448,-11.+k*.21,.037,.885,.051,"6c482f","wood")
 # Wood-panel back wall, announcements and a coat hook.
 q(11.084,1.956,-6.26,.101,1.417,4.322,"765034","wood")
 q(11.138,1.943,-6.26,.021,1.298,4.17,"275454","cloth")
 type(11.157,2.404,-6.248,"有  声  自  习   ·   201",.173,"e5d6ad",HALF)
 for j in range(5):
  var z=-4.839-j*.696
  q(11.16,1.794,z,.012,.736,.578,["d2d9d6","e0c997","cdd8de","ddcbb5","b3c0bb"][j],"paper")
  for v in range(8):
   q(11.174,2.023-v*.057,z,.018,.01,.354+rng.randf_range(-.032,.071),"576e6a","paper")
  o(11.191,2.113,z,.034,.034,.034,"9a543e")
 # Layered slate faces; flour-dusted chalk, nearly erased theorem and cloth eraser.
 var x=25.65
 q(x,1.883,-6.053,.128,1.919,6.371,"694021","wood")
 q(x-.066,1.873,-6.053,.034,1.775,6.198,"183934","matte")
 q(x-.111,.933,-6.053,.211,.033,6.441,"827c65","metal")
 q(x-.211,.959,-6.053,.025,.052,6.444,OAK,"wood")
 for z in [-7.715,-4.72]:q(x-.102,1.876,z,.041,1.803,.055,LOCK,"metal")
 type(25.541,2.421,-6.18,"罗尔定理",.186,"e3dfb5",-HALF)
 type(25.542,2.047,-6.186,"f (x)   在  [a, b]  连续",.138,"d7d8c9",-HALF)
 type(25.542,1.745,-6.186,"f (x)   在  (a, b)  可导",.138,"d7d8c9",-HALF)
 type(25.54,1.364,-6.217,"f (a)   =   ?",.187,"edc77c",-HALF).name="HallChalk"
 type(25.545,2.451,-3.97,"倒 计 时",.139,"d6dfd1",-HALF)
 type(25.545,1.978,-3.97,"7  天",.261,"edc77c",-HALF)
 type(25.545,1.571,-3.97,"别忘带铅笔",.117,"d4dacf",-HALF)
 # Graph and tangent.
 pole(25.546,1.348,-9.,25.546,1.348,-7.87,.009,"bec9b8","paper")
 pole(25.546,1.288,-8.917,25.546,2.358,-8.917,.009,"bec9b8","paper")
 for j in range(16):
  var z=-8.85+.056*j
  pole(25.545,1.632+.512*sin(PI*j/16.),z,25.545,1.632+.512*sin(PI*(j+1)/16.),z+.056,.011,"ebc282","paper")
 q(25.544,2.144,-8.401,.011,.016,.737,"e8d7c1","paper")
 for j in range(6):
  var z=-7.56+rng.randf()*.37
  pole(25.483,.96,z,25.479,.96,z+.069,.006,PAPER,"paper")
 q(25.491,.983,-5.764,.087,.059,.17,"986644","wood")
 _clock(Vector3(25.533,3.335,-6.042))
 # Teacher's lectern.
 q(24.212,.519,-6.193,.547,1.023,2.53,"74482d","wood",true)
 q(24.212,1.053,-6.193,.79,.071,2.81,"956443","wood")
 for j in range(3):
  q(23.935,.52,-6.971+j*.791,.06,.71,.67,"936042","wood")
  q(23.903,.522,-6.971+j*.791,.027,.62,.584,"704128","wood")
 _pile(24.277,1.091,-6.918,3)
 q(24.16,1.148,-5.873,.181,.11,.411,"47433b","metal")
 pole(24.21,1.113,-5.916,24.428,1.46,-5.864,.013,"273231")
 pole(24.428,1.46,-5.864,24.522,1.463,-5.807,.021,"172127")
 for j in range(5):
  var dx=14.64+j*1.9
  for k in range(3):
   var dz=-3.325-k*2.863
   var hero=j==1 and k==0
   _pair(dx,dz,hero)
   if hero: _desk()
   elif (j*3+k)%4==1:_pile(dx,.806,dz-.324,2)
   elif (j*3+k)%3==1:_bottle(dx+.135,.805,dz+.385)
   elif (j+k)%5==0:_pack(dx-.517,.455,dz+.456)
func _clock(pos):
 pole(pos.x,pos.y,pos.z,pos.x-.091,pos.y,pos.z,.31,"3d4641")
 pole(pos.x-.09,pos.y,pos.z,pos.x-.104,pos.y,pos.z,.274,"e6e1cf","paper")
 for j in 12:
  var a=j*TAU/12.
  pole(pos.x-.111,pos.y+.216*cos(a),pos.z+.216*sin(a),pos.x-.111,pos.y+.255*cos(a),pos.z+.255*sin(a),.01,"535550")
 # The wall clock keeps the chapter time, including the fractional hour.
 var minute=16. if dark else 47.
 var hour=9. if dark else 4.
 var a1=TAU*(hour+minute/60.)/12.
 var a2=TAU*minute/60.
 for a in [a1,a2]:
  var span=.201 if a==a2 else .143
  pole(pos.x-.119,pos.y,pos.z,pos.x-.122,pos.y+span*cos(a),pos.z+span*sin(a),.008 if a==a2 else .013,INK)
 o(pos.x-.124,pos.y,pos.z,.042,.049,.049,"aa432a")
func _pair(x,z,hero):
 var c="986039" if hero else ["805134","935d38","8b5735"][rng.randi_range(0,2)]
 # One floor collider per pair, upper relief and individual corner brackets.
 for k in [-1.,1.]:
  var t=z+k*.495
  q(x,.776,t,.665,.048,.98,c,"wood",true)
  q(x,.741,t,.607,.031,.951,"623a23","wood")
  q(x+.241,.573,t,.034,.326,.873,"71482e","wood",true)
  q(x+.026,.516,t,.46,.032,.87,"694733","wood")
  for u in [-1.,1.]:
   for v in [-1.,1.]:
    var sx=x+u*.237;var sz=t+v*.418
    q(sx,.36,sz,.044,.728,.048,LOCK,"metal")
    r(sx,.033,sz,.034,.062,"232b2a")
   q(x,.278,t+u*.418,.473,.026,.03,"464943","metal")
  var back=x-.611+rng.randf_range(-.055,.068)
  if hero:back=15.88 if k>0 else 15.84
  # Both hero seats are interaction targets, never blockers.
  q(back,.451,t,.457,.046,.493,"976242","wood",not hero)
  q(back-.221,.749,t,.044,.259,.504,"885539","wood")
  q(back-.22,.877,t,.05,.029,.488,"ad744b","wood")
  for u in [-1.,1.]:
   var z0=t+.202*u
   q(back-.17,.416,z0,.035,.81,.034,LOCK,"metal")
   q(back+.157,.216,z0,.036,.43,.035,LOCK,"metal")
   q(back,.363,z0,.36,.022,.024,LOCK,"metal")
   o(back-.246,.785,z0,.019,.019,.019,PEWTER,"metal")
func _oak(x,y,z,w,d,desktop):
 var mesh=MeshInstance3D.new()
 mesh.mesh=PlaneMesh.new();mesh.mesh.size=Vector2(w,d)
 mesh.position=Vector3(x,y,z)
 var mat=ShaderMaterial.new();mat.shader=OAK_GRAIN
 mat.set_shader_parameter("pat",b.NOISE)
 mat.set_shader_parameter("night",dark)
 mat.set_shader_parameter("desk",desktop)
 mesh.material_override=mat
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(mesh)
func _shadow(site,x,y,z,w,d,opacity=.85):
 var mesh=MeshInstance3D.new()
 mesh.mesh=PlaneMesh.new();mesh.mesh.size=Vector2(w,d)
 mesh.position=Vector3(x,y,z)
 var mat=StandardMaterial3D.new()
 mat.albedo_texture=CONTACT
 mat.albedo_color=Color(.027,.011,.009,opacity)
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mesh.material_override=mat
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 site.add_child(mesh)
func _pile(x,y,z,n):
 var cols=["9b3c30","284950","45605a","ad7847"]
 for j in range(n):
  var t=.038*j
  var a=rng.randf_range(-.147,.147)
  var c=cols[rng.randi_range(0,3)]
  q(x,y+t+.019,z,.239,.034,.176,PAPER,"paper",false,a)
  q(x,y+t+.038,z,.244,.004,.185,c,"paper",false,a)
  q(x-.119,y+t+.018,z,.009,.037,.18,c,"paper",false,a)
func _pack(x,y,z):
 q(x,y+.173,z,.231,.35,.307,"2c4850","cloth")
 o(x,y+.353,z,.231,.126,.306,"345462","cloth")
 q(x+.115,y+.103,z,.07,.158,.221,"3d6471","cloth")
 pole(x,y+.361,z-.083,x,y+.458,z-.058,.009,INK)
 pole(x,y+.453,z-.06,x,y+.453,z+.066,.01,INK)
 pole(x,y+.455,z+.064,x,y+.361,z+.083,.009,INK)
 q(x+.15,y+.143,z,.009,.051,.093,"b18a54")
func _bottle(x,y,z):
 r(x,y+.122,z,.038,.24,"8e4833","gloss")
 r(x,y+.222,z,.041,.015,PEWTER,"metal")
 r(x,y+.257,z,.042,.047,"d1bf9e","gloss")
func _item(n,p):
 var obj=Builder.new();obj.name=n;obj.night=dark;obj.position=p
 b.add_child(obj)
 return obj
func _flat(x,y,z,words,t,c):
 var l=type(x,y,z,words,t,c)
 l.basis=Basis(Vector3.UP,-HALF)*Basis(Vector3.RIGHT,-HALF)
func _desk():
 # Open exercise book. Thin changes of level along the spine, paper edges,
 # two colors of pen, torn endpaper and red cloth place marker.
 var x=16.565
 var z=-3.781
 for offset in [-.495,.495]:_oak(16.54,.8005,-3.325+offset,.665,.98,true)
 q(x,.805,z,.328,.008,.453,"714836","cloth")
 for k in [-1.,1.]:
  q(x,.814,z+k*.109,.314,.017,.215,"d5c39c","paper")
  for j in range(5):
   var t=z+k*(.018+j*.042)
   var y=.82+.007*sin(j*PI*.23)
   q(x,y,t,.309,.009,.043,"efe2c3","paper")
  for i in range(10):
   var u=x+.117-i*.026
   q(u,.833,z+k*.114,.001,.0008,.16,"acb4ae","paper")
   if i>=4:
    for j in range(4):
     q(u+.006,.834,z+k*(.05+j*.038),.0025,.001,.01+rng.randf()*.022,"566668" if j!=1 else "a15d4b","paper")
 _flat(x+.082,.836,z-.108,"错题集",.029,"283a3c")
 _flat(x+.08,.836,z+.11,"12 / 17",.022,"8b4c3e")
 q(x-.072,.835,z,.201,.003,.017,"b12c1b","cloth")
 q(x-.175,.821,z,.007,.031,.017,"a12e20","cloth")
 q(x-.268,.805,z,.187,.005,.018,"ac3126","cloth")
 q(x-.361,.744,z,.008,.125,.018,"a12d20","cloth")
 for j in range(3):
  q(x-.061+j*.067,.818,z-.231,.041,.004,.027,["d87951","689696","cdaf53"][j],"paper")
 # Pale wood HB pencil with a graphite tip, ferrule and worn eraser.
 pole(16.773,.807,-3.967,16.821,.807,-3.749,.0055,"d39141","wood")
 pole(16.821,.807,-3.749,16.823,.807,-3.737,.0057,"ccab72","metal")
 pole(16.823,.807,-3.737,16.825,.807,-3.724,.0059,"c16b4c","cloth")
 pole(16.77,.807,-3.977,16.773,.807,-3.967,.0035,"d7b379","wood")
 pole(16.769,.807,-3.982,16.77,.807,-3.977,.0019,"273133","matte")
 # Translucent pencil case, upper edge zip pull and visible stationery.
 q(16.728,.839,-3.434,.101,.069,.273,"b9b2a74b","glass")
 for k in [-1.,1.]:
  q(16.728,.805,-3.434+k*.131,.099,.007,.008,"624630","cloth")
  q(16.728,.876,-3.434+k*.131,.099,.007,.008,"624630","cloth")
  for i in [-1.,1.]:
   q(16.728+k*.049,.841,-3.434+i*.131,.006,.072,.006,"c5936b","cloth")
 q(16.727,.877,-3.434,.007,.004,.274,"ad9177","metal")
 q(16.739,.881,-3.531,.023,.006,.013,"dbac64","metal")
 for j in range(3):
  pole(16.702+j*.023,.819,-3.526,16.708+j*.019,.818,-3.337,.009,["80522f","edeabc","253f42"][j],"paper")
 # Orange, stem, leaf, spiral-bound cards, recording light.
 var t=_item("HallOrange",b.marks.orange)
 _shadow(t,-.011,-.053,0.,.207,.162)
 t.ball(Vector3(0,-.004,0),Vector3(.112,.101,.109),"ec721d","gloss")
 t.rod(Vector3(0,.044,0),Vector3(.014,.079,-.008),.004,"614f2b","wood")
 t.ball(Vector3(.04,.065,.001),Vector3(.084,.016,.039),"69743a","cloth")
 t.ball(Vector3(.029,.064,-.023),Vector3(.046,.012,.035),"445734","cloth")
 t.finish()
 t=_item("HallCard",Vector3(16.455,.815,-4.109))
 _shadow(t,-.009,-.013,0.,.219,.182)
 for j in range(7):t.box(Vector3(.001*j,-.012+j*.003,0),Vector3(.143,.003,.107),"dfd0b7",false,-.108+j*.015,"paper")
 for j in range(3):t.box(Vector3(.025-j*.026,.011,0),Vector3(.002,.001,.059),"816e55")
 for j in range(8):
  var a=TAU*j/8.;var c=TAU*(j+1)/8.
  t.rod(Vector3(.055+.02*cos(a),.018+.019*sin(a),-.033),Vector3(.055+.02*cos(c),.018+.019*sin(c),-.033),.002,"a48c6c","metal")
 t.finish()
 t=_item("HallPen",Vector3(16.533,.817,-3.278))
 _shadow(t,-.007,-.015,0.,.236,.105)
 t.box(Vector3.ZERO,Vector3(.148,.032,.051),"10191c",false,.0,"metal")
 t.box(Vector3(.012,.017,0),Vector3(.042,.004,.033),"405755",false,.0,"glass")
 t.box(Vector3(.013,.02,0),Vector3(.031,.001,.006),"91aa8b",false,.0,"glow")
 for j in range(6):t.box(Vector3(.039+j*.005,.018,0),Vector3(.002,.001,.035),"4d5554",false,.0,"metal")
 t.cyl(Vector3(-.041,.018,0),.012,.004,"913932",false,"gloss")
 t.cyl(Vector3(-.041,.021,0),.006,.004,"ff4830",false,"glow")
 t.box(Vector3(-.075,0,0),Vector3(.003,.009,.015),"34312e")
 t.finish()
 _pack(16.946,.024,-4.039)
func _upstairs():
 _shell(-1.)
 _wall(-18.35,-11.,14.892,.209)
 q(-13.,1.409,-10.824,2.164,2.822,.127,"71472d","wood")
 for k in [-1.,1.]:
  q(-13.+.517*k,1.818,-10.739,.838,1.583,.059,"66858e","glass")
  q(-13.+.517*k,.58,-10.739,.832,.72,.057,"8b5942","wood")
  r(-13.+.157*k,1.227,-10.672,.025,.512,BRASS,"metal")
 q(-13.,3.029,-10.764,2.426,.346,.092,"304e4a")
 type(-13.,3.029,-10.69,"下 楼    /    201",.151,"f6deaa")
 q(-18.526,2.063,-10.824,6.217,1.945,.091,"6f4839","wood")
 q(-18.526,2.063,-10.754,6.066,1.832,.063,"254545")
 type(-18.6,2.651,-10.698,"第一教学馆   /   四楼中厅   ·   共享自习空间",.191,"ecd9a5")
 type(-18.6,2.354,-10.695,"按月预约       按号入座       请携带本人玉兰卡",.087,"b1d5cc")
 for j in range(12):
  var u=-21.041+j*.464
  var c=["d9bd77","b4bca4","d9baa1","a3a991"][j%4]
  for i in range(2):
   q(u,1.484+.49*i,-10.703,.36,.372,.007,c,"paper")
   for k in 4:q(u,1.413+.051*k+.49*i,-10.698,.228,.006,.003,"536154")
 for j in range(3):
  var x=-14.612-j*3.783
  for u in [-1.,1.]:
   _study(x,-5.868+u*2.068,j==1 and u==1.)
 for x in [-24.48,-22.49]:
  _shelf(x)
 # Study station under green lamp and red recording beacon.
 q(-18.2,.792,-4.879,.46,.096,.244,"3c4643","metal")
 q(-18.18,.851,-4.89,.276,.034,.157,"1c2729","gloss")
 q(-18.19,.869,-4.859,.139,.015,.059,"84c592","glow")
 r(-18.302,.873,-4.891,.022,.018,"ff4031","glow")
 for j in range(5):q(-18.236+j*.022,.881,-4.851,.014,.009,.042,"a4ffb9","glow")
 for k in [-1.,1.]:
  pole(-18.20+.192*k,.83,-4.953,-18.20+.192*k,.891,-5.02,.009,INK)
 _shadow(b,-18.2,.781,-4.906,.61,.342)
 _shadow(b,-18.899,.782,-4.918,.217,.242)
 for j in range(7):
  var a=j*.181
  var c=a+.181
  pole(-18.112-a*.39,.792,-4.947+.103*sin(4.*a),-18.112-c*.39,.792,-4.947+.103*sin(4.*c),.005,"333836")
 pole(-18.609,.792,-5.04,-18.626,.796,-5.03,.012,INK)
 _flat(-18.64,.789,-4.85,"共享充电",.047,"3e413e")
 q(-18.898,.864,-4.918,.147,.166,.121,"4a645a","metal")
 pole(-18.901,.919,-4.924,-18.936,1.288,-4.917,.028,BRASS)
 pole(-18.936,1.287,-4.917,-18.688,1.481,-4.92,.028,BRASS)
 q(-18.56,1.45,-4.918,.398,.121,.213,"326553","gloss")
 q(-18.56,1.375,-4.918,.336,.027,.155,"ffd587","glow")
func _study(x,z,focus):
 var sx=1.25
 q(x,.746,z,sx,.067,2.612,"ac7c50","wood",true)
 for t in [-1.,1.]:
  for u in [-1.,1.]:
   q(x+t*.514,.372,z+1.149*u,.084,.723,.081,LOCK,"metal")
   var a=x+t*.927
   q(a,.456,z+.593*u,.436,.072,.477,"88653f","wood",true)
   q(a+.186*t,.72,z+.592*u,.068,.313,.487,"775239","wood")
   for k in [-1.,1.]:
    q(a+.168*t,.409,z+.596*u+.206*k,.029,.811,.032,LOCK,"metal")
    q(a-.171*t,.227,z+.596*u+.206*k,.029,.443,.032,LOCK,"metal")
  q(x,.899,z+.668*t,.12,.233,.192,"e4d9bd","gloss")
  for k in [-1.,1.]:o(x+.062*k,.906,z+.668*t,.012,.067,.077,"474849")
 q(x,.951,z,.042,.294,1.079,"437267","cloth")
 _pile(x-.282,.784,z+.537,3)
 if not focus:_bottle(x+.36,.785,z-.442)

func _shelf(x):
 q(x,1.143,-10.562,1.924,2.285,.424,"7b4f36","wood",true)
 for i in range(5):
  var top=.172+i*.404
  q(x,top,-10.273,1.935,.038,.221,"93603b","wood")
  for j in range(13):
   var h=rng.randf_range(.208,.361)
   var c=["a28853","51726b","984932","c49b78","65726d"][j%5]
   q(x-.826+j*.139,top+.02+h*.5,-10.253,.102,h,.154,c,"paper")
   q(x-.826+j*.139,top+.088,-10.17,.081,.012,.015,PAPER,"paper")
func _lamps():
 # One bank of local lights per zone. The fixture mesh stays readable when off.
 b.light(Vector3(0,3.64,1.71),"ffbe77",1.74,7.85)
 b.light(Vector3(-8.94,3.44,10.48),"ffb568",1.61,6.37)
 b.light(Vector3(8.94,3.44,10.48),"ffb568",1.61,6.37)
 b.light(Vector3(0,3.288,-4.51),"ffc37a",1.35 if dark else 2.37,8.39)
 b.light(Vector3(0,3.29,-12.6),"9cd0eb" if dark else "ffcda3",1.38 if dark else 2.41,9.84)
 b.light(Vector3(12.89,3.274,-13.18),"8ecbd9" if dark else "ffcd8b",1.16 if dark else 1.99,8.55)
 b.light(Vector3(24.,3.24,-13.2),"8dbccd" if dark else "ffcc8e",.91 if dark else 1.78,7.99)
 b.light(Vector3(16.73,2.973,-3.62),"ffc783",1.83 if dark else 2.538,6.57)
 b.light(Vector3(15.73,2.284,-.783),"87c9ff",1.41,5.648)
 b.light(Vector3(22.611,3.133,-6.2),"8eafdf" if dark else "ffba68",.91 if dark else 2.936,9.43)
 b.light(Vector3(14.169,3.14,-8.09),"85bbe4" if dark else "ffba76",.737 if dark else 1.987,6.29)
 b.light(Vector3(-18.273,1.309,-4.92),"ffb660",1.284,2.32)
 b.light(Vector3(-15.336,3.12,-8.04),"ffbd75",2.82,8.2)
 b.light(Vector3(-21.41,3.117,-4.869),"ffd49d",2.441,7.13)
 b.light(Vector3(-23.31,2.837,-9.188),"b2d6fa",1.41,7.12)

# The published building record dates the original three-storey hall to 1952,
# with a fourth storey added in 1984. The gallery here is an original exhibit.
func _period_detail():
 for k in [-1.,1.]:
  for z in [-2.77,-8.41,-13.61]:
   var x=3.36*k
   for i in [-1.,1.]:
    for j in [-1.,1.]:
     r(x+i*.239,2.651,z+j*.232,.046,2.37,"d1c7ad","wall")
     r(x+i*.239,3.812,z+j*.232,.073,.064,"ad946e","wall")
     o(x+i*.239,3.887,z+j*.232,.144,.112,.144,"bbab92","wall")
   q(x,1.498,z,.566,.047,.556,"bab39f","wall")
   _shadow(b,x,.01,z,1.14,1.1)
  # Turned wood spindles, bulbous lower collars and a double stringer.
  for i in 12:
   var z=-16.-.306*i
   var y=.09+.166*i
   r(2.*k,y+.21,z,.078,.08,"503227","wood")
   o(2.*k,y+.33,z,.157,.221,.157,"815032","wood")
   r(2.*k,y+.47,z,.074,.049,"533526","wood")
   r(2.*k,y+.681,z,.069,.058,"b18455","wood")
   if i%2==1:
    var a=Vector3(2.*k,y+.488,z+.153)
    for j in 12:
     var u=TAU*j/12.
     var v=TAU*(j+1)/12.
     b.rod(a+Vector3(0,.13*cos(u)-.045*sin(u),.10*sin(u)),a+Vector3(0,.13*cos(v)-.045*sin(v),.10*sin(v)),.014,"8b6545","metal")
  pole(2.*k,.261,-15.74,2.*k,2.282,-19.46,.061,"553321","wood")
  pole(2.*k,.847,-15.74,2.*k,2.868,-19.46,.039,"a97544","wood")
  for v in [[.116,.176,.152],[.282,.137,.056],[.865,.126,.082],[1.046,.131,.082]]:
   r(2.*k,v[0],-15.734,v[1],v[2],"543521","wood")
  # Recessed wooden plaques beside the stair, inset in brass.
  var x=k*3.753
  q(x,2.05,-15.806,2.209,1.349,.093,"6b4735","wood")
  q(x,2.05,-15.748,2.12,1.263,.043,"bf904b","metal")
  q(x,2.05,-15.719,2.078,1.22,.028,INK)
  for j in [-1.,1.]:
   for h in [-1.,1.]:o(x+j*.985,2.05+h*.563,-15.695,.031,.031,.018,"dec188","metal")
 # A shallow relief of the original facade. Three storeys in the drawing.
 var xx=-3.753
 type(xx,2.503,-15.681,"第一教学馆    /    1952",.131,"ffe4a4")
 for i in range(-7,8):
  var x=xx+i*.115
  var rise=.045 if absi(i)<2 else 0.
  q(x,2.049,-15.691,.115,.437+rise*2.,.017,"c0985e","metal")
  q(x,2.278+rise,-15.676,.116,.026,.019,"ffda98","metal")
  for j in 3:
   q(x,1.92+j*.132,-15.669,.065,.091,.014,"294344")
 q(xx,1.817,-15.663,1.87,.026,.025,"dfbd82","metal")
 q(xx,1.92,-15.646,.186,.19,.015,"214447")
 for side in [-1.,1.]:q(xx+.121*side,1.927,-15.631,.021,.207,.013,"f0c688")
 for j in 10:
  q(xx,2.31+.01*j,-15.638,.41-.04*j,.011,.016,"d7b273","metal")
 type(xx,1.637,-15.678,"1984  增建一层       2017  翻修后开放",.077,"ebddc1")
 type(3.755,2.445,-15.681,"自习空间   /   A1 区 08",.123,"ffd69a")
 for j in 3:
  var y=2.154-j*.251
  q(3.753,y+.124,-15.685,1.794,.009,.006,"b7976b")
  type(3.122,y,-15.674,str(4-j)+"F",.122,"ffcb75")
  type(3.987,y,-15.674,["中厅    共享自习空间","301    302    有声自习","201    202    有声自习"][j],.099,"f2e3cc")
 # Strapped umbrellas tucked into the return bin, one handle marked in tape.
 var cx=3.674
 r(cx,.269,-5.159,.248,.539,"243d40","metal")
 r(cx,.528,-5.159,.259,.036,"a9875c","metal")
 r(cx,.549,-5.159,.226,.008,"152326")
 for i in 3:
  var x=cx+(i-1)*.117
  var z=-5.154-.095*(i%2)
  r(x,.694,z,.053,.365,["385458","842929","38475c"][i],"cloth")
  r(x,.762,z,.055,.037,"313a3f","cloth")
  r(x,.955,z,.014,.225,"331f19","wood")
  for j in 10:
   var a=PI*j*.1
   var v=a+PI*.1
   pole(x+.051*(1.-cos(a)),1.061+.056*sin(a),z,x+.051*(1.-cos(v)),1.061+.056*sin(v),z,.015,"f7ede3" if i==1 and j<4 else "68432d","wood")
 # Coffer beadwork inside the two principal ceiling bays.
 for z in [-6.05,-11.]:
  r(0,4.289,z,.619,.076,"b3a482","wall")
  r(0,4.236,z,.544,.046,"d0cab4","wall")
  r(0,4.19,z,.255,.082,"aa956d","wall")
  for j in range(12):
   var a=j*TAU/12.
   o(.395*cos(a),4.211,z+.395*sin(a),.126,.041,.126,"aa956d","wall")

func _study_detail():
 # Seven chalk suns echo the note on the teacher's desk.
 for i in 7:
  var z=-4.48+i*.176
  var y=1.30+.019*sin(i*2.5)
  for j in 12:
   var a=j*TAU/12.
   var v=a+TAU/12.
   pole(25.542,y+.039*cos(a),z+.039*sin(a),25.542,y+.04*cos(v),z+.038*sin(v),.004,"efc786","paper")
   if j%2==0:pole(25.541,y+.055*cos(a),z+.055*sin(a),25.541,y+.076*cos(a),z+.076*sin(a),.004,"e1b273","paper")
 # Dust left by a felt eraser is local to 201; never tint the entire scene.
 var chalk=MeshInstance3D.new()
 var card=QuadMesh.new()
 card.size=Vector2(6.184,1.756)
 chalk.mesh=card;chalk.name="201Slate";chalk.position=Vector3(25.562,1.873,-6.053)
 chalk.rotation.y=-HALF
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://winter/place_inlay.gdshader")
 mat.set_shader_parameter("pat",b.NOISE)
 chalk.material_override=mat
 chalk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(chalk)
 # A four-seat booking station. The seat numbers are fictional.
 for i in 6:
  var x=-14.612-floori(i/2.)*3.783
  var z=-5.868+(-2.068 if i%2==0 else 2.068)
  for u in [-1.,1.]:
   q(x+u*.022,.984,z-.299,.006,.118,.314,"24494f","matte")
   q(x+u*.027,.934,z-.299,.006,.009,.302,"cba565","metal")
   type(x+u*.035,.985,z-.299,"预约座位   "+str(101+i*4+(1 if u>0. else 0)),.032,"ffda9c",u*HALF)
 type(-18.56,1.451,-4.799,"4F    ·    中厅",.035,"f6e4ac")
 _exam_pack(16.583,.802,-2.601)
 # The transparent pouch, pen and exam handwarmers sit by the recorder.
 q(-18.707,.786,-4.531,.313,.01,.227,"eee2bc","paper")
 q(-18.69,.80,-4.563,.22,.016,.108,"dd7149","paper")
 q(-18.705,.829,-4.528,.329,.069,.248,"efe8c33a","glass")
 q(-18.549,.828,-4.534,.012,.061,.251,"23504f","cloth")
 _flat(-18.69,.867,-4.545,"暖  贴",.043,"8c372c")
 pole(-18.862,.831,-4.454,-18.639,.833,-4.454,.008,"214047")
 pole(-18.641,.831,-4.454,-18.617,.831,-4.454,.007,"b58445")

func _exam_pack(x,y,z):
 # Original bag and winter stationery based on the campus exam care package.
 q(x,y+.146,z,.29,.292,.098,"1e6654","cloth")
 q(x,y+.277,z,.304,.018,.112,"184937","cloth")
 q(x,y+.295,z,.248,.002,.062,"14312e","cloth")
 for s in [-1.,1.]:
  var a=x+s*.143
  q(a,y+.135,z,.013,.269,.084,"124233","cloth")
  var zz=z+.05*s
  for j in 12:
   var h=j*PI/12.;var v=h+PI/12.
   pole(x+.077*cos(h),y+.286+.094*sin(h),zz,x+.077*cos(v),y+.286+.094*sin(v),zz,.008,"b6d796","cloth")
  q(x,y+.037,zz,.279,.011,.006,"ecc56e","paper")
  for j in 13:
   var u=x-.119+j*.02
   var h=.014+.022*absf(cos(j*.66))
   q(u,y+.043+h*.5,zz+s*.004,.009,h,.004,"488264","paper")
  type(x,y+.192,zz+s*.008,"大工告成",.055,"ffeda2",PI if s<0. else 0.)
  type(x,y+.124,zz+s*.008,"金 榜 题 名",.027,"e3efd5",PI if s<0. else 0.)
 _shadow(b,x,y+.004,z,.552,.225)
