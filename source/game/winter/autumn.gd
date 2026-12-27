extends RefCounted
# 《明年秋天》 · A short, fictional stretch of 银杏路 made for the group portrait.
const CROWN=preload("res://winter/autumn_crown.gdshader")
const BARK=preload("res://winter/autumn_bark.gdshader")
const LANE=preload("res://winter/autumn_lane.gdshader")
const WIND=preload("res://winter/autumn_wind.gdshader")
const GRIT=preload("res://art/cloud.png")
const MASK=preload("res://art/leafmask.png")
const HALF=PI*.5
const WOOD="aa542a"
const OAK="cd874c"
const IRON="263e42"
const BRASS="c9a05c"
const INK="283436"
const IVORY="efdfbe"
const WINE="a23227"
const YELLOW="ffc153"
const JADE="1b554c"
var b
var foliage
var bark:SurfaceTool
var leaves:SurfaceTool
var rng=RandomNumberGenerator.new()

func build(site,_night:bool):
 b=site;rng.seed=616161
 b.mark("start",Vector3(-.8,0,17.2))
 b.mark("leaf",Vector3(-1.98,.56,9.85),HALF)
 b.mark("chair",Vector3(2.4,.478,4.46))
 var lens=Vector3(0,1.37,-1.46)
 b.mark("photo",lens)
 var places={"lin":-.43,"self":.43,"zhao":-1.27,"zhou":1.27}
 for id in places:
  var dx=places[id]
  var p=Vector3(dx,0,-6.1 if absf(dx)<1. else -6.15)
  b.mark(id,p,atan2(p.x,p.z-lens.z))
 var source=MASK.get_image()
 if source and not source.is_compressed() and not source.has_mipmaps():
  source.generate_mipmaps()
  foliage=ImageTexture.create_from_image(source)
 else:foliage=MASK
 _ground()
 _grove()
 _drifting()
 _backdrop()
 _furniture()
 _study()
 _picnic()
 _cycle(2.85,11.24,"205c65")
 _cycle(-2.82,-1.23,"8e2e27")
 _camera()
 _light()
 foliage=null;bark=null;leaves=null;b=null

func _r(a,z):return rng.randf_range(a,z)
func _q(x,y,z,w,h,d,c,s="matte",solid=false,rot=0.):
 b.box(Vector3(x,y,z),Vector3(w,h,d),c,solid,rot,s)
func _d(x,y,z,r,h,c,s="metal",n=12):
 b.cyl(Vector3(x,y,z),r,h,c,false,s,n)
func _o(x,y,z,w,h,d,c,s="matte"):
 b.ball(Vector3(x,y,z),Vector3(w,h,d),c,s)
func _rod(x,y,z,x2,y2,z2,r,c,s="metal",n=8):
 b.rod(Vector3(x,y,z),Vector3(x2,y2,z2),r,c,s,n)
func _label(x,y,z,words,h,col=IVORY,rot=0.):
 return b.text(Vector3(x,y,z),words,h,col,rot)
func _flat(x,y,z,words,h,col=INK,rot=0.):
 var t=_label(x,y,z,words,h,col,rot)
 t.rotation.x=-HALF
func _mesh(geo,shader,params):
 var item=MeshInstance3D.new()
 var mat=ShaderMaterial.new()
 item.mesh=geo;mat.shader=shader
 for key in params:mat.set_shader_parameter(key,params[key])
 item.material_override=mat;b.add_child(item)
 return item
func _ground():
 var path=PlaneMesh.new()
 path.size=Vector2(154,190)
 var road=_mesh(path,LANE,{"grain":GRIT,"foliage":foliage})
 road.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for s in [-1.,1.]:
  b.block(s*3.53,5.,.28,32.)
  _q(s*3.49,.051,5.,.19,.109,80.,"ac9781","wall")
  for j in range(12):
   var z=-12.+j*3.
   _q(s*3.49,.104,z,.192,.008,.022,"735951")
   if j%4!=1:continue
   var x=3.236*s
   _q(x,.006,z,.257,.01,.528,"303735")
   for k in 11:_q(x,.017,z-.237+.047*k,.242,.015,.017,"636661","metal")
  for i in range(17):
   var z=-11.+i*2.
   _d(s*3.66,.334,z,.054,.696,IRON)
   _d(s*3.66,.11,z,.082,.162,IRON)
   _d(s*3.66,.637,z,.063,.038,BRASS)
   _o(s*3.66,.71,z,.095,.088,.095,IRON,"metal")
   if i==16:continue
   for h in [.24,.56]:_rod(s*3.66,h,z,s*3.66,h,z+2.,.022,IRON)
   for k in 5:
    var zz=z+.18+k*.402
    _rod(s*3.66,.24,zz,s*3.66,.56,zz,.012,IRON)
  for z in [-16.,-10.,-5.1,1.3,7.55,13.8,19.,23.]:
   if s==1. and z in [-5.1,7.55,19.]:continue
   if s==-1. and not z in [-5.1,7.55,19.]:continue
   _lamp(s*3.16,z)
func _lamp(x,z):
 _d(x,.067,z,.211,.134,"948775","wall")
 _d(x,.35,z,.112,.58,IRON)
 _d(x,1.652,z,.058,2.491,IRON)
 _d(x,.671,z,.091,.102,BRASS)
 _d(x,2.86,z,.145,.125,IRON)
 _d(x,2.923,z,.176,.037,BRASS)
 _o(x,3.108,z,.384,.439,.384,"ffbf78","glow")
 _d(x,3.305,z,.115,.061,IRON)
 _o(x,3.355,z,.078,.08,.078,BRASS,"metal")
 b.block(x,z,.342,.342)

# Tapered branch mesh, all the ginkgos share a single bark draw call.
func _bark_v(pos,n):
 bark.set_normal(n);bark.add_vertex(pos)
func _branch(p:Vector3,q:Vector3,r:float,end:float,N=5):
 var axis=p.direction_to(q)
 var t=axis.cross(Vector3.FORWARD if absf(axis.z)<.98 else Vector3.UP).normalized()
 var s=t.cross(axis)
 var orig=t
 for i in range(1,N+1):
  var a=TAU*i/N
  var next=t*cos(a)+s*sin(a)
  _bark_v(p+orig*r,orig);_bark_v(q+next*end,next);_bark_v(q+orig*end,orig)
  _bark_v(p+orig*r,orig);_bark_v(p+next*r,next);_bark_v(q+next*end,next)
  orig=next

func _card(p:Vector3,w:float,h:float,tint:Color,a:float):
 var u=Vector3(cos(a),0.,sin(a))
 var tilt=_r(-1.47,1.47)
 var v=(Vector3.UP*cos(tilt)+u.cross(Vector3.UP)*sin(tilt))*h*.5
 u*=w*.5
 var normal=(Vector3.UP*.68+u.normalized()*.33).normalized()
 leaves.set_color(tint);leaves.set_normal(normal)
 leaves.set_uv(Vector2.ZERO);leaves.add_vertex(p-u-v)
 leaves.set_uv(Vector2.RIGHT);leaves.add_vertex(p+u-v)
 leaves.set_uv(Vector2.ONE);leaves.add_vertex(p+u+v)
 leaves.set_uv(Vector2.ZERO);leaves.add_vertex(p-u-v)
 leaves.set_uv(Vector2.ONE);leaves.add_vertex(p+u+v)
 leaves.set_uv(Vector2.DOWN);leaves.add_vertex(p-u+v)

func _tree(x:float,z:float,size:float,kind:int=0,close=false):
 var base=Vector3(x,-.054,z)
 var t=size*.031
 var shift=Vector3(_r(-1.,1.),0.,_r(-.78,.78))
 var height=size*(.72 if kind else .9)
 var fork=base+shift*.29+Vector3.UP*height*.38
 _branch(base,fork,t,t*.64,10 if close else 6)
 var top=base+shift+Vector3.UP*height
 _branch(fork,top,t*.65,.022,7)
 var wide=size*(.432 if kind else .407)
 var warmth=_r(.04,.4)
 var count=14 if close else 9
 var spin=_r(-PI,PI)
 for j in count:
  var a=spin+2.4*j+_r(-.33,.33)
  var turn=Vector3(cos(a),0,sin(a))
  var h=float(j)/count
  var root=fork.lerp(top,h*.84)
  var tip=root+turn*wide*_r(.74,1.18)*(1.-.83*h)+Vector3.UP*_r(.12,.27)*size
  var section=root.lerp(tip,.58)-Vector3.UP*_r(.08,.29)+turn.rotated(Vector3.UP,HALF)*.14
  var crad=t*(1.-.73*h)*_r(.23,.47)
  _branch(root,section,crad,crad*.53)
  _branch(section,tip,crad*.54,.019)
  var card_size=size*(.18 if close else .273)
  for k in (4 if close else 2):
   var offset=Vector3(_r(-.86,.86),_r(-.9,.75),_r(-.86,.86))*size*.164
   var pt=tip+offset
   if close:_branch(section,pt,.026,.007,4)
   var tone=Color(kind*.5,clampf(warmth+h*.27+_r(.0,.48),0,1),_r(.2,.67)+h*.22,rng.randf())
   var length=_r(.79,1.44)*card_size
   _card(pt,length,length*_r(.71,1.27),tone,_r(-PI,PI))
   _card(pt,length*_r(.85,1.21),length*.96,tone,a)
  if not close:continue
  var spur=section+Vector3(_r(-.7,.7),_r(-.55,.55),_r(-.8,.8))
  _branch(root.lerp(section,.6),spur,.03,.011,4)
  _card(spur,1.66,1.73,Color(kind*.5,warmth,.23,rng.randf()),a+1.)
 if close:
  for j in 5:
   var dir=Vector3.RIGHT.rotated(Vector3.UP,j*1.26+spin)
   _branch(base+Vector3.UP*.58,base+dir*_r(.38,.72)+Vector3.DOWN*.039,.164,.095)
func _grove():
 bark=SurfaceTool.new();bark.begin(Mesh.PRIMITIVE_TRIANGLES)
 leaves=SurfaceTool.new();leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
 for signum in [-1.,1.]:
  for j in range(-5,9):
   var z=j*5.45-.48+_r(-.35,.35)
   _tree(signum*_r(4.18,4.5),z,_r(9.33,12.71),0,j>=-3 and j<=4)
   _tree(signum*_r(8.23,11.32),z+2.41,_r(6.17,10.02),1 if j%2==0 else 0)
   _tree(signum*_r(13.,17.),z,_r(9.3,12.7),2 if j%3==0 else 0)
  for j in range(11):
   _tree(signum*_r(3.9,7.3),-33.-j*4.57,_r(8.6,12.),1 if j%7==3 else 0)
  for j in range(620):
   var point=Vector3(_r(4.07,4.92)*signum,_r(.207,.524),_r(-26.,34.))
   var color=Color(1.,_r(0.,.55),_r(.03,.47),rng.randf())
   _card(point,_r(.74,1.18),_r(.74,1.27),color,_r(-PI,PI))
 _mesh(bark.commit(),BARK,{"grain":GRIT})
 _mesh(leaves.commit(),CROWN,{"foliage":foliage,"grain":GRIT})

# The same folded fan mesh is used for the bookmark, litter and windfall.
func _fan():
 var m=SurfaceTool.new()
 m.begin(Mesh.PRIMITIVE_TRIANGLES)
 var radius=[.88,.97,.99,.94,1.,.94,.73,.992,1.,.94,.96,.93,.87]
 m.set_normal(Vector3.UP)
 var prev=Vector3.ZERO
 for i in radius.size():
  var angle=(i-6)*.183
  var p=Vector3(.048*sin(angle)*radius[i],.003 if i%2==0 else .0009,.048*cos(angle)*radius[i]-.012)
  if i>0:
   m.set_uv(Vector2(.5,0));m.add_vertex(Vector3(.0,.001,-.014))
   m.set_uv(Vector2((i-1)/12.,1.));m.add_vertex(prev)
   m.set_uv(Vector2(i/12.,1.));m.add_vertex(p)
  prev=p
 m.set_uv(Vector2(.5,0))
 m.add_vertex(Vector3(-.0011,0,-.012));m.add_vertex(Vector3(.0011,0,-.012));m.add_vertex(Vector3(.0001,0,-.049))
 return m.commit()
func _drifting():
 var mm=MultiMesh.new()
 mm.mesh=_fan()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.use_custom_data=true
 mm.instance_count=1860
 for i in mm.instance_count:
  var airborne=i<96
  var x=_r(-5.,5.) if airborne else _r(-3.397,3.397)
  var z=_r(-13.,21.5)
  var size=_r(.89,1.87)
  var p=Vector3(x,.005+_r(0.,.009),z)
  mm.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(size,1,size)),p))
  mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1. if airborne else 0.))
 var inst=MultiMeshInstance3D.new()
 var mat=ShaderMaterial.new();mat.shader=WIND
 inst.multimesh=mm;inst.material_override=mat
 inst.custom_aabb=AABB(Vector3(-10,-2,-18),Vector3(20,15,47))
 inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(inst)

func _backdrop():
 for s in [-1,1]:
  for j in range(-2,3):
   var x=27.8*s
   var z=38.*j
   var h=[16.2,12.9,16.2,19.5,12.9][j+2]
   var clr=["c5b08e","c5aaa0","e4c89e","bca792","c29a79"][j+2]
   _q(x,h*.5,z,13.,h,34.,clr,"wall")
   _q(x,h,z,13.96,.47,34.81,"e4d2ba","wall")
   _q(x,h+.57,z,12.67,.91,33.74,"9f4333","brick")
   _q(x,h+1.,z,10.55,.69,32.94,"853d33","brick")
   _q(x,.53,z,13.2,1.,34.32,"907e74","tile")
   _q(21.1*s,2.21,z,2.25,4.44,6.1,"b69d88","wall")
   _q(20.01*s,1.74,z,.33,3.46,4.92,"283c44","gloss")
   _q(20.78*s,4.36,z,4.,.48,6.61,"ecdcbe","wall")
   for k in [-2.74,2.74]:
    _q(19.3*s,2.12,z+k,.44,4.25,.44,"eed7b3","wall")
   for i in range(1+roundi((h-3.)/3.3)):
    var y=2.16+i*3.3
    for k in range(-5,6):
     if i==0 and abs(k)<2:continue
     var cz=z+k*2.94
     var hue=["47626c","475966","383f45","516571","8c8269","524c40"][rng.randi_range(0,5)]
     _q(s*21.28,y,cz,.22,2.2,1.93,"ede2c9","wall")
     _q(s*21.155,y,cz,.049,1.97,1.68,hue,"glass")
     _q(s*21.119,y,cz,.055,2.,.065,"cebcac")
     _q(s*21.106,y+.477,cz,.055,.064,1.719,"cebcac")
     if i==0:_q(s*21.023,y-1.008,cz,.38,.134,1.98,"cdb999")
    _q(s*21.126,y+1.68,z,.47,.158,34.78,"c6ac90")
 for j in range(9):
  var x=-36+j*9.74
  _tree_terminus(x,-66.+_r(-6.,8.))
  _tree_terminus(x,51.+_r(-2.,8.))

 # Recessed loggia at the end of the avenue behind the portrait.
 for d in [-1.,1.]:
  var end=39.*d
  _q(.0,7.6,end,22.,15.2,9.8,"b99067","brick")
  _q(.0,14.96,end,23.,.57,10.43,"ece1c7","wall")
  _q(.0,15.54,end,21.,.63,9.5,"71382c","brick")
  for j in range(-4,5):
   for k in range(3):
    _q(j*2.39,6.23+3.24*k,end-d*4.98,1.88,2.52,.21,"e4ccb2","wall")
    _q(j*2.39,6.23+3.24*k,end-d*5.11,1.67,2.33,.09,"34414c","glass")
   _q(j*2.39,2.,end-5.012*d,1.94,2.74,.26,"34414c","glass")
  _q(.0,2.25,end-5.27*d,8.7,3.06,.52,"212e38","glass")
  _q(.0,4.08,end-6.45*d,11.11,.589,4.97,"d2b896","wall")
  _q(.0,4.41,end-6.45*d,11.31,.188,5.03,"ba7658","wall")
  for x in [-4.52,-2.77,2.77,4.52]:
   _d(x,2.08,end-8.168*d,.323,3.69,"eee3c8","wall")
   _d(x,.517,end-8.168*d,.455,.548,"d5c8b2","wall")
  for j in 3:
   _q(0,.083+j*.159,end-d*(7.411-.39*j),11.35,.169,6.12,"998779","wall")
func _tree_terminus(x,z):
 var h=_r(16.,31.)
 _q(x,h*.5,z,10.,h,15.,"c5b5a0","wall")
 _q(x,h-.09,z,10.72,.34,16.,"e2d1bd","wall")
 for j in range(1,int(h/3.42)):
  _q(x,3.44*j,z-7.54*signf(z),7.22,1.48,.22,"486271","glass")

func _furniture():
 for z in [-10.9,20.94]:
  b.block(0,z,7.29,.41)
  for x in [-3.,-1.54,.0,1.54,3.]:
   _d(x,.388,z,.066,.769,IRON)
   _d(x,.754,z,.064,.064,BRASS)
   _d(x,.055,z,.138,.103,INK)
   _o(x,.841,z,.15,.141,.15,INK,"metal")
  for x in [-3.,-1.54,0.,1.54]:
   var nx=x+1.54
   for k in range(7):
    var t=k/7.;var u=(k+1)/7.
    _rod(lerpf(x,nx,t),.68-.256*sin(t*PI),z,lerpf(x,nx,u),.68-.256*sin(u*PI),z,.013,IRON)
 # Enamelled thumb sign, Xuefu green frame and rivets.
 for p in [Vector2(-2.72,-8.915),Vector2(2.8,16.9)]:
  var x=p.x;var z=p.y
  _d(x,1.32,z,.049,2.65,INK)
  _d(x,.18,z,.086,.38,INK)
  _q(x,2.25,z,1.492,.579,.102,IVORY,"metal")
  _q(x,2.25,z+.04,1.442,.536,.042,JADE,"gloss")
  _label(x,2.306,z+.067,"银 杏 路",.212)
  _label(x,2.098,z+.067,"YINXING ROAD",.077)
  _q(x,2.25,z-.04,1.442,.536,.042,JADE,"gloss")
  _label(x,2.306,z-.067,"银 杏 路",.212,IVORY,PI)
  _label(x,2.098,z-.067,"YINXING ROAD",.077,IVORY,PI)
  for xx in [-.66,.66]:
   for yy in [-.208,.208]:_o(x+xx,2.25+yy,z+.064,.023,.022,.023,IVORY,"metal")
  b.block(x,z,.113,.118)

func _bench(x,z,s):
 var colors=["ab6834","a5562d","a36135","9b502a","b2763f","98452a"]
 for i in range(6):
  var cx=x+s*(-.226+i*.09)
  _q(cx,.437,z,.081,.061,2.03,colors[i],"wood")
  for u in [-.763,.763]:_d(cx,.467,z+u,.009,.004,BRASS)
 for i in range(4):
  _q(x+s*(.257+.018*i),.619+i*.108,z,.052,.098,2.03,colors[5-i],"wood")
 for k in [-1.,1.]:
  var cz=z+.763*k
  _q(x,.371,cz,.576,.091,.054,IRON,"metal")
  _rod(x-s*.24,.034,cz,x-s*.143,.406,cz,.035,IRON)
  _rod(x+s*.226,.034,cz,x+s*.116,.406,cz,.035,IRON)
  _rod(x+s*.216,.31,cz,x+s*.366,1.005,cz,.031,IRON)
  _rod(x-s*.244,.434,cz,x-s*.203,.63,cz,.024,IRON)
  _rod(x-s*.214,.627,cz,x+s*.26,.631,cz,.024,IRON)
  _q(x,.039,cz,.596,.047,.086,INK,"metal")
  for i in range(4):
   _o(x+s*(.229+.018*i),.619+i*.108,cz,.011,.023,.022,BRASS,"metal")
 _rod(x,.325,z-.76,x,.325,z+.76,.021,IRON)
 _q(x,.337,z,.521,.109,1.911,IRON,"metal",true)

func _study():
 _bench(-2.103,9.8,-1.)
 # An open revision book with a leaf pressed between the lined pages.
 _q(-2.067,.477,9.81,.401,.015,.546,WINE,"cloth")
 _q(-2.064,.496,9.81,.386,.04,.531,"dcc4a8","paper")
 for side in [-1.,1.]:
  _q(-2.065,.519,9.81+.132*side,.39,.012,.252,"d5cfbf","paper")
  for k in range(12):
   _q(-2.193+.026*k,.526,9.81+.135*side,.0014,.001,.211,"adb2a4","paper")
 _flat(-2.224,.529,9.676,"考 完 见",.032,"5a4334",HALF)
 for i in range(3):
  _q(-2.166+i*.027,.527,9.648,.0036,.001,.119,"4e5857")
 _q(-2.206,.529,9.977,.046,.011,.104,"ff9855","paper",false,-.086)
 _flat(-2.204,.537,9.978,"201",.023,WINE,HALF-.086)
 var paper=MeshInstance3D.new()
 paper.name="GoldenLeaf"
 paper.mesh=_fan()
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("ef9b11")
 mat.emission_enabled=true
 mat.emission=Color("d2571a")
 mat.emission_energy_multiplier=.27
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 paper.material_override=mat
 paper.scale=Vector3(2.56,1.76,2.56)
 paper.position=Vector3(-1.995,.534,9.865);paper.rotation.y=-2.12
 b.add_child(paper)
 _rod(-2.242,.539,9.594,-1.928,.539,9.617,.009,"274344")
 _rod(-1.984,.539,9.614,-1.951,.539,9.615,.011,BRASS)
 _q(-2.071,.486,10.317,.309,.027,.211,"7a3529","cloth",false,.14)
 _q(-2.071,.505,10.317,.298,.017,.198,"feefd0","paper",false,.14)
 _q(-2.071,.517,10.317,.314,.012,.211,"255151","paper",false,.14)
 _flat(-2.101,.526,10.312,"真题集",.039,IVORY,HALF+.14)
 # Canvas bag slouched against the seat.
 _q(-2.078,.651,9.236,.244,.339,.361,"ad774d","cloth")
 _q(-1.94,.624,9.236,.089,.217,.319,"ae6431","cloth")
 _q(-1.883,.696,9.236,.017,.067,.325,"dc9a57","cloth")
 for s in [-1.,1.]:
  _q(-1.871,.632,9.236+s*.095,.017,.171,.034,"713d2a","wood")
  _q(-1.858,.604,9.236+s*.095,.012,.044,.044,BRASS,"metal")
  _rod(-2.096,.807,9.236+s*.114,-2.096,.953,9.236+s*.064,.015,"8f573b","cloth")
 _rod(-2.096,.948,9.166,-2.096,.948,9.306,.015,"8f573b","cloth")
 _d(-2.063,.627,10.666,.057,.316,"27534d","gloss")
 _d(-2.063,.792,10.666,.05,.041,BRASS)
 _d(-2.063,.845,10.666,.054,.069,"be6c43","gloss")
 _label(-2.005,.63,10.666,"冬",.056,IVORY,HALF)
 b.light(Vector3(-1.86,1.06,9.91),"ffd397",.19,1.21)

func _picnic():
 # A table and two slatted seats, the near end of the east seat is empty.
 var x=2.85;var z=3.6
 for t in range(9):
  _q(x,.818,z+(t-4)*.103,1.34,.058,.094,OAK if t%3 else WOOD,"wood")
 for end in [-1.,1.]:
  var ex=x+.489*end
  _q(ex,.76,z,.064,.088,.847,INK,"metal")
  _rod(ex,.759,z-.326,ex,.055,z+.633,.04,IRON)
  _rod(ex,.759,z+.326,ex,.055,z-.633,.04,IRON)
  _q(ex,.357,z,.091,.104,1.925,IRON,"metal")
  _q(ex,.055,z,.105,.081,1.51,INK,"metal")
 for side in [-1.,1.]:
  for j in range(3):
   _q(x,.432,z+side*(.759+.105*j),1.45,.055,.096,WOOD if j==1 else OAK,"wood")
   for l in [-.489,.489]:_d(x+l,.462,z+side*(.759+.105*j),.009,.004,BRASS)
 _q(2.85,.401,4.46,1.381,.046,.289,IRON,"metal",true)
 _q(2.85,.401,2.74,1.381,.046,.289,IRON,"metal",true)
 _q(2.85,.765,3.6,1.337,.058,.891,IRON,"metal",true)
 # Contact print, negative sleeve and the cups from the library.
 _q(2.718,.856,3.601,.433,.009,.559,"be8a55","paper",false,.063)
 _q(2.717,.864,3.639,.363,.007,.454,"ffefd6","paper",false,-.076)
 var printout=MeshInstance3D.new()
 printout.mesh=PlaneMesh.new()
 printout.mesh.size=Vector2(.23,.396)
 var film=StandardMaterial3D.new()
 film.roughness=.42;film.albedo_texture=preload("res://winter/street_autumn.webp")
 printout.material_override=film
 printout.position=Vector3(2.77,.871,3.637)
 printout.rotation.y=-.076
 b.add_child(printout)
 _flat(2.566,.872,3.631,"那些没拍清的日子",.024,"78442c",-HALF-.076)
 for n in 2:
  var cx=3.18;var cz=3.35+n*.476
  _d(cx,.939,cz,.068,.188,"e8dfc2","paper")
  _d(cx,.939,cz,.071,.094,JADE if n==0 else WINE,"paper")
  _d(cx,1.035,cz,.076,.025,"eee5ce","paper")
  _d(cx,1.052,cz,.063,.02,"e2dbc5","paper")
  _q(cx-.034,1.065,cz,.011,.003,.036,"40382a")
  _label(cx-.075,.935,cz,["林","我"][n],.039,IVORY,-HALF)
 for k in 2:
  var cz=3.451+k*.281
  _o(2.34,.915,cz,.13,.119,.129,"ef8420","gloss")
  _d(2.34,.975,cz,.013,.011,"615d27")
  _o(2.369,.98,cz,.084,.011,.046,"48743b")
 _q(2.997,.878,3.363,.093,.057,.064,"222f35","gloss")
 _q(2.997,.912,3.362,.091,.013,.064,"905339")
 _d(2.985,.923,3.362,.018,.009,"ffe1a2")
 _label(2.946,.875,3.363,"400",.029,YELLOW,-HALF)

func _camera():
 var x=0.;var z=-1.247
 b.block(x,z,.71,.69)
 for i in range(3):
  var a=i*TAU/3.+.32
  var d=Vector3(.45*cos(a),0.,.45*sin(a))
  var base=Vector3(x,.045,z)+d
  var mid=Vector3(x,.554,z)+d*.54
  var head=Vector3(x,1.087,z)
  b.rod(base,mid,.018,"989589","metal")
  b.rod(mid,head,.029,INK,"metal")
  b.rod(mid,Vector3(x,.68,z),.009,IRON,"metal")
  _d(base.x,.032,base.z,.031,.059,INK)
  _d(mid.x,.569,mid.z,.031,.069,BRASS)
 _d(x,.993,z,.047,.584,IRON)
 _q(x,1.258,z,.164,.051,.121,INK,"metal")
 _q(x,1.369,z,.296,.186,.125,"272725","cloth")
 _q(x,1.433,z,.306,.056,.143,"9b9583","metal")
 _q(x,1.476,z,.12,.043,.129,IRON,"metal")
 _d(.106,1.465,z,.023,.03,WINE,"gloss")
 _d(-.102,1.466,z,.032,.028,INK)
 _q(.0,1.355,z+.069,.194,.114,.018,"2a5455","gloss")
 _label(0,1.354,z+.083,"10 s",.054)
 for k in 3:_o(.126,1.305+k*.034,z+.069,.018,.018,.016,BRASS,"metal")
 _rod(0,1.37,z-.047,0,1.37,z-.14,.089,INK,"gloss",20)
 _rod(0,1.37,z-.134,0,1.37,z-.154,.092,BRASS,"metal",20)
 _rod(0,1.37,z-.149,0,1.37,z-.162,.082,"20414e","glass",20)
 _q(.122,1.381,z-.064,.024,.024,.024,"ff4d25","glow")
func _light():
 b.light(Vector3(.12,2.61,-4.47),"fff4e3",.88,5.1)
 b.light(Vector3(-.36,2.28,11.3),"ffe2b9",.33,4.2)
 b.light(Vector3(2.26,2.13,3.32),"ffd4a5",.47,3.6)

func _cycle(x,z,col):
 # Parked parallel to the iron railing, with a wire basket and kickstand.
 b.block(x,z,.49,1.8)
 for s in [-1.,1.]:
  var hub=z+.556*s
  for j in range(18):
   var angle=TAU*j/18.
   var y=.342+.32*sin(angle);var k=hub+.32*cos(angle)
   var next=TAU*(j+1)/18.
   _rod(x,y,k,x,.342+.32*sin(next),hub+.32*cos(next),.024,"1a2226","matte",6)
   if j%2==0:_rod(x,.342,hub,x,y,k,.005,"a2b6ab","metal",4)
  _rod(x-.034,.342,hub,x+.034,.342,hub,.041,BRASS)
 _rod(x,.342,z+.556,x,.36,z,.018,col)
 _rod(x,.342,z+.556,x,.758,z+.164,.019,col)
 _rod(x,.342,z-.556,x,.993,z-.39,.024,col)
 _rod(x,.854,z+.214,x,.36,z,.021,col)
 _rod(x,.36,z,x,.736,z-.441,.032,col)
 _rod(x,.749,z+.164,x,.776,z-.453,.023,col)
 _rod(x-.224,.993,z-.39,x+.224,.993,z-.39,.016,INK)
 _rod(x-.047,.354,z+.036,x+.047,.354,z+.036,.076,IRON)
 _rod(x-.048,.312,z+.322,x-.222,.023,z+.389,.011,"575e55")
 _o(x,.889,z+.194,.174,.081,.294,INK,"cloth")
 for n in [-1.,1.]:
  _rod(x+n*.227,.99,z-.39,x+n*.244,.966,z-.218,.021,IRON)
  _rod(x+n*.138,.712,z-.673,x+n*.138,.903,z-.673,.011,IRON)
  _rod(x+n*.138,.712,z-.482,x+n*.138,.903,z-.482,.011,IRON)
 _q(x,.711,z-.578,.28,.028,.22,IRON,"metal")
 for k in range(5):
  var h=.748+.037*k
  for s in [-1.,1.]:
   _q(x+s*.138,h,z-.578,.009,.011,.198,IRON,"metal")
   _q(x,h,z-.578+s*.102,.28,.011,.009,IRON,"metal")
 _q(x,.787,z-.611,.224,.134,.133,"6e5341","cloth")
 _q(x,.88,z-.557,.217,.212,.059,"ece1bc","paper")
 _q(x,.836,z-.52,.203,.185,.031,col,"cloth")
