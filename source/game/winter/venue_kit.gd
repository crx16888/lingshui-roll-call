extends RefCounted
# Furnishings shared by the dining hall and the audiovisual reading room.
# Distances are metres.  y = 0 is the finished walking surface.
var w
var dark=false
var dice=RandomNumberGenerator.new()
var cv=PackedVector3Array()
var cn=PackedVector3Array()
var cc=PackedColorArray()
var shade_mat
var mist_mat

func begin(b,night:bool,seed_value:int):
 w=b;dark=night;dice.seed=seed_value
 cv.clear();cn.clear();cc.clear()

func bx(x,y,z,d,h,l,c,s="matte",body=false,yaw=0.0):
 w.box(Vector3(x,y,z),Vector3(d,h,l),c,body,yaw,s)
func cy(x,y,z,r,h,c,s="matte",n=16):
 w.cyl(Vector3(x,y,z),r,h,c,false,s,n)
func txt(x,y,z,s,h,c="faf8e8",yaw=0.0):
 w.text(Vector3(x,y,z),s,h,c,yaw)
func ln(p,q,r,c,s="matte"):
 w.rod(p,q,r,c,s,8)
func ell(x,y,z,d,h,l,c,s="matte"):
 w.ball(Vector3(x,y,z),Vector3(d,h,l),c,s)
func key(id,x,y,z,yaw=0.0):
 w.mark(id,Vector3(x,y,z),yaw)
func lit(x,y,z,color,amount,radius):
 w.light(Vector3(x,y,z),color,amount,radius)
func pick(colors):
 return colors[dice.randi_range(0,colors.size()-1)]
func rnd(lo,hi):
 return dice.randf_range(lo,hi)

# Bevelled profiles, desk lamps, honeycomb niches and fluted ceilings share
# one diffuse batch. Double-sided shading keeps thin borders legible.
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint):
 var n=(b-a).cross(c-a).normalized()
 var col=Color(tint)
 for p in [a,c,b,a,d,c]:
  cv.push_back(p)
  cn.push_back(n)
  cc.push_back(col)

func beam(a:Vector3,b:Vector3,wide:Vector3,deep:Vector3,front,edge):
 var u=wide*.5
 var v=deep*.5
 quad(a-u+v,b-u+v,b+u+v,a+u+v,front)
 quad(a+u-v,b+u-v,b-u-v,a-u-v,front)
 quad(a+u+v,b+u+v,b+u-v,a+u-v,edge)
 quad(a-u-v,b-u-v,b-u+v,a-u+v,edge)
 quad(a-u-v,a-u+v,a+u+v,a+u-v,edge)
 quad(b-u+v,b-u-v,b+u-v,b+u+v,edge)

func frustum(x,y,z,r0,r1,height,col,steps=16):
 var c=Vector3(x,y,z)
 for i in steps:
  var a=TAU*i/steps
  var d=TAU*(i+1)/steps
  var u=Vector3(cos(a),0,sin(a))
  var v=Vector3(cos(d),0,sin(d))
  quad(c+v*r0,c+u*r0,c+u*r1+Vector3.UP*height,c+v*r1+Vector3.UP*height,col)

func end_geometry():
 if cv.is_empty():return
 var shape=ArrayMesh.new()
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=cv
 arrays[Mesh.ARRAY_NORMAL]=cn
 arrays[Mesh.ARRAY_COLOR]=cc
 shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.vertex_color_is_srgb=true
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.roughness=.74
 shape.surface_set_material(0,m)
 var o=MeshInstance3D.new();o.name="CraftedFixtures"
 o.mesh=shape;w.add_child(o)
 cv.clear();cn.clear();cc.clear()

func shade(x,y,z,d,l):
 if DisplayServer.get_name()=="headless":return
 if shade_mat==null:
  shade_mat=StandardMaterial3D.new()
  shade_mat.albedo_texture=preload("res://art/contact.png")
  shade_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  shade_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  shade_mat.albedo_color=Color(.008,.016,.028,.7)
 var o=MeshInstance3D.new();var mesh=PlaneMesh.new()
 mesh.size=Vector2(d,l)
 mesh.material=shade_mat;o.mesh=mesh;o.name="SoftEdge"
 o.position=Vector3(x,y+.004,z)
 o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 w.add_child(o)

func mist(x,y,z,d,h):
 if dark or DisplayServer.get_name()=="headless":return
 if mist_mat==null:
  var shader=Shader.new()
  shader.code="""shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void vertex() {
 vec3 up=vec3(0.0,1.0,0.0);
 vec3 side=normalize(cross(up,INV_VIEW_MATRIX[2].xyz));
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(side,0.),vec4(up,0.),vec4(cross(side,up),0.),MODEL_MATRIX[3]);
}
void fragment() {
 float t=1.0-UV.y;
 float x=UV.x-.5;
 float phase=TIME*1.8 + MODEL_MATRIX[3].x*3.;
 float a=0.;
 for(int j=0;j<3;j++){
   float jn=float(j);
   float f=t*(7.+jn)-phase-jn*1.7;
   float dx=x + (jn-1.)*.165 + sin(f)*(.02+.066*t)+sin(f*.42)*.07;
   a+=.17*exp(-pow(abs(dx)/(t*.072+.034),2.))*(.65+.35*cos(f*1.5));
 }
 ALBEDO=vec3(1.,.97,.91);
 ALPHA=a*smoothstep(0.,.12,t)*(1.-smoothstep(.12,1.,t));
}"""
  mist_mat=ShaderMaterial.new();mist_mat.shader=shader
 var node=MeshInstance3D.new()
 var mesh=QuadMesh.new();mesh.size=Vector2(d,h);mesh.material=mist_mat
 node.name="Steam";node.mesh=mesh;node.position=Vector3(x,y+h*.5,z)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 w.add_child(node)

# Sill, reveal, opaque mullions and layered frost. Side walls are assembled
# around the glass; the view beyond them is modelled geometry.
func window_wall(sign_x,x,z0,z1,top,sill,frame):
 var s=float(sign_x)
 var length=z1-z0
 var middle=(z0+z1)*.5
 var head=top-.46
 var h=head-sill
 bx(x,sill*.5,middle,.24,sill,length,"d0c7b0","wall")
 bx(x,top-.23,middle,.24,.46,length,"d9d4be","wall")
 bx(x-s*.147,.082,middle,.065,.164,length,frame,"wood")
 bx(x-s*.06,sill,middle,.43,.086,length+.02,"e7daba","tile")
 bx(x,head,middle,.25,.11,length,frame,"metal")
 bx(x,(head+sill)*.5,middle,.045,h,length,"7fa4cc40" if dark else "bddfeb26","glass")
 bx(x-s*.025,sill+.1,middle,.026,.2,length,"c7ddeb50","glass")
 bx(x-s*.035,sill+.25,middle,.02,.1,length,"c7ddeb33","glass")
 bx(x-s*.04,head-.55,middle,.089,.068,length,frame,"metal")
 var panes=ceili(length/1.72)
 for i in range(panes+1):
  var z=lerpf(z0,z1,float(i)/panes)
  bx(x,(head+sill)*.5,z,.17,h,.115 if i%3==0 else .062,frame,"metal")
  bx(x-s*.088,(head+sill)*.5,z,.018,h,.029,"d6d1b8","metal")
  if i%3==1:
   bx(x-s*.095,sill+.64,z,.087,.18,.04,"4b5050","metal")
   bx(x-s*.14,sill+.69,z+.07,.034,.035,.16,"242835","metal")
 w.block(x,middle,.27,length)

func outdoors(xside,side):
 var s=float(side)
 bx(xside+s*16,-.21,0,32,.32,70,"ccdfe9","snow")
 # Plowed path with slushy edges, winter campus pavement.
 bx(xside+s*4,-.066,0,3.6,.072,50,"8597a3","asphalt")
 for i in range(14):
  var z=-21.+i*3.1
  ell(xside+s*rnd(1.6,2.0),.03,z,rnd(.55,1.15),rnd(.21,.66),rnd(2.3,4.6),"e6f2f8","snow")
  ell(xside+s*rnd(6.2,6.7),.03,z,rnd(.75,1.4),rnd(.21,.76),rnd(2.1,3.8),"d1e8ef","snow")
  if i%3==0:
   var a=xside+s*6
   cy(a,1.61,z,.062,3.32,"293c4b","metal",8)
   cy(a,3.3,z,.19,.27,"ffde9e","glow",10)
   cy(a,3.47,z,.245,.074,"233240","metal",10)
  # Winter pollards, cut limbs and caught snow.
  if i%2==1:
   var a=xside+s*rnd(6.8,8.6)
   var tr=Vector3(a,2.46,z)
   ln(Vector3(a,0,z),tr,.136,"493b31","wood")
   for j in range(5):
    var tip=tr+Vector3(rnd(-1.3,1.3),rnd(1.8,3.45),rnd(-1.7,1.7))
    var fork=lerp(tr,tip,.68)+Vector3(rnd(-.38,.38),.26,.27)
    ln(tr,fork,.059,"564034","wood")
    ln(fork,tip,.036,"674634","wood")
    ln(tr+Vector3.UP*.047,fork+Vector3.UP*.047,.028,"dae8ed","snow")
    ln(fork,fork+Vector3(rnd(-1,1),.75,rnd(-1,1)),.026,"695143","wood")
 for i in range(3):
  var z=-19.+i*19.
  var a=xside+s*rnd(16,22)
  var levels=3+(i%2)
  bx(a+s*5,levels*1.59,z,10,3.18*levels,16,["b79275","947865","bf9d7f"][i],"brick")
  bx(a+s*5,levels*3.18,z,10.6,.3,16.6,"bbc7cb","snow")
  for j in levels:
   bx(a-s*.06,.7+3.18*j,z,.2,.18,16.2,"d5c1a3","wall")
   for k in range(7):
    var window=dark and dice.randi_range(0,4)==1
    bx(a-s*.05,1.82+3.18*j,z-6.6+2.2*k,.1,1.82,1.58,"f7b470" if window else "426685","glow" if window else "gloss")
    bx(a-s*.16,1.82+3.18*j,z-6.6+2.2*k,.105,1.85,.056,"e7dcc5","metal")

func mug(x,y,z,accent="c06739",lid=false):
 frustum(x,y,z,.032,.047,.134,"f9f1d8",20)
 frustum(x,y+.042,z,.037,.043,.054,accent,20)
 cy(x,y+.132,z,.048,.008,"e9ddc2","paper",20)
 cy(x,y+.137,z,.044,.004,"442522","gloss",20)
 if lid:
  cy(x,y+.14,z,.05,.012,"38404a","matte",20)
  cy(x,y+.15,z,.045,.016,"30343c","matte",20)
 else:
  ell(x-.008,y+.14,z,.039,.002,.024,"f3d4a1")
  ell(x+.008,y+.14,z,.025,.002,.024,"f3d4a1")
  mist(x,y+.138,z,.15,.28)

func notebooks(x,y,z):
 var col=pick(["b6422d","345e6e","244455","74a59c","8c5234","d79442"])
 bx(x,y+.005,z,.235,.01,.297,col,"paper")
 bx(x,y+.025,z,.227,.031,.288,"ded6bd","paper")
 bx(x,y+.045,z,.235,.008,.297,col,"paper")
 bx(x-.086,y+.05,z,.008,.003,.28,"eece85","paper")
 bx(x+.065,y+.046,z+.156,.023,.004,.056,"f9cd48","paper")
 ln(Vector3(x+.074,y+.054,z+.109),Vector3(x+.015,y+.054,z-.033),.006,"202f40","metal")
 ln(Vector3(x+.015,y+.054,z-.033),Vector3(x+.009,y+.054,z-.048),.004,"bebcaa","metal")

func greenery(x,y,z,size):
 frustum(x,y,z,.136*size,.176*size,.307*size,"d7c7aa",14)
 cy(x,y+.31*size,z,.185*size,.03*size,"cfbfa3","tile")
 cy(x,y+.328*size,z,.153*size,.012*size,"473932")
 for i in 13:
  var a=i*2.38
  var o=Vector3(x,y+.316*size,z)
  var tip=o+Vector3(cos(a)*.32,rnd(.18,.69),sin(a)*.32)*size
  var shoulder=lerp(o,tip,.58)+Vector3.UP*.09*size
  var left=Vector3(-sin(a),0,cos(a))*.080*size
  var color=pick(["536735","435735","47754d","739449"])
  quad(o,shoulder+left,tip,shoulder-left,color)

func book_run(x,y,z,count,limit=.28):
 var covers=["844633","245772","c99444","a04534","a48861","e7ddbb","608584","c3c5ae","454f6d","6c3f38"]
 for i in count:
  var wide=rnd(.024,.061)
  var high=rnd(.68,1.)*limit
  var tint=pick(covers)
  bx(x+wide*.5,y+high*.5,z,wide,high,.17,tint,"paper")
  if i%3!=0:
   bx(x+wide*.5,y+high*.27,z+.086,wide*.85,.017,.004,"ddd5b9","paper")
  x+=wide+.002
