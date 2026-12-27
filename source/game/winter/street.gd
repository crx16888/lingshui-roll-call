extends RefCounted
# 凌水西门 · 冬季的三段街道。Centreline derived from OpenStreetMap
# node 347234263 / ways 1123476792, 33077669, 33126271. © OpenStreetMap
# contributors, https://www.openstreetmap.org/copyright (ODbL). Projected
# to local metres, north -Z. First and last connectors and buildings fictional.
const ROAD=[
 Vector2(13.4,-11.95),Vector2.ZERO,Vector2(-13.91,12.44),
 Vector2(-25.27,17.04),Vector2(-61.19,42.97),Vector2(-104.03,86.16),
 Vector2(-122.77,105.06),Vector2(-174.82,118.37),Vector2(-182.60,174.57),
 Vector2(-196.70,210.90),Vector2(-209.5,234.44),Vector2(-229.68,240.88),
 Vector2(-235.10,240.13),Vector2(-295.86,233.83),Vector2(-309.13,232.46),
 Vector2(-343.5,228.9)]
const SNOW="e4ebee"
const IRON="304453"
const SAND="c7b495"
const GOLD="ffd798"
const TEA="1e534c"
const CRIMSON="a4382b"
const WHITE="fdf2dc"
const SANDPAPER="e9b982"
const PANE="396373"
const GLOW="glow"
const LIGHT="fff2c3"
const PALETTE=["924838","2b4b5e","bd683d","396a5a","5f453f","363e4b","426363","9d3546"]
const STORE=["双喜小馆","榆树眼镜","风味鸡架","回声便利店","炭火烤肉","海风洗衣","二手书屋","鲜花与果","林间理发","热汤面","拾里烘焙","修表配钥匙","凌水旧报刊","月台唱片","雪峰五金","小满包子","柿子熟了","晴天面馆","海参饺子","木刻印社","轻舟茶馆","海盐蛋糕","春风大药房","栾金粮店","老邵车行","山海小超市","和气饺子","西山杂货铺","积木书房","风铃裁缝","海边公寓","生煎小铺","水墨文具","橘皮茶社","大连食堂","辽东菜馆","小海鲜","点点玩具","热粥铺","雨后鲜奶","秋实批发","北国琴行","寅时钟表","北风修鞋","鲜果鲜花","小巷理发"]
const CLOUD=preload("res://art/cloud.png")
const ELEVATION=preload("res://winter/street_homes.gdshader")
const LANE=preload("res://winter/street_lane.gdshader")
var b
var n=false
var rng=RandomNumberGenerator.new()
var origin=Vector2.ZERO
var u=Vector2.RIGHT
var v=Vector2.DOWN
var yaw=0.
var edges=[]
var cumulative=[]
var homes:SurfaceTool
var serial=0
func _frame(o:Vector2,forward:Vector2):
 origin=o;v=forward.normalized();u=Vector2(v.y,-v.x);yaw=atan2(v.x,v.y)
func _p(x:float,y:float,z:float):
 return Vector3(origin.x+u.x*x+v.x*z,y,origin.y+u.y*x+v.y*z)
func _box(x,y,z,w,h,d,c,s="matte",block=false,rot=0.):
 b.box(_p(x,y,z),Vector3(w,h,d),c,block,yaw+rot,s)
func _block(x,z,w,d,rot=0.):
 var a=_p(x,0,z);b.block(a.x,a.z,w,d,yaw+rot)
func _tube(x,y,z,x2,y2,z2,r,c,s="metal"):
 b.rod(_p(x,y,z),_p(x2,y2,z2),r,c,s,8)
func _label(x,y,z,t,h,col=WHITE,ang=0.):
 b.text(_p(x,y,z),t,h,col,yaw+ang)
func _disc(x,y,z,r,h,col,s="matte",solid=false,sides=8):
 b.cyl(_p(x,y,z),r,h,col,solid,s,sides)
func _oval(x,y,z,w,h,d,col,s="matte"):
 b.ball(_p(x,y,z),Vector3(w,h,d),col,s)
func _rf(lo:float,hi:float):return rng.randf_range(lo,hi)
func _pad(point):
 return Vector3(point.x,.002,point.y)
func _tri(m:SurfaceTool,normal:Vector3,a:Vector3,d:Vector3,c:Vector3,ta:Vector2,td:Vector2,tc:Vector2):
 m.set_normal(normal);m.set_uv(ta);m.add_vertex(a)
 m.set_normal(normal);m.set_uv(td);m.add_vertex(d)
 m.set_normal(normal);m.set_uv(tc);m.add_vertex(c)
func _material(mesh:SurfaceTool,shader:Shader):
 var node=MeshInstance3D.new()
 node.mesh=mesh.commit()
 var mat=ShaderMaterial.new()
 mat.shader=shader;mat.set_shader_parameter("night",n);mat.set_shader_parameter("grain",CLOUD)
 node.material_override=mat
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(node)
func _ribbon():
 var ribbon=SurfaceTool.new()
 ribbon.begin(Mesh.PRIMITIVE_TRIANGLES)
 var dist=0.
 for k in ROAD.size():
  var d1=(ROAD[maxi(k,1)]-ROAD[maxi(k-1,0)]).normalized()
  var d2=(ROAD[mini(k+1,ROAD.size()-1)]-ROAD[mini(k,ROAD.size()-2)]).normalized()
  var a=Vector2(-d1.y,d1.x)
  var z=Vector2(-d2.y,d2.x)
  edges.append((a+z)/(1.+a.dot(z)))
  if k>0:dist+=ROAD[k].distance_to(ROAD[k-1])
  cumulative.append(dist)
 for k in ROAD.size()-1:
  for j in [-1,1]:
   var margin=11.8*j
   var center=_pad(ROAD[k])
   var next=_pad(ROAD[k+1])
   var left=_pad(ROAD[k]+edges[k]*margin)
   var end=_pad(ROAD[k+1]+edges[k+1]*margin)
   var here=Vector2(0,cumulative[k]);var there=Vector2(0,cumulative[k+1])
   var lm=here+Vector2(margin,0);var em=there+Vector2(margin,0)
   if j==1:
    _tri(ribbon,Vector3.UP,center,next,left,here,there,lm)
    _tri(ribbon,Vector3.UP,left,next,end,lm,there,em)
   else:
    _tri(ribbon,Vector3.UP,center,left,next,here,lm,there)
    _tri(ribbon,Vector3.UP,left,end,next,lm,em,there)
 _material(ribbon,LANE)
func _panel(x,w,h,stories,index,z=.03):
 var l=_p(x-w*.5,3.69,z);var r=_p(x+w*.5,3.69,z)
 var next=Vector3.UP*(h-3.69)
 var base=Vector2(index*11.,index*7.)
 var dx=Vector2(maxi(2,roundi(w/3.0)),0);var dy=Vector2(0,stories)
 var normal=Vector3(v.x,0,v.y)
 _tri(homes,normal,l,l+next,r,base,base+dy,base+dx)
 _tri(homes,normal,r,l+next,r+next,base+dx,base+dy,base+dx+dy)
func _perimeter():
 homes=SurfaceTool.new()
 homes.begin(Mesh.PRIMITIVE_TRIANGLES)
 for k in ROAD.size()-1:
  for side in [-1,1]:
   var a=ROAD[k]+edges[k]*11.*side
   var q=ROAD[k+1]+edges[k+1]*11.*side
   var az=(q-a).normalized()
   var face=Vector2(az.y,-az.x)*side
   var mid=(a+q)*.5
   var length=a.distance_to(q)
   _frame(mid,face)
   if k==10 and side==1:continue
   if k==9 and side==1:
    length-=8.
    mid-=az*4.
    _frame(mid,face)
   _block(0,-.4,length+.3,.74)
   if k<2:
    _bridge(length)
   elif k==11:
    _box(0,.46,0,length,.88,.25,IRON)
    _box(0,.96,0,length,.15,.3,SNOW,"snow")
   elif k<14:
    var nb=maxi(1,roundi(length/14.))
    var width=length/nb
    for module in nb:
     var a1=mid+u*((module+.5)*width-.5*length)
     _frame(a1,face)
     var flag=(k==6 and ((module==0 and side==1) or (module==nb-1 and side==-1))) or (k==7 and module==0 and side==-1)
     _building(width,k,side,flag)
   if k>=2 and k<14:
    _frame(mid,face)
    var ht=rng.randi_range(16,45)
    _box(0,ht*.5,-30,length*1.45,ht,19,["788391","626f77","788a90"][k%3],"wall")
    _box(0,ht,-30,length*1.46,.28,19.3,SNOW,"snow")
    var backup=origin
    _frame(mid-face*20.5,face)
    _panel(0,length*1.44,ht,roundi((ht-3.68)/3.2),k*12+side)
    origin=backup
 _material(homes,ELEVATION)
 _frame(ROAD[0],ROAD[1]-ROAD[0]);_endstop()
 _frame(ROAD[14],ROAD[13]-ROAD[14]);_endstop()
func _endstop():
 _block(0,-.4,24.,.8)
 for j in range(-5,6):
  _box(j*2.,.6,0,1.77,.79,.23,"7c9294","metal")
  _box(j*2.,1.02,0,1.77,.09,.28,SNOW,"snow")
  _box(j*2.,.68,.13,1.68,.10,.04,"e7bc6b")
  for d in [-1,1]:
   _disc(j*2.+.72*d,.44,0,.043,.88,IRON,"metal")
 _box(0,1.39,.02,3.38,.82,.11,TEA,"metal")
 _label(0,1.4,.085,"前方清雪    请绕行",.295)
 for x in [-1.5,1.5]:_disc(x,1.46,.03,.064,1.37,IRON,"metal")
 for j in 10:
  _oval(_rf(-11.,11.),.02,_rf(-7.,-1.),5.,_rf(.55,1.55),5.,SNOW,"snow")
 _box(0,7.,-39.,35.,14.,13.,"85878b","wall")
 for sign in [-1.,1.]:
  _box(sign*14.2,6.56,-16.,9.,13.11,29.4,"8b7b70","brick")
 var old=origin
 origin=old-v*32.5
 _panel(0,33.,13.85,4,419,.061)
 origin=old
 for j in 8:
  _tree_here(old+u*(j*2.6-9.1)-v*_rf(7.,18.))

func _bridge(length):
 _box(0,.25,0,length,.53,.51,"9fa8ab","wall")
 for i in ceil(length/2.8):
  _box(-length*.5+2.8*i,.72,0,.49,1.36,.51,"acada8","wall")
  _box(-length*.5+2.8*i,1.42,0,.56,.13,.52,SNOW,"snow")
 for j in [0,1,2]:
  _box(0,.64+j*.27,0,length,.105,.13,"999891","wall")
 _box(0,1.26,0,length,.12,.19,SNOW,"snow")
 _box(0,-.2,-29.,length+7.,.4,57.,SNOW,"snow")
 _box(0,.25,-21.,length+3.,.84,4.,"aecdda","gloss")
 _box(0,8.5,-48.,length+22.,17.,18.,"798683","wall")
func _building(w,k,side,bright):
 serial+=1
 var id=serial
 var trim=PALETTE[(id*3+1)%PALETTE.size()]
 var name=STORE[(id+3)%STORE.size()]
 var stories=rng.randi_range(3,7)
 var ht=stories*2.93+3.93
 var dep=6.7
 if k in [5,6,7,8,9,12] and side==-1:dep=4.3
 var plaster=["bca282","aaa497","97887c","c9b69c","a07865"][k%5]
 _box(0,ht*.5,-dep*.5,w+.02,ht,dep,plaster,"brick")
 _panel(0,w,ht-.28,stories,id,.13)
 _box(0,ht-.19,-dep*.5,w+.17,.22,dep+.37,"686459","metal")
 _box(0,ht-.02,-dep*.5,w+.26,.2,dep+.43,SNOW,"snow")
 _box(w*.3,ht+1.08,-2.6,2.7,2.15,3.1,plaster,"brick")
 _box(w*.3,ht+2.21,-2.6,2.8,.26,3.3,SNOW,"snow")
 for x in [-w*.5+.2,w*.5-.2]:
  _box(x,ht*.5,.12,.37,ht-.26,.38,"cbb9a3","wall")
  _disc(x,ht*.5,.41,.075,ht,"967668","metal")
 if id%3==0:
  _box(-w*.29,4.84,.42,1.13,.75,.65,"d8d8c6","metal")
  _box(-w*.29,5.23,.43,1.14,.12,.66,SNOW,"snow")
  _tube(-w*.29,4.84,.74,-w*.29,4.84,.78,.29,"555d62")
 elif id%3==1:
  for j in stories-1:
   var h=j*2.93+4.
   _box(-w*.21,h,.59,3.42,.32,1.1,plaster)
   _box(-w*.21,h+.6,1.04,3.4,1.17,.14,"667789","metal")
   _box(-w*.21,h+1.22,1.04,3.4,.14,.19,SNOW,"snow")
 _box(0,3.7,.36,w,.24,.94,"646963","metal")
 _box(0,3.86,.36,w,.17,1.03,SNOW,"snow")
 _box(0,1.47,.079,w-.29,2.8,.21,"2b3841","metal")
 var awning=id%4==0
 var shut=(id%4==1 or (n and id%3==2)) and not bright
 var width=w-1.1
 var door=width*(.22 if id%3==2 else -.22)
 _box(0,3.14,.246,width,.91,.31,trim,"wood" if id%5==0 else "metal")
 _box(0,2.71,.376,width,.025,.13,SANDPAPER if shut else GOLD,"metal" if shut else GLOW)
 _label(0,3.16,.435,name,.54 if w>9 else .46,"ddd7c2" if shut else "ffedce")
 if w>10.:
  var hline=minf(2.,w*.22)
  for x in [width*.345,-width*.345]:
   _box(x,3.15,.43,hline,.023,.05,SANDPAPER)
 if shut:
  _box(0,1.29,.223,width,2.55,.08,"84969f","metal")
  for j in range(14):_box(0,.113+j*.17,.271,width,.032,.04,"526275","metal")
  _box(door,1.57,.292,.69,.76,.019,"a04c3d","paper")
  if id%2:_label(door,1.57,.308,"休息",.214)
 else:
  var glass=["294857","516675","6f6750","2c4c59"][id%4]
  _box(0,1.46,.2,width,2.25,.14,glass,"glass")
  _box(0,1.649,.281,width,.928,.04,["dfb689","bb7d48","e4bc83","c5bdaa"][id%4],GLOW)
  _box(0,2.38,.291,width,.27,.05,"866857")
  for j in 5:
   var px=(j-2)*width*.177
   _box(px,1.3,.31,.17,.89,.05,"675246","wood")
   _box(px,2.02,.335,.48,.15,.08,GOLD,GLOW)
  for j in range(9):
   _box(width*(j/8.-.5),1.39,.39,.081,2.58,.1,IRON,"metal")
  for y in [.38,1.18,2.24]:
   _box(0,y,.392,width,.074,.1,IRON,"metal")
  _box(0,.25,.412,width,.44,.55,plaster,"brick")
  _box(0,.49,.412,width,.066,.59,SNOW,"snow")
  _box(door,1.27,.43,1.86,2.53,.38,IRON,"metal")
  for x in [-.397,.397]:
   _box(door+x,1.38,.633,.753,1.94,.12,glass,"glass")
   _box(door+x,1.02,.709,.756,.14,.06,"a83030")
   _disc(door+x*.23,1.28,.754,.029,.58,SANDPAPER,"metal")
  _block(door,.16,2.06,1.14)
  _showcase(id,width,door)
  if awning or bright:
   _box(0,2.74,.94,width-.14,.11,1.56,trim,"cloth")
   _box(0,2.83,.94,width-.03,.11,1.63,SNOW,"snow")
   _box(0,2.6,1.71,width,.25,.11,trim,"cloth")
   for j in range(10):
    _box(width*(j-4.5)*.1,2.6,1.714,width*.048,.255,.114,"ffe3b1","cloth")
 if id%2 or bright:
  var x=width*.378
  _box(x,3.39,1.18,.3,1.19,.95,trim,"metal")
  for a in [-1,1]:
   _label(x+.17*a,3.38,1.18,name.substr(0,2),.32,WHITE,a*PI*.5)
  _box(x,4.03,1.18,.41,.14,1.03,SNOW,"snow")
 if bright or id%5==0:
  b.light(_p(0,2.29,1.73),"ffbb7e",1.28,7.)
 if id%3 and k!=2:
  _oval(width*.37,.052,.93,2.41,.28,.95,SNOW,"snow")
  if id%6==0:_box(-width*.37,.46,1.1,.75,.78,.61,TEA,"metal",true)
func _lamp():
 _disc(0,3.2,0,.076,6.37,"59666a","metal",true)
 _disc(0,.45,0,.17,.82,"424f5b","metal")
 _disc(0,.89,0,.21,.095,"97774e","metal")
 _tube(0,5.87,0,0,6.44,1.37,.052,IRON)
 _tube(0,6.27,0,0,6.44,1.64,.059,IRON)
 _box(0,6.44,1.82,.45,.13,1.08,IRON,"metal")
 _box(0,6.57,1.82,.52,.14,1.12,SNOW,"snow")
 _box(0,6.37,1.82,.43,.105,.9,LIGHT,GLOW)
 _tube(.02,4.85,0,.96,4.85,0,.034,"e7ba7a")
 _box(.54,4.21,0,.73,1.24,.062,"b2422b","cloth")
 _box(.54,3.69,0,.73,.071,.069,"f4c77e","cloth")
 _box(.54,4.78,0,.73,.07,.069,"f4c77e","cloth")
 _tube(.54,4.2,-.048,.54,4.2,.048,.222,"ffd28b",GLOW)
 _oval(.52,4.16,.047,.21,.46,.084,"b64825","cloth")
 _oval(0,.032,0,1.2,.32,.94,SNOW,"snow")
 b.light(_p(0,5.79,1.82),"ffd3a1",2.46,12.1)
func _tree():
 var bark=["73665b","674e40","5e5954"][rng.randi_range(0,2)]
 _disc(0,1.42,0,.133,2.92,bark,"wood",true)
 _disc(0,.61,0,.138,1.08,"bbc1b4","wall")
 _box(0,.077,0,1.3,.15,1.28,"98a5aa","wall")
 _oval(0,.145,0,1.54,.33,1.48,SNOW,"snow")
 for a in 5:
  var theta=a*2.4+_rf(-.68,.68)
  var radial=Vector3(cos(theta),0,sin(theta))
  var limb=radial*_rf(.38,.88)+Vector3.UP*_rf(3.6,4.3)
  var eye=_p(0,0,0)
  b.rod(eye+Vector3.UP*_rf(2.,2.84),eye+limb,.066,bark,"wood")
  var twig=limb+radial*_rf(.88,1.68)+Vector3.UP*_rf(.64,2.18)
  b.rod(eye+limb,eye+twig,.047,bark,"wood")
  b.rod(eye+limb+Vector3.UP*.054,eye+twig+Vector3.UP*.044,.029,SNOW,"snow")
  for j in 2:
   var pt=limb.lerp(twig,_rf(.23,.81))
   var tip=pt+Vector3(_rf(-1.22,1.22),_rf(.78,1.79),_rf(-.81,.91))
   b.rod(eye+pt,eye+tip,.026,bark,"wood")
   var tail=tip+Vector3(_rf(-.56,.56),_rf(.1,.84),_rf(-.95,.95))
   b.rod(eye+tip,eye+tail,.013,bark,"wood")
func _bicycle():
 var c=PALETTE[rng.randi_range(0,7)]
 _block(0,0,1.86,.31)
 _shadow(0,0,2.1,.52)
 for x in [-.56,.56]:
  for i in 12:
   var a=TAU*i/12.
   var t=TAU*(i+1)/12.
   var x0=x+.318*cos(a)
   var y0=.36+.318*sin(a)
   _tube(x0,y0,0,x+.318*cos(t),.36+.318*sin(t),0,.025,"1f2429")
   if i%2:_tube(x,.36,0,x0,y0,0,.008,"9bafa8")
  _disc(x,.351,0,.057,.055,SANDPAPER,"metal")
 _tube(-.56,.36,0,.04,.35,0,.024,c)
 _tube(-.56,.36,0,-.22,.74,0,.021,c)
 _tube(-.26,.89,0,.04,.35,0,.025,c)
 _tube(.04,.35,0,.48,.75,0,.046,c)
 _tube(.46,.95,0,.56,.36,0,.023,c)
 _tube(.46,.95,-.26,.46,.95,.26,.027,IRON)
 _box(-.252,.916,0,.31,.075,.17,"18262b")
 _box(.643,.805,0,.25,.22,.38,IRON,"metal")
 _box(.643,.935,0,.252,.05,.376,SNOW,"snow")
func _seat():
 _block(0,0,2.14,.76)
 _shadow(0,0,2.87,.95)
 for x in [-.8,.8]:
  _box(x,.26,0,.14,.49,.57,IRON,"metal")
  _box(x,.56,-.24,.094,.96,.09,IRON,"metal")
 for j in range(4):
  _box(0,.498,-.136+j*.122,2.1,.056,.105,"96634b","wood")
  _box(0,.612+j*.12,-.226,2.1,.097,.062,"ac7956","wood")
 _box(0,1.051,-.22,2.1,.083,.12,SNOW,"snow")
 _oval(.48,.513,.12,.96,.069,.382,SNOW,"snow")
func _stand_sign(name):
 _disc(0,1.87,0,.063,3.73,"4c656d","metal",true)
 _disc(0,.5,0,.125,1.,IRON,"metal")
 _box(0,3.45,0,3.08,.73,.16,"d9e2dc","metal")
 _box(0,3.85,0,3.16,.127,.21,SNOW,"snow")
 for a in [0.,PI]:
  var side=cos(a)
  _box(0,3.45,.087*side,2.98,.64,.04,"0e5e72","metal")
  _label(0,3.45,.113*side,name,.402,"fcecda",a)
  _disc(0,.34,0,.141,.14,SANDPAPER,"metal")
func _lampstring(x,sz,ht):
 var count=15
 for i in range(count+1):
  var dd=sz*(float(i)/count-.5)
  var y=ht-1.29*sin(i*PI/count)
  var dy=ht-1.29*sin((i-1)*PI/count)
  if i>0:_tube(x,dy,dd-sz/count,x,y,dd,.013,IRON)
  _disc(x,y-.11,dd,.018,.224,IRON,"metal")
  _oval(x,y-.27,dd,.114,.125,.114,"ffc37d",GLOW)
  if i%4==1:
   _oval(x,y-.533,dd,.425,.459,.425,"f37437",GLOW)
   _disc(x,y-.337,dd,.092,.1,GOLD,"metal")
   _disc(x,y-.75,dd,.088,.096,GOLD,"metal")
   _disc(x,y-.95,dd,.048,.27,"dd4b2a","cloth")
func _gate():
 _frame(Vector2.ZERO,Vector2(.7467,-.665))
 for s in [-1,1]:
  var x=s*4.65
  _box(x,2.23,0,1.04,4.46,1.06,"c1b19a","wall",true)
  _box(x,.47,0,1.19,.92,1.26,"716a66","brick")
  _box(x,2.46,.556,.71,2.68,.077,"985846","brick")
  _box(x,2.49,.612,.18,2.04,.054,GOLD,GLOW)
  _box(x,4.42,0,1.29,.28,1.52,"87766a","wall")
  _box(x,4.58,0,1.34,.15,1.55,SNOW,"snow")
  _box(7.87*s,.55,0,6.15,1.12,.64,"a66b56","brick",true)
  _box(7.87*s,1.15,0,6.17,.14,.73,SNOW,"snow")
  _box(7.87*s,2.17,0,6.15,.095,.13,"536468","metal")
  for i in 15:
   _box((5.28+i*.4)*s,1.81,0,.058,1.62,.064,IRON,"metal")
  _disc(9.34*s,1.45,0,.36,2.9,"8d7264","brick")
  _oval(9.34*s,3.1,0,.59,.59,.59,GOLD,GLOW)
  _tree_here(origin+u*s*6.68-v*4.7)
  _box(s*9.,.12,1.13,2.6,.16,2.8,"8b7c72","wall")
  _box(s*9.,.74,1.13,2.6,1.28,2.4,"426155","cloth",true)
  _box(s*9.,1.38,1.13,2.64,.19,2.46,SNOW,"snow")
  for j in 4:
   _oval(_rf(5.5,10.6)*s,.18,_rf(.36,1.24),2.1,_rf(.36,.88),.91,SNOW,"snow")
  _lamp_side(x)
 _box(0,4.25,0,8.42,.44,.67,"7f5a43","wood")
 _box(0,4.52,0,9.13,.15,.76,SNOW,"snow")
 _box(0,4.04,0,6.52,1.04,.71,"885348","brick")
 for a in [0.,PI]:
  _label(0,4.09,.367*cos(a),"大 连 理 工 大 学",.54,WHITE,a)
  _label(0,3.69,.373*cos(a),"凌水校区       ·       西门",.157,WHITE,a)
 for j in [-3,-2,-1,1,2,3]:
  _disc(j*1.06,.378,-1.4,.117,.714,IRON,"metal",true)
  _disc(j*1.06,.6,-1.4,.122,.087,GOLD,GLOW)
  _disc(j*1.06,.757,-1.4,.122,.06,SNOW,"snow")
 _box(-7.75,1.51,.66,4.15,1.02,.13,TEA)
 _label(-7.75,1.51,.745,"凌水路   /   栾金东街",.312)
 _box(7.75,2.13,.51,3.86,.69,.13,"83514b")
 _label(7.75,2.13,.581,"西 山 生 活 区",.393)
func _lamp_side(x):
 _box(x,2.64,-.691,.39,.68,.31,IRON,"metal")
 _box(x,2.64,-.773,.246,.43,.3,GOLD,GLOW)
 b.light(_p(x,2.77,.89),"ffbd82",1.79,7.5)
func _tree_here(at):
 var saved=origin
 origin=at
 _tree()
 origin=saved
func _corner():
 # Orange-and-leaf contact sign directly on the old winter route.
 _frame(Vector2(-171.,110.4),Vector2(.46,.89))
 _shadow(0,0,2.1,1.45)
 _box(0,1.35,0,1.21,2.49,.19,TEA,"metal",true)
 _box(0,1.36,.112,1.055,2.35,.041,"ffe6b4","paper")
 _box(0,2.656,0,1.51,.12,.46,IRON,"metal")
 _box(0,2.74,0,1.53,.12,.5,SNOW,"snow")
 _label(0,2.27,.151,"今年冬天",.192,CRIMSON)
 _label(0,.727,.151,"考完见",.237,TEA)
 _label(0,.446,.151,"栾金东街",.114,IRON)
 _oval(0,1.51,.143,.71,.632,.072,"ee7c23",GLOW)
 _oval(-.113,1.81,.162,.24,.16,.066,"286947")
 _tube(.022,1.81,.184,-.058,1.96,.187,.017,"264f37")
 _tube(.078,1.782,.187,.191,1.702,.188,.018,"fff8dc")
 _label(0,1.453,.19,"07",.174,"fff2dc")
 _box(0,.13,0,1.44,.23,.62,IRON,"metal")
 _box(0,.268,0,1.49,.061,.65,SNOW,"snow")
 b.light(_p(0,2.15,1.17),"ffc387",1.06,6.4)
 _frame(Vector2(-178.8,112.6),Vector2(.81,.6))
 _seat()
 _stand_sign_at(Vector2(-180.34,117.77),Vector2.RIGHT,"栾金东街")
 _stand_sign_at(Vector2(-169.,122.45),Vector2(-.74,-.675),"凌 水 路")
 _stand_sign_at(Vector2(-106.31,81.03),Vector2.RIGHT,"凌海路口")
 _stand_sign_at(Vector2(-240.54,235.09),Vector2.RIGHT,"栾金中街")
 _frame(Vector2(-172.46,118.86),Vector2(-.465,.878))
 _lampstring(0,20.,6.48)
func _stand_sign_at(pt,nrm,name):
 _frame(pt,nrm);_stand_sign(name)
func _fruit():
 _frame(Vector2(-284.,243.18),Vector2.UP)
 _block(0,.18,4.63,1.56)
 _shadow(0,.18,5.72,2.59)
 for x in [-2.41,2.41]:
  for z in [-1.56,1.]:
   _disc(x,1.36,z,.056,2.7,"b1794b","wood",true)
   _box(x,1.84,z,.11,.187,.128,"ab5255","metal")
  _oval(x,2.26,.97,.35,.53,.35,"eb542b",GLOW)
  _disc(x,1.945,.97,.027,.19,GOLD,"cloth")
 _box(0,2.77,-.22,5.54,.16,3.5,TEA,"cloth")
 _box(0,2.92,-.22,5.59,.185,3.54,SNOW,"snow")
 for j in range(15):
  _box((j-7)*.367,2.599,1.48,.365,.246,.13,TEA if j%2 else "e09138","cloth")
 _box(0,2.66,1.575,2.8,.617,.12,"a94729","wood")
 _label(0,2.68,1.641,"慢 慢 挑   ·   鲜 果",.267)
 _box(0,2.36,.82,3.42,.05,.12,LIGHT,GLOW)
 _box(0,.488,.31,4.58,.92,1.21,"755340","wood")
 for j in range(6):
  _box(0,.157+j*.14,.93,4.56,.111,.075,"ac744b","wood")
 var fruit_colors=["ee8122","f49c31","d86227","ec9726","e99523"]
 for bx in range(5):
  var a=(bx-2)*.888
  _box(a,.937,.327,.844,.12,1.12,"60412a")
  for s in [-1,1]:
   _box(a,1.025,.323+s*.52,.83,.184,.04,"dda55a","wood")
   _box(a+s*.4,1.024,.316,.053,.191,1.05,"d68e4b","wood")
  for layer in range(2):
   for x in range(5-layer):
    for z in range(6-layer):
     var fx=a+(x-2+layer*.5)*.149+_rf(-.014,.014)
     var fz=.33+(z-2.5+layer*.5)*.154+_rf(-.015,.015)
     var fy=1.051+layer*.106+_rf(-.014,.014)
     var col=fruit_colors[rng.randi_range(0,4)] if bx!=4 else "bc3e34"
     _oval(fx,fy,fz,.155,.138,.15,col,"gloss")
     if rng.randf()<.185 and layer==1:
      _oval(fx-.013,fy+.069,fz,.101,.027,.052,"516737")
  if bx%2==0:
   _disc(a,1.276,.047,.016,.33,"73503e","wood")
   _box(a,1.482,.06,.681,.27,.031,"ffe5a8","paper")
   _label(a,1.485,.083,["砂糖橘","", "橙 子","","苹 果"][bx],.151,"994329")
 _box(-2.083,1.61,.84,.406,.58,.11,"944e3a","wood")
 _label(-2.083,1.61,.91,"尝\n鲜",.159)
 _box(.94,.543,.982,1.6,.47,.067,"69382c","wood")
 _label(.94,.55,1.027,"给你留了两个",.191)
 _box(0,1.1,-1.53,4.5,2.22,.12,TEA,"cloth")
 _label(0,1.78,-1.43,"万 事 如 意",.247,GOLD)
 b.light(_p(0,2.2,.22),"ffdf9a",2.35,4.52)
 for j in range(3):
  _box(2.96,.27+j*.448,.44,.82,.436,.79,"a07b52","paper",true)
  _box(2.96,.285+j*.45,.853,.77,.07,.024,CRIMSON,"paper")
 _box(2.96,1.418,.41,.86,.084,.875,SNOW,"snow")
const IMAGES=[preload("res://winter/street_lakeside.webp"),preload("res://winter/street_autumn.webp"),preload("res://winter/street_sky.webp")]
func _picture(x,y,z,w,index,angle=0.):
 var obj=MeshInstance3D.new()
 var frame=QuadMesh.new()
 frame.size=Vector2(w,w*.5625)
 obj.mesh=frame
 var mat=StandardMaterial3D.new()
 mat.albedo_texture=IMAGES[index]
 mat.roughness=.48;mat.emission_enabled=true
 mat.emission=Color("aeaeae")
 mat.emission_energy_multiplier=.38
 mat.emission_texture=IMAGES[index]
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 obj.material_override=mat
 b.add_child(obj)
 obj.position=_p(x,y,z);obj.rotation.y=yaw+angle
func _display(x,y,z,w,index):
 _box(x,y,z,w+.27,w*.5625+.26,.087,"68412d","wood")
 _box(x,y,z+.047,w+.18,w*.5625+.17,.02,WHITE,"paper")
 _picture(x,y,z+.063,w,index)
func _shop():
 _frame(Vector2(-222.,229.),Vector2.DOWN)
 b.indoor(-222.,224.45,14.33,9.25)
 _box(0,-.042,-4.6,14.46,.096,9.52,"b78862","wood")
 _box(0,1.99,-9.2,14.58,4.15,.27,"d6b894","wall",true)
 _box(0,4.,-4.57,14.58,.25,9.54,"e8d6bf","wall")
 _box(0,4.18,-4.25,15.03,.21,10.79,SNOW,"snow")
 _box(0,8.53,-4.68,14.55,8.87,8.96,"b9967a","brick")
 for j in range(10):
  var x=2.85*(j%5-2)
  var y=6.53+4.4*floorf(j/5.)
  _box(x,y,-.16,2.27,2.44,.3,"c9c1a3","wall")
  _box(x,y,-.058,2.01,2.21,.19,"5a716f" if j%3 else "e8af6e","glass" if j%3 else GLOW)
  _box(x,y,.051,.069,2.25,.074,"e0dcd3")
  _box(x,y+.57,.052,2.14,.071,.08,"e0dcd3")
  _box(x,y-1.19,.016,2.37,.171,.49,SNOW,"snow")
 _box(0,13.01,-4.78,14.83,.36,9.59,"76695f","metal")
 _box(0,13.28,-4.8,14.91,.25,9.63,SNOW,"snow")
 _box(0,4.21,.25,15.17,.25,2.46,"754b36","metal")
 _box(0,4.37,.25,15.3,.16,2.52,SNOW,"snow")
 _box(0,3.41,.13,14.81,1.34,.38,"284646","metal")
 _box(0,3.98,.347,14.38,.034,.056,GOLD,GLOW)
 _box(0,2.87,.347,14.38,.034,.056,GOLD,GLOW)
 _label(0,3.41,.359,"光 阴 照 相 馆",.673)
 _label(-4.79,3.43,.359,"胶卷冲洗   /   底片翻印",.239,"f9d7a1")
 _label(4.79,3.43,.359,"证件照   /   相框装裱",.239,"f9d7a1")
 for k in 12:
  var z=_rf(.07,.22)
  _tube(k-5.51,4.3,1.46,k-5.53,4.04-z,1.46,.025,"c0deea","glass")
 _box(-5.69,3.71,1.17,.34,1.55,1.35,CRIMSON,"metal")
 _box(-5.69,4.53,1.17,.47,.16,1.44,SNOW,"snow")
 for k in [-1,1]:_label(-5.69+.195*k,3.74,1.17,"照
相",.49,WHITE,PI*.5*k)
 _block(7.92,-3.49,2.16,10.17)
 _box(7.76,1.87,-3.5,1.35,3.8,9.88,"ad7755","brick")
 _box(7.76,3.84,-3.5,1.41,.16,10.,SNOW,"snow")
 _box(-7.96,1.92,-4.58,1.61,4.,10.59,"b6855e","brick",true)
 for x in [-1.,1.]:
  _box(x*7.13,2.,-4.57,.27,4.,9.41,"eccfa4","wall",true)
  _box(x*7.13,.47,-4.62,.334,.89,9.31,"846249","wood")
  _box(x*4.124,.297,0,5.95,.59,.56,"aa744b","brick",true)
  _box(x*4.124,.643,.009,5.99,.11,.72,SNOW,"snow")
  _box(x*4.124,1.659,.059,5.81,1.99,.049,"81b9d332","glass")
  for j in [1.17,3.04,5.26,7.08]:
   _box(x*j,1.672,0,.107,2.04,.15,"406063","metal")
  _box(x*4.124,2.587,0,6.02,.17,.32,TEA,"metal")
  _box(x*4.12,.79,-.36,5.87,.17,.51,"7b5032","wood")
  for idx in range(9):
   _disc(x*(1.47+.646*idx),2.372,.231,.011,.49,IRON,"metal")
   _oval(x*(1.47+.646*idx),2.153,.241,.116,.163,.126,GOLD,GLOW)
  _box(x*5.56,2.575,-.294,2.65,.46,.084,TEA,"wood")
  _box(x*5.06,2.621,.91,2.77,.075,.141,GOLD,GLOW)
  b.light(_p(x*4.13,2.82,1.54),"ffcd93",1.88,6.1)
 _box(0,2.68,0,2.61,.34,.47,"59483a","wood")
 _box(0,2.643,.239,.34,.11,.047,IRON,"gloss")
 _oval(0,2.638,.263,.061,.061,.061,"ff4246",GLOW)
 _box(0,.007,-.849,2.21,.003,1.18,"923a31","cloth")
 _box(0,.008,-.33,2.15,.005,.037,"f3c76c","cloth")
 var slide=preload("res://winter/street_door.gd").new()
 slide.configure(_p(0,0,.236));b.add_child(slide)
 for m in [-1.,1.]:
  for z in [-1.79,-5.11,-8.14]:
   var h=.42+_rf(0.,.25)
   _disc(m*3.,3.862-h*.5,z,.023,h,IRON,"metal")
   _disc(m*3.,3.811-h,z,.27,.138,"966341","metal")
   _disc(m*3.,3.706-h,z,.355,.122,GOLD,GLOW)
  b.light(_p(m*3.,3.04,-3.69),"ffe2a6",2.42,7.46)
 b.light(_p(0,2.89,-7.09),"ffdcab",1.92,6.)
 _shadow(0,-6.27,6.,1.9,.009)
 _shadow(-5.02,-3.5,3.89,1.85,.009)
 _box(0,.47,-6.27,4.82,.95,1.19,"70513f","wood",true)
 _box(0,.987,-6.27,4.94,.082,1.31,"cf995f","wood")
 for y in [.14,.84]:_box(0,y,-5.662,4.77,.035,.046,SANDPAPER,"metal")
 _label(0,.48,-5.65,"底片领取  /  需要留一张吗？",.223)
 _label(0,2.922,-9.02,"光 阴    ·    校 园 记 忆",.456,"693c28")
 for x in [-2.23,0.,2.23]:_display(x,1.81,-8.996,1.7,roundi(x/2.23)+1)
 _box(.997,1.398,-6.53,.844,.53,.117,IRON,"metal")
 _box(.997,1.319,-6.496,.132,.58,.06,"546f78","metal")
 _box(.997,1.048,-6.44,.46,.033,.34,"344751","metal")
 _box(.93,1.768,-6.496,.297,.08,.114,"546f78","metal")
 _box(-.13,1.055,-6.06,1.18,.05,.543,"6b554f","wood")
 for j in 3:
  _box(-.45+.33*j,1.089,-6.04,.282,.021,.397,"f6f0de","paper")
  _box(-.45+.33*j,1.102,-6.01,.247,.012,.267,["4b6f77","aa6435","cb8580"][j],"gloss")
 _box(-1.35,1.214,-6.386,.534,.37,.16,TEA,"metal")
 _label(-1.35,1.216,-6.294,"取件 07",.11)
 _disc(-.767,1.111,-6.104,.066,.162,"dd9152","paper")
 _disc(-.767,1.193,-6.104,.072,.026,"f2ceaa","paper")
 _disc(1.814,1.115,-6.316,.089,.17,"c68350","wood")
 for j in 6:
  _tube(1.8,1.05,-6.315,1.8+_rf(-.119,.119),1.461+_rf(-.05,.047),-6.311+_rf(-.09,.09),.011,PALETTE[j])
 _box(4.92,.57,-8.19,3.69,1.06,1.07,"865a41","wood",true)
 for j in 5:_box(4.92,1.23+j*.4,-8.439,3.72,.083,.871,"bf966b","wood")
 for j in 4:
  for i in 7:
   _box(3.45+i*.487,1.42+.4*j,-8.42,.413,.316,.546,["bc956b","78898c","988475"][(i+j)%3],"paper")
   _box(3.45+i*.487,1.41+.4*j,-8.137,.182,.101,.031,"e7dec8","paper")
 _box(-4.97,1.75,-8.4,3.26,3.4,.043,"5687ad","cloth")
 _tube(-6.67,3.46,-8.38,-3.26,3.46,-8.38,.054,IRON)
 _disc(-4.86,.362,-7.56,.095,.75,IRON,"metal")
 _disc(-4.86,.746,-7.56,.362,.16,"bc6546","cloth",true)
 _disc(-4.86,.099,-7.56,.301,.099,IRON,"metal")
 _tripod(-4.93,-5.63)
 # Pin rail of test prints, contact sheet, and frame corners in the studio.
 for side in [-1,1]:
  _box(side*6.91,2.366,-4.42,.07,.07,7.67,"ad7f4c","wood")
  for j in 7:
   var zz=-7.28+j*.93
   _box(side*6.884,1.953,zz,.05,.662,.77,WHITE,"paper")
   _picture(side*6.851,2.012,zz,.674,(j+1)%3,-PI*.5*side)
   _box(side*6.854,2.29,zz,.09,.171,.053,SANDPAPER,"wood")
 _box(-4.059,1.087,-3.255,.17,.114,.139,CRIMSON,"wood")
 _box(-4.059,1.15,-3.255,.138,.019,.091,SANDPAPER,"gloss")
 _label(-4.061,1.095,-3.172,"印 泥",.039,WHITE)
 _box(-4.22,1.031,-3.787,.307,.037,.416,WHITE,"paper")
 for j in 5:
  _box(-4.238,1.052,-3.919+.067*j,.262,.006,.038,"503526","paper")
 _disc(-4.43,1.101,-3.096,.068,.168,"d5833b","gloss")
 _disc(-4.43,1.181,-3.096,.073,.029,"263337","metal")
 _disc(-4.43,1.025,-3.096,.071,.022,"263337","metal")
 _display(-2.199,1.351,-.338,1.01,0)
 _display(-4.1,1.351,-.338,1.62,2)
 _display(-6.128,1.351,-.338,1.01,1)
 _display(1.977,1.304,-.338,1.,1)
 _display(6.047,1.351,-.338,1.,2)
 _box(-4.06,2.143,.116,1.41,.376,.041,CRIMSON)
 _label(-4.06,2.15,.141,"底片存档",.21)
 _box(-5.022,.968,-3.511,2.83,.083,1.31,"ce9a69","wood",true)
 for dx in [-1.,1.]:
  for dz in [-.48,.48]:_box(-5.022+dx,.5,-3.51+dz,.09,.93,.11,"735139","wood")
 _box(-5.16,1.031,-3.61,.83,.043,.58,"ab5e3c","cloth")
 _box(-5.12,1.062,-3.61,.72,.037,.5,"f9ede5","paper")
 for j in range(4):_box(-5.12,1.084,-3.51-j*.083,.48,.01,.013,IRON,"paper")
 _tube(-4.572,1.051,-3.68,-4.525,1.051,-3.327,.023,TEA)
 _disc(-5.957,1.048,-3.16,.128,.082,IRON,"metal")
 _tube(-5.957,1.092,-3.16,-5.996,1.6,-3.284,.018,IRON)
 _tube(-5.996,1.6,-3.284,-5.551,1.7,-3.372,.018,IRON)
 _disc(-5.548,1.64,-3.38,.182,.126,TEA,"metal")
 _disc(-5.548,1.57,-3.38,.164,.046,"ffd793",GLOW)
 b.light(_p(-5.55,1.5,-3.38),"fff0bc",.621,1.46)
 _box(4.904,.514,-3.961,3.27,.9,.815,"845344","wood",true)
 for j in [0,1,2]:_display(3.739+j*1.137,1.411,-3.893,.826,j)
 _label(4.9,.501,-3.539,"秋天的凌水",.238)
func _tripod(x,z):
 _block(x,z,.68,.677)
 for i in 3:
  var dx=cos(TAU*i/3.)*.458
  var dz=sin(TAU*i/3.)*.458
  _tube(x+dx,.042,z+dz,x,1.288,z,.029,IRON)
  _tube(x+dx*.61,.486,z+dz*.61,x,.809,z,.018,IRON)
 _disc(x,1.31,z,.107,.31,"303131","metal")
 _box(x,1.525,z,.47,.341,.264,"262c33","metal")
 _box(x,1.739,z,.205,.087,.208,IRON,"metal")
 _tube(x,1.508,z-.08,x,1.508,z-.34,.152,"1f2932")
 _tube(x,1.508,z-.34,x,1.508,z-.36,.132,"425666","glass")
 _box(x,1.533,z+.134,.24,.194,.018,PANE,"gloss")
func _edge(k,off,normal,face=-1.):
 var dir=ROAD[k].direction_to(ROAD[k+1])
 var perp=Vector2(-dir.y,dir.x)
 _frame(ROAD[k]+dir*off+perp*normal,perp*signf(normal)*face)
func _furniture():
 for row in [[1,11,-5],[2,7,5],[3,20,-5],[4,3,5],[4,40,-5],[5,12,-5],[6,19,5],[6,43,-5],[7,16,5],[7,46,-5],[8,19,5],[9,13,-5],[10,11,-5],[12,17,-5],[12,42,5],[13,3,5]]:
  _edge(row[0],row[1],row[2]);_lamp()
 for row in [[1,6,-6],[1,13,7],[2,5,-5],[3,8,5],[3,26,5],[3,36,-5],[4,11,-5],[4,24,5],[4,48,5],[4,54,-5],[5,5,5],[5,21,-5],[6,7,5],[6,29,-5],[6,35,5],[7,24,-5],[7,40,5],[8,9,-5],[8,25,-5],[9,5,5],[11,4,-5],[12,11,5],[12,32,5],[12,27,-5],[12,59,5]]:
  _edge(row[0],row[1],row[2]);_tree()
 for row in [[1,16,-5.4],[3,12,5.3],[3,25,-5.21],[4,27,5.31],[5,9,-5.],[6,25,-5.43],[7,18,5.2],[8,14,5.31],[9,16,-5.15],[10,12,-5.2],[12,29,-5.4],[12,55,5.32]]:
  _edge(row[0],row[1],row[2]);_bicycle()
 for row in [[1,7,8.6],[3,15,-5.3],[4,38,5.4],[5,15,5.4],[6,15,5.38],[7,32,5.4],[8,29,5.4],[10,7,-5.4],[12,24,5.4]]:
  _edge(row[0],row[1],row[2],1.);_seat()
 for k in [3,4,5,6,7,8,9,12]:
  var length=ROAD[k].distance_to(ROAD[k+1])
  for j in roundi(length/5.7):
   _edge(k,j*5.7+1.,4.49 if j%2 else -4.56)
   _oval(0,.05,0,1.52,_rf(.131,.37),.83,SNOW,"snow")
   _oval(.81,.044,.11,.94,_rf(.134,.20),.62,SNOW,"snow")
 for k in [3,6,7,8,12]:
  _edge(k,26.,1.)
  _lampstring(0,24.,6.5)
func _marks():
 b.mark("start",Vector3(5.,0.,-5.),2.316)
 b.mark("gate",Vector3(0.,1.39,0.))
 b.mark("bend",Vector3(-61.19,1.34,42.97))
 b.mark("cross",Vector3(-104.03,1.42,86.16))
 b.mark("meet",Vector3(-170.88,1.52,110.61))
 b.mark("lin",Vector3(-169.84,0,111.63),-2.65)
 b.mark("zhao",Vector3(-171.72,0,111.61),-2.13)
 b.mark("zhou",Vector3(-172.59,0,112.59),-1.81)
 b.mark("turn",Vector3(-174.72,1.38,118.26))
 b.mark("market",Vector3(-182.6,1.39,174.57))
 b.mark("spawn_night",Vector3(-199.1,0.,215.4),2.693)
 b.mark("camera",Vector3(-214.71,1.42,234.24),.56)
 b.mark("window",Vector3(-218.,1.56,229.13))
 b.mark("nightzhou",Vector3(-218.55,0.,227.87),-2.613)
 b.mark("entry",Vector3(-222.,1.46,229.22))
 b.mark("prints",Vector3(-222.,1.12,223.15))
 b.mark("owner",Vector3(-222.15,0.,221.68),PI)
 b.mark("write",Vector3(-227.1,1.11,225.46))
 b.mark("exit",Vector3(-222.,1.43,229.86))
 b.mark("fruit",Vector3(-284.,1.23,242.08))
 b.mark("seller",Vector3(-284.,0.,244.25))
 b.mark("walklin",Vector3(-282.81,0.,241.46),1.21)
# Flat walking route, complete only at named targets. Each path ends on the
# walkable side of its target and doubles as a breadcrumb chain for QA.
static func path()->Dictionary:
 return {
 "gate":[Vector2.ZERO],
 "bend":[Vector2(-13.91,12.44),Vector2(-25.27,17.04),Vector2(-61.19,42.97)],
 "cross":[Vector2(-104.03,86.16)],
 "meet":[Vector2(-122.77,105.06),Vector2(-155.59,113.28),Vector2(-170.54,111.94)],
 "turn":[Vector2(-174.72,118.26)],
 "market":[Vector2(-182.60,174.57)],
 "camera":[Vector2(-196.7,210.9),Vector2(-209.5,234.44),Vector2(-214.71,234.24)],
 "window":[Vector2(-217.69,230.16)],
 "entry":[Vector2(-222.,230.16),Vector2(-222.,229.22)],
 "prints":[Vector2(-222.,224.03)],
 "write":[Vector2(-225.52,224.14),Vector2(-227.1,224.36)],
 "exit":[Vector2(-225.52,224.14),Vector2(-222.,224.03),Vector2(-222.,229.93)],
 "fruit":[Vector2(-222.,236.5),Vector2(-230.7,240.69),Vector2(-252.,238.5),Vector2(-284.,237.),Vector2(-284.,241.42)],
 "night_camera":[Vector2(-209.5,234.44),Vector2(-214.71,234.24)],
 "back":[Vector2(-284.,237.),Vector2(-252.,238.5),Vector2(-230.7,240.69),Vector2(-214.71,234.24)]
 }
func build(site,night:bool):
 b=site;b.use_cull=true;n=night
 serial=0
 edges.clear();cumulative.clear();rng.seed=271208
 _ribbon()
 _perimeter()
 _gate()
 _corner()
 _shop()
 _fruit()
 _furniture()
 _traffic()
 _lights()
 _marks()
 homes=null

func _car(suv:bool,body:String):
 # Hand-built four-door silhouette. The shell is lofted across seven
 # horizontal rings, with a raised rear roof on the estate variant.
 _block(0,0,4.48,1.89)
 _shadow(0,0,5.54,2.69)
 _shadow(0,0,4.8,2.1)
 var y=.19 if suv else .0
 var hx=-1.61 if suv else -1.16
 var centers=[]
 for section in [
  [-2.12,2.09,.85,.216],[-2.266,2.21,.905,.376],
  [-2.277,2.28,.972,.727],[-2.16,2.14,.906,.912],
  [-1.928,1.254,.886,.953],[hx,.551,.721,1.464+y],
  [hx+.097,.421,.653,1.53+y],
  [hx+.119,.396,.624,1.58+y]]:
  var l=section[0]
  var d=section[1]
  var h=section[2]
  var t=section[3]
  centers.append([_p(l+.178,t,-h),_p(d-.178,t,-h),_p(d,t,.152-h),_p(d,t,h-.152),
    _p(d-.178,t,h),_p(l+.178,t,h),_p(l,t,h-.152),_p(l,t,.152-h)])
 var proc=SurfaceTool.new()
 proc.begin(Mesh.PRIMITIVE_TRIANGLES)
 for s in range(centers.size()):
  var layer=centers[s]
  var top=s==centers.size()-1
  for i in 8:
   var nxt=(i+1)%8
   var a=layer[i];var q=layer[nxt]
   var color=body
   if top or s==6:color=SNOW
   elif s==0:color="2c333b"
   elif s==4:color="24394a"
   elif s==3 and (i==2 or i==6):color=SNOW
   var upper=_p(-.14,1.6+y,0.) if top else centers[s+1][i]
   var norm=(upper-a).cross(q-a).normalized()
   proc.set_color(Color.from_string(color,Color.WHITE).srgb_to_linear())
   proc.set_normal(norm)
   proc.add_vertex(a);proc.add_vertex(q);proc.add_vertex(upper)
   if not top:
    proc.add_vertex(q);proc.add_vertex(centers[s+1][nxt]);proc.add_vertex(upper)
 var node=MeshInstance3D.new()
 node.visibility_range_end=155.
 node.mesh=proc.commit()
 var paint=StandardMaterial3D.new()
 paint.vertex_color_use_as_albedo=true
 paint.roughness=.371
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 node.material_override=paint;b.add_child(node)
 _box(0,.211,0,3.95,.151,1.61,"222f36","metal")
 for s in [-1.,1.]:
  _tube(-.441,.948,s*.893,-.448,1.475+y,s*.727,.047,body)
  _tube(1.152,.943,s*.819,.451,1.485+y,s*.679,.043,body)
  _tube(-1.842,.944,s*.841,hx+.08,1.48+y,s*.686,.066,body)
  _box(.897,1.071,.973*s,.194,.105,.18,body,"metal")
  for dx in [-1.41,-.202]:
   _box(dx,.8,.944*s,.205,.051,.038,"b8c4bf","metal")
  for x in [-1.44,1.49]:
   _tube(x,.369,.738*s,x,.369,1.038*s,.344,"18232b")
   _tube(x,.369,1.038*s,x,.369,1.06*s,.235,"758186")
   _tube(x,.369,1.061*s,x,.369,1.079*s,.112,"384452")
  _box(-2.27,.668,s*.527,.062,.152,.361,"bb342a","gloss")
  _box(2.265,.674,s*.539,.092,.182,.39,"f1e3c1","glass")
  _box(-2.241,.74,s*.549,.104,.05,.316,SNOW,"snow")
  _box(2.213,.736,s*.559,.104,.055,.316,SNOW,"snow")
 _box(2.273,.596,0,.041,.24,.756,"263340","metal")
 _box(-2.282,.572,0,.04,.163,.536,"255c87","metal")
 _box(2.301,.448,0,.05,.159,.573,"23567b","metal")
 _box(1.672,.966,0,.72,.077,1.59,SNOW,"snow")
 _box(-1.983,.942,0,.211,.106,1.51,SNOW,"snow")
 for j in [-1.,1.]:_tube(.126,1.071,.62*j,1.021,1.047,.642*j,.041,SNOW,"snow")
func _traffic():
 var cars=[
 [2,9,-3.23],[3,24,3.292],[3,35,-3.1],[4,6,-3.36],
 [4,28,-3.31],[4,35,3.24],[4,52,-3.22],[5,14,3.33],
 [6,21,-3.21],[6,28,3.19],[7,17,3.23],[7,34,-3.31],[7,39.86,-3.283],
 [8,11,3.33],[8,27,-3.32],[9,7.8,-3.28],[12,11,-3.21],[12,37,3.22],
 [12,58,-3.23]]
 for index in cars.size():
  var loc=cars[index]
  _edge(loc[0],loc[1],loc[2])
  _car(index%3==0,["ab4e48","d3d4cf","556770","c9c1b4","4d6674","355f50","426f9e","dadccf"][index%8])
func _showcase(id,width,door):
 var trays=[["83535c","88522f","374d67"],["997554","b57c50","9b6433"],
 ["534a45","6b634c","507072"],["83473d","829783","c8aa6f"]][id%4]
 for j in range(15):
  var x=(float(j)-7.)*width*.061
  if absf(x-door)<1.:continue
  var ht=.15+fposmod((.1142*j+.347*id),.51)
  _box(x,1.182+.5*ht,.322,width*.045,ht,.05,trays[(j+id)%3],"paper")
  if j%2==1:_box(x,1.18+ht*.49,.352,width*.021,ht*.31,.014,"efdbc3","paper")
 _box(-door,1.637,.409,.728,.943,.037,["aa4337","926244","b98f61","3d6c61"][id%4],"paper")
 _label(-door,1.644,.437,["上\n新","年\n货","今\n日","福"][id%4],.243)
 if id%4==2:
  _box(-door,.446,1.117,1.414,.822,.711,"a88457","wood",true)
  for k in range(6):
   _box(-door-.551+k*.21,.94,1.04,.19,.364,.45,["e2c3a2","d3bd85","be594b"][k%3],"paper")
  _box(-door,.442,1.494,1.016,.314,.088,CRIMSON,"paper")
  _label(-door,.445,1.545,"冬季特卖",.156,WHITE)
func _lights():
 for row in [[3,5,-5],[4,31,5],[5,9,5],[6,38,5],[7,29,-5],[8,18,-5],[9,18,4.98],[12,26,-5],[12,55,-5]]:
  _edge(row[0],row[1],row[2])
  # Small amber markers visible on the long walks, without a light per pole.
  _disc(0,1.38,0,.067,2.73,"5b605d","metal",true)
  _disc(0,.36,0,.158,.67,IRON,"metal")
  _box(0,2.65,0,.65,.65,.64,IRON,"metal")
  _box(0,2.65,0,.68,.49,.68,"e8ac61",GLOW)
  _box(0,3.034,0,.725,.096,.723,SNOW,"snow")
  _oval(0,.109,0,1.03,.32,1.06,SNOW,"snow")

func _shadow(x,z,w,d,y=.006):
 var plate=MeshInstance3D.new()
 var ground=PlaneMesh.new()
 ground.size=Vector2(w,d)
 var m=StandardMaterial3D.new()
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.albedo_texture=preload("res://art/contact.png")
 m.albedo_color=Color(.03,.05,.08,.77)
 m.roughness=.86
 ground.material=m;plate.mesh=ground
 plate.position=_p(x,y,z);plate.rotation.y=yaw
 plate.visibility_range_end=47.
 plate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 b.add_child(plate)
