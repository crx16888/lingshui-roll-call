extends "res://winter/venue_kit.gd"
# Winter 03. The 101 room features a curved ribbon ceiling, ring lights,
# reading niches, a coffee counter, tabletop games and audiovisual capsules.
# These dimensions and their connections are a gameplay reconstruction.
const PLASTER="e7dfc9"
const PALE="f4ecd5"
const BRASS="bc914a"
const WALNUT="754320"
const WOOD="bd8953"
const DARK="243038"
const BLUE="234453"
const GOLD="e7a42e"
const TEAL="296866"
const H=4.42
const W=11.6

func build(b,night:bool):
 begin(b,night,71513)
 _atrium()
 _room()
 _coffee()
 _honeycomb()
 _studio()
 _tables()
 _gallery()
 _reading_details()
 _spots()
 end_geometry()

func _spots():
 key("start",0,0,10.02)
 key("door",0,1.63,4.5)
 key("order",-5.46,1.219,-6.342)
 key("vendor",-5.10,0,-7.86,PI)
 key("pickup",-3.62,1.189,-6.34)
 key("lin",5.82,0,-6.68,2.06)
 key("seat",4.65,1.021,-8.49)
 key("sit",4.65,1.185,-9.03,PI)
 key("chess",4.97,.914,-.49)
 key("drawing",1.31,1.037,-3.01)
 key("pod",-8.68,1.33,.98,PI*.5)
 key("window",10.89,1.49,-4.09,-PI*.5)
 key("exit",0,1.48,11.28,PI)

func _atrium():
 # Compressed south gallery. Sandstone, two tiers of blue-grey balcony
 # glazing and the bronze lanterns carry over the atrium's colour cues.
 w.indoor(0,8.1,23.2,7.71)
 bx(0,-.116,8.058,23.39,.232,7.516,"798486","gloss")
 bx(0,.006,8.1,3.62,.014,7.41,"c5c3b7","tile")
 bx(0,7.02,11.87,23.56,14.2,.22,"d4caba","wall",true)
 for s in [-1.,1.]:
  bx(s*1.856,.014,8.114,.058,.018,7.43,BRASS,"metal")
  bx(s*W,7.18,8.12,.25,14.4,7.5,"b99d82","wall",true)
  bx(s*11.42,1.99,8.12,.16,4.12,6.99,"3f505d","metal")
  for z in [5.78,7.12,8.46,9.80,11.14]:
   bx(s*11.295,2.,z,.127,3.55,1.25,"456574","gloss")
   bx(s*11.192,2.98,z,.079,.054,1.31,"92abad","metal")
  bx(s*4.72,7.75,9.75,.64,15.5,.64,"644335","wood",true)
  bx(s*4.72,.296,9.75,.73,.59,.73,"433b39","metal")
  bx(s*4.72,3.091,9.407,.36,.856,.142,"ffce74","glow")
  bx(s*4.72,3.092,10.101,.36,.856,.142,"ffce74","glow")
  for i in 4:
   var x=s*(2.99+i*2.16)
   bx(x,1.989,11.719,1.99,3.84,.146,"3f5361","metal")
   bx(x,1.95,11.602,1.806,3.41,.12,"446675","gloss")
   bx(x,.783,11.50,1.835,.116,.083,"819294","metal")
  # Low open journal displays by the main aisle.
  for z in [6.37,8.79]:
   var x=s*6.275
   bx(x,.657,z,4.166,1.32,.60,"794d35","wood",true)
   shade(x,0,z,5.11,1.71)
   for k in 3:
    bx(x,.241+k*.366,z,4.21,.058,.729,"b88f68","wood")
    for j in range(10):
     var cover=pick(["e9d4a4","a94427","c19849","355674","f6ebd3","335746"])
     var px=x-1.84+j*.407
     bx(px,.41+k*.366,z,.257,.292,.664,cover,"paper")
     for side in [-1.,1.]:
      bx(px,.475+k*.366,z+.336*side,.213,.038,.011,"f0e6c8","paper")
      bx(px+.034,.39+k*.366,z+.337*side,.143,.077,.011,TEAL,"paper")
   bx(x,1.352,z,4.204,.076,.701,WALNUT,"wood")
 for k in range(3):
  var y=4.25+k*3.36
  for s in [-1.,1.]:
   var z=8.12+s*3.04
   bx(0,y+1.74,z+s*.497,23.28,3.03,.238,"bdb4a8","wall")
   bx(0,y,z,23.33,.351,1.31,"d6d3c5","wall")
   bx(0,y+.797,z-s*.622,23.22,1.211,.117,"355467","gloss")
   bx(0,y+1.398,z-s*.65,23.26,.081,.166,"bac2c4","metal")
   for j in range(18):
    var x=j*1.30-11.04
    bx(x,y+.771,z-s*.693,.045,1.3,.092,"7f878c","metal")
    if j%3==1:bx(x,y-.218,z-s*.244,.76,.045,.152,"fbd7ab","glow")
 for i in range(10):
  bx(0,14.33,4.785+i*.763,23.41,.113,.125,"b7bec3","metal")
 for i in range(23):
  bx(-11.+i,14.28,8.08,.112,.124,7.81,"abb8c1","metal")
 bx(0,14.45,8.1,23.68,.08,7.87,"224464" if dark else "9bd0e4","glow")
 bx(0,1.976,11.712,4.39,3.96,.216,DARK,"metal")
 for i in 4:
  var x=-1.555+i*1.04
  bx(x,1.788,11.582,.976,3.376,.084,"304d69" if dark else "83b1bf","gloss")
  bx(x,1.266,11.513,.978,.14,.024,"447471","metal")
  bx(x,1.036,11.498,.835,.052,.043,PALE,"metal")
 txt(0,3.715,11.57,"伯川图书馆   ·   南门",.246,"ffe7a4",PI)
 for s in [-1.,1.]:
  lit(4.11*s,3.351,8.99,"ffbe7b",1.76 if not dark else .796,7.17)
  var x=6.74*s
  bx(x,2.13,4.5,9.71,4.26,.28,PLASTER,"wall",true)
  bx(x,1.75,4.686,8.68,3.5,.125,"564536","wood")
  for k in range(22):
   bx(x-4.011+.382*k,1.78,4.79,.16,3.400,.12,"b89770","wood")
  bx(s*4.007,1.914,4.991,2.433,1.48,.26,BLUE,"matte")
  txt(s*4.02,2.249,5.156,"伯川图书馆" if s<0. else "视听阅览室",.232)
  txt(s*4.02,1.909,5.153,"BOCHUAN" if s<0. else "J6    J7    J8    J9",.121,"edc887")
  txt(s*4.02,1.561,5.153,"一楼南门 · 视听阅览室" if s<0. else "音乐    舞蹈    戏曲    影视",.122)
  bx(s*1.89,1.784,4.501,.171,3.61,.616,WALNUT,"wood",true)
  bx(s*1.787,1.606,4.744,.031,3.231,.049,BRASS,"metal")
  greenery(s*2.413,0,5.143,1.70)
  shade(s*2.413,0,5.143,1.398,1.398)
  w.block(s*2.413,5.143,.546,.535)
 bx(0,3.79,4.49,4.217,1.062,.648,"5f4937","wood")
 bx(0,3.686,4.824,4.12,.846,.116,"13484b")
 bx(0,3.299,4.889,4.085,.038,.049,"ffce75","glow")
 txt(-1.34,3.749,4.9,"101",.442,"ffd482")
 txt(.548,3.78,4.9,"视听阅览室",.281)
 txt(.548,3.474,4.926,"AUDIOVISUAL   READING   ROOM",.079,"c6ddd8")
 txt(0,3.74,4.123,"中庭    /    一层",.224,"ffce85",PI)
 lit(0,3.129,5.57,"ffe1ae",1.097,4.6)

func _room():
 w.indoor(0,-2.91,23.2,15.03)
 bx(0,-.144,-2.92,23.29,.288,14.991,"c4b096","tile")
 bx(0,H+.252,-2.92,23.451,.494,14.99,"a5a2a0","wall")
 bx(0,2.27,-10.25,23.43,4.6,.24,"cfb491","wood",true)
 for s in [-1.,1.]:
  window_wall(s,s*W,-10.23,4.483,H,.66,"dadad0")
  outdoors(s*W,s)
  for z in [-7.92,-1.29,3.51]:
   bx(s*W,2.15,z,.547,4.36,.371,PALE,"wall",true)
   bx(s*11.342,2.149,z,.066,4.271,.23,WOOD,"wood")
   bx(s*11.302,2.127,z,.036,4.258,.027,"fed799","glow")
 for i in range(4):
  var x=[-8.,-2.96,3.1,8.4][i]
  _ring(x,-1.73+sin(i*3.3)*1.24,3.327+.09*(i%2),.996 if i%2==0 else .82)
 _ring(2.71,-5.71,3.152,.626)
 _ring(7.99,-5.503,3.111,.518)
 _ribs()
 lit(-1.17,3.337,.37,"ffd198",1.498 if not dark else .792,7.09)
 lit(4.956,3.252,-1.272,"ffd9ab",1.352 if not dark else .628,6.97)
 lit(9.008,3.212,-4.386,"bdd3ed",.936 if not dark else .556,6.69)

func _ribs():
 # Alternating louvers form one continuous, flowing section over the tables.
 for i in 49:
  var x=-11.27+i*.47
  var prev=Vector3.ZERO
  for j in range(19):
   var z=-10.17+j*.815
   var y=4.014+.223*sin(z*.618+x*.284)+.115*cos(x*.622-z*.123)
   var p=Vector3(x,y,z)
   if j!=0:
    beam(prev,p,Vector3.UP*.38,Vector3.RIGHT*.168,"eeede6","f1e8d6")
   prev=p

func _ring(x,z,y,r):
 for i in 3:
  var a=i*TAU/3
  cy(x+cos(a)*r,(H+y)*.5,z+sin(a)*r,.008,H-y,"3b3f3d","metal",6)
 # A broad emitting lip below the bonded brass edge.
 var o=Vector3(x,y,z)
 for i in 32:
  var a=i*TAU/32
  var p=o+Vector3(cos(a),0,sin(a))*r
  var q=o+Vector3(cos(a+TAU/32),0,sin(a+TAU/32))*r
  ln(p,q,.059,"ffe6b4","glow")
  ln(p+Vector3.UP*.057,q+Vector3.UP*.057,.041,BRASS,"metal")

func _coffee():
 # Softly projecting coffee counter facing the circulation aisle.
 bx(-7.213,.527,-6.918,7.991,1.054,1.044,"775238","wood",true)
 bx(-7.213,1.04,-6.939,8.076,.099,1.159,"e1d2b7","tile")
 bx(-7.225,.928,-6.363,7.842,.062,.053,"ffe1a2","glow")
 for i in range(75):
  bx(-11.098+.105*i,.466,-6.366,.047,.799,.068,WOOD,"wood")
 bx(-7.224,.056,-6.357,7.916,.112,.122,DARK,"metal")
 bx(-3.386,.505,-8.674,.405,1.01,2.771,WALNUT,"wood",true)
 bx(-3.379,1.035,-8.674,.452,.09,2.847,PLASTER,"tile")
 bx(-7.123,2.032,-10.024,8.701,4.07,.216,"71442a","wood")
 bx(-7.198,.535,-9.528,7.97,1.07,.862,"7e5337","wood")
 bx(-7.192,1.103,-9.5,7.971,.071,.914,PLASTER,"tile")
 for x in [-10.128,-4.187]:
  for j in 3:
   var y=1.511+.424*j
   bx(x,y,-9.799,1.818,.063,.435,WOOD,"wood")
   bx(x,y-.044,-9.714,1.815,.022,.169,"ffda88","glow")
   for k in 6:
    var a=x-.739+.284*k
    if j==0:
     cy(a,y+.126,-9.748,.079,.192,"e3d4b7")
     cy(a,y+.234,-9.746,.084,.028,"5b4734","wood")
    else:
     bx(a,y+.177,-9.754,.197,.29,.13,pick(["9a5134","d49538","d9c29d",TEAL,"432f20"]),"paper")
     bx(a,y+.179,-9.681,.131,.134,.024,PALE,"paper")
 bx(-7.147,2.148,-9.83,3.916,1.526,.108,"24383b","matte")
 txt(-7.15,2.713,-9.76,"今日暖饮",.19,"fce8af")
 for i in 3:
  var y=2.34-i*.304
  txt(-7.42,y,-9.745,["燕麦拿铁    OAT  LATTE","美式咖啡    AMERICANO","热柚子茶    YUZU  TEA"][i],.137,"f6e9d2")
  txt(-5.794,y,-9.748,["16","13","12"][i],.138,"fce1a4")
 # A deep teal arch over the coffee bar, with warm ceramic pendants.
 _coffee_arch()
 for x in [-10.521,-8.897,-5.454,-3.844]:
  cy(x,3.271,-6.698,.01,2.048,DARK,"metal",8)
  frustum(x,2.238,-6.698,.214,.054,.248,"a86b3d",18)
  cy(x,2.222,-6.698,.215,.033,"ffde9e","glow",20)
  ell(x,2.183,-6.698,.175,.123,.176,"fff4cb","glow")
 # Pastry case, croissants, coffee machine, milk pitchers and POS.
 bx(-9.829,1.396,-6.917,1.897,.608,.734,"a3cce939","glass")
 for x in [-10.757,-8.91]:
  for z in [-7.288,-6.544]:
   bx(x,1.391,z,.025,.61,.025,"503e2d","metal")
 for y in [1.125,1.394,1.703]:
  bx(-9.83,y,-6.925,1.914,.051,.798,"bb935d","metal")
  if y<1.6:
   for i in range(5):
    var p=-10.56+i*.361
    cy(p,y+.047,-6.839,.163,.022,PLASTER,"tile")
    for j in range(5):
     ell(p-.095+j*.047,y+.105,-6.848+.019*(j-2)*(j-2),.068,.09-absf(j-2)*.017,.15-absf(j-2)*.02,"ca7a22" if y<1.3 else "874833")
 bx(-7.78,1.169,-7.042,1.354,.081,.508,"353b40","metal")
 bx(-7.79,1.421,-7.247,1.228,.469,.133,"53626a","metal")
 bx(-7.78,1.63,-7.025,1.353,.227,.501,"536165","metal")
 bx(-7.785,1.651,-6.763,1.225,.13,.032,"b5784b","metal")
 for x in [-8.154,-7.78,-7.381]:
  cy(x,1.471,-6.954,.064,.09,DARK,"metal")
  ln(Vector3(x,1.45,-6.948),Vector3(x+.134,1.441,-6.773),.023,"282b2c")
  mug(x,1.213,-6.92,WALNUT)
  for i in range(4):
   cy(x,1.818+i*.018,-7.061,.057,.096,PALE,"matte")
  ell(x,1.641,-6.739,.072,.073,.061,DARK,"metal")
 shade(-5.464,1.092,-6.612,.762,.512)
 bx(-5.464,1.12,-6.612,.267,.066,.254,BLUE,"metal")
 bx(-5.466,1.197,-6.613,.084,.201,.097,"644d34","metal")
 bx(-5.469,1.326,-6.579,.399,.25,.056,DARK,"metal")
 bx(-5.468,1.326,-6.542,.36,.211,.024,TEAL,"glow")
 txt(-5.465,1.357,-6.513,"伯川  101",.049)
 txt(-5.46,1.277,-6.509,"请点单",.035,"ffd180")
 for i in range(2):
  var px=-5.981-.136*i
  shade(px,1.094,-6.696,.274,.26)
  frustum(px,1.092,-6.696,.046,.064,.119,"ad7a48",20)
  cy(px,1.205,-6.696,.064,.016,"9b6937","wood",20)
  cy(px,1.213,-6.696,.055,.008,"452e1a","wood",20)
  for j in 7:
   var a=TAU*j/7.
   ln(Vector3(px+.025*sin(a),1.186,-6.696+.027*cos(a)),Vector3(px+.05*sin(a),1.341-.009*j,-6.696+.052*cos(a)),.007,"d5bd8c" if i==0 else "51351e","wood")
 bx(-4.970,1.138,-6.656,.213,.103,.142,"2c4c4f","matte")
 for j in range(5):
  var u=-5.033+.025*j
  bx(u,1.209,-6.639,.04,.107,.045,"eee1be" if j%2 else "9f6533","paper",false,-.28+j*.141)
 txt(-4.971,1.148,-6.579,"黄糖   白糖",.027,"e6d6b3")
 for x in [-6.861,-6.741,-6.62]:
  cy(x,1.25,-6.99,.043,.29,"e2d2b5","paper")
  cy(x,1.404,-6.99,.047,.022,TEAL,"gloss")
 greenery(-4.67,1.093,-7.0,.569)
 shade(-3.818,1.09,-6.753,.843,.506)
 bx(-3.795,1.111,-6.739,.515,.031,.309,TEAL,"matte")
 mug(-3.916,1.127,-6.73,GOLD)
 mug(-3.695,1.127,-6.723,TEAL,true)
 bx(-3.771,1.139,-6.621,.225,.007,.098,PLASTER,"paper",false,-.12)
 txt(-3.877,.569,-6.302,"取杯",.186,"fff4db")
 lit(-5.188,2.093,-6.554,"ffbd6c",1.436 if not dark else .825,4.467)
 lit(-9.586,2.113,-6.93,"ffca7a",1.234 if not dark else .473,4.181)
 lit(-7.14,3.119,-8.92,"fcc079",1.213 if not dark else .66,3.562)

func _honeycomb():
 # Large hexagons are study bays; smaller interstitial cells are bookcases.
 bx(4.313,.189,-9.329,12.976,.378,1.622,"9f693d","wood",true)
 bx(4.313,.082,-8.514,12.954,.086,.023,"ffd496","glow")
 bx(-1.813,2.04,-9.362,.841,4.08,1.695,PLASTER,"wall",true)
 for x in [-1.,1.825,4.65,7.475,10.30]:
  _hex(x,1.259,-9.35,.94167,1.72,true)
  _hex(x,2.89,-9.406,.94167,1.618,false)
  for a in [-1.,1.]:
   bx(x+.44*a,.675,-9.165,.284,.311,.314,"c73821" if a<0. else "bc7b21","cloth",false,.09*a)
   bx(x+.316*a,.701,-9.505,.365,.39,.19,"ffb21e" if a<0 else "d99637","cloth",false,.073*a)
 for x in [.4125,3.2375,6.0625,8.8875]:
  _hex(x,2.0745,-9.31,.94167,1.68,false)
  # Low cubbies with a row of books in the gap between two seating niches.
  bx(x,.682,-9.451,.806,.058,1.29,WOOD,"wood")
  bx(x,1.263,-9.368,.932,.044,1.372,PLASTER,"wood")
  book_run(x-.355,.733,-9.051,14,.297)
  for y in [1.13,3.227]:
   bx(x,y,-9.413,.787,.05,1.254,PLASTER,"wood")
  bx(x,3.061,-9.316,.842,.079,1.285,WOOD,"wood")
  book_run(x-.384,3.274,-9.031,17,.334)
 # Brass sconce, individual warm reading light and a notebook at seat height.
 for x in [1.824,4.65,7.475]:
  lit(x,1.672,-9.065,"ffd18d",.742 if not dark else .496,2.395)
  var d=x+.732
  ln(Vector3(d,1.157,-9.588),Vector3(d,1.589,-9.478),.019,DARK,"metal")
  ln(Vector3(d,1.589,-9.478),Vector3(d-.204,1.477,-9.064),.015,DARK,"metal")
  frustum(d-.204,1.398,-9.064,.082,.05,.09,"273136",12)
  cy(d-.204,1.396,-9.064,.082,.016,"ffe7b5","glow")
 for x in [1.824,4.65,7.475]:
  cy(x,.047,-7.727,.327,.081,DARK,"metal")
  cy(x,.36,-7.727,.041,.64,"665540","metal")
  cy(x,.705,-7.727,.521,.052,"c78f52","wood",32)
  cy(x,.678,-7.727,.51,.04,DARK,"metal",32)
  w._register(x,-7.727,.938,.938,0.,0.,.74)
  shade(x,0,-7.727,1.317,1.331)
  notebooks(x+.188,.732,-7.72)
  mug(x-.209,.732,-7.728,TEAL,false)
  bx(x-.152,.742,-7.984,.174,.008,.109,"f6dee4","paper",false,.21)
  if x>4 and x<5:
   ell(x+.246,.814,-7.973,.113,.117,.112,"fa9d35","gloss")
   bx(x+.268,.872,-7.978,.048,.01,.032,"5d782b","matte",false,.54)

func _hex(x,y,z,r,depth,seat):
 var origin=Vector3(x,y,z)
 var tint="795331" if seat else "cba368"
 var inner="b17a3a" if seat else "915d30"
 for i in range(6):
  var a=i*TAU/6
  var p=origin+Vector3(cos(a),sin(a),0)*r
  var q=origin+Vector3(cos(a+TAU/6),sin(a+TAU/6),0)*r
  var cross_edge=(q-p).normalized().cross(Vector3.BACK)
  var overlap=(q-p).normalized()*.036
  beam(p-overlap,q+overlap,cross_edge*.118,Vector3.BACK*depth,PLASTER if i%3 else tint,inner)
  beam(p-overlap+Vector3.BACK*(depth*.5+.019),q+overlap+Vector3.BACK*(depth*.5+.019),cross_edge*.129,Vector3.BACK*.046,PALE,PLASTER)
 if seat:
  bx(x,.477,z+.224,1.091,.103,1.202,"df7805","cloth")
  bx(x,.729,z-.384,1.104,.51,.127,"df9e39","cloth")
  bx(x,1.999,z+.176,.396,.049,.221,"ffe6a5","glow")
 else:
  if r>.45:
   bx(x,y-.129,z+.193,r*1.52,.041,.821,WOOD,"wood")
   book_run(x-r*.65,y-.104,z+.418,ceili(18.*r),.303 if r>.78 else .249)
   var last=x+.507
   var hue="b24520" if x<2 else ("1d5961" if x<6 else "744637")
   bx(last,y+.078,z+.473,.239,.358,.066,hue,"cloth")
   bx(last,y+.22,z+.509,.141,.015,.009,"f1d6a0","paper")
   for k in 7:
    var u=last-.087+.029*k
    var ht=.024+.123*absf(sin(k*2.159))
    bx(u,y+.002+ht*.5,z+.509,.015,ht,.009,"e6c184","paper")


func _studio():
 # The analog shape of the listening capsules surrounds the electronic display.
 for i in 3:
  var z=.98-2.199*i
  var x=-9.788
  w._register(x,z,2.039,1.808,0.,0.,2.317)
  bx(x,.073,z,1.991,.146,1.725,BLUE,"metal")
  var o=Vector3(x,1.217,z)
  for j in range(24):
   var a=TAU*j/24
   var p=o+Vector3(0,1.076*cos(a),.928*sin(a))
   var q=o+Vector3(0,1.076*cos(a+TAU/24),.928*sin(a+TAU/24))
   var across=(q-p).normalized().cross(Vector3.RIGHT)
   beam(p,q,across*.127,Vector3.RIGHT*1.986,"decdbc","e0d9cc")
   ln(p+Vector3.RIGHT*.996,q+Vector3.RIGHT*.996,.058,"2c4059","gloss")
   ln(p+Vector3.RIGHT*1.053,q+Vector3.RIGHT*1.053,.018,"70d8d0" if i==0 else "feaf64","glow")
  ell(x-.972,1.222,z,.106,2.095,1.833,"19304a")
  bx(x-.338,.362,z,1.359,.336,1.286,DARK,"cloth")
  bx(x-.338,.577,z,1.332,.154,1.28,"364b68","cloth")
  bx(x-.797,1.083,z,.229,.926,1.346,"38536d","cloth")
  bx(x-.623,1.462,z,.287,.267,.682,"cb863d","cloth")
  for k in [-1.,1.]:
   bx(x-.172,.739,z+k*.613,.946,.234,.165,"4a5965","cloth")
  bx(x+.504,.886,z-.495,.466,.053,.378,"684b37","wood")
  bx(x+.505,.932,z-.501,.226,.036,.169,TEAL,"glow")
  for k in [-1.,1.]:
   ell(x+.51,1.019,z-.449+k*.092,.109,.142,.056,"212125","gloss")
   ell(x+.51,1.019,z-.449+k*.065,.115,.143,.026,"212a34","cloth")
  for j in 12:
   var a=PI*j/12.
   var c=PI*(j+1)/12.
   ln(Vector3(x+.51,1.051+.128*sin(a),z-.449+.116*cos(a)),Vector3(x+.51,1.051+.128*sin(c),z-.449+.116*cos(c)),.014,"313b45","gloss")
  bx(x+1.058,2.295,z,.087,.239,1.041,"183949","gloss")
  bx(x+1.098,2.221,z,.014,.013,.985,"caa45f","metal")
  txt(x+1.127,2.32,z,"太空舱   /   0"+str(i+1),.108,"fff2cc",PI*.5)
  _headrest(x,z,i)
  shade(x,0,z,2.735,2.548)
 lit(-8.33,2.422,.984,"a7e8df",1.471 if dark else .918,4.533)
 # Upright album covers with art deco stripes near the 101 door.
 for s in [-1.,1.]:
  var x=s*6.096
  bx(x,1.673,4.27,7.918,3.366,.203,WOOD,"wood",true)
  for j in range(4):
   var y=.518+j*.666
   bx(x,y,4.02,7.96,.068,.528,PLASTER,"matte",true)
   for i in range(12):
    var px=x-3.55+i*.644
    var tint=pick(["ab4c2f",TEAL,BLUE,BRASS,"b06c48","9f8149"])
    bx(px,y+.316,3.997,.493,.532,.084,tint,"paper")
    bx(px,y+.494,3.947,.372,.039,.014,PALE,"paper")
    bx(px+.082,y+.238,3.946,.223,.276,.015,"e5ae57" if i%2 else "355f67","paper")
    bx(px-.128,y+.238,3.938,.097,.208,.015,PLASTER,"paper")
  txt(x,3.065,3.981,"J6  音乐     /     J7  舞蹈" if s<0 else "J8  戏曲     /     J9  影视",.21,"fff1cc",PI)
  greenery(x+s*4.665,0,3.476,1.489)

func _tables():
 # Armchairs, reading lamps and individual writing tables.
 for v in [[9.707,-5.75],[9.71,-2.63],[9.688,1.44],[-4.854,-1.773],[-4.852,1.38]]:
  var x=v[0];var z=v[1]
  var s=1 if x>0 else -1
  shade(x,0,z,2.,2.278)
  bx(x,.291,z,.962,.448,.908,"c57835","cloth",true)
  bx(x-s*.121,.477,z,.902,.161,.815,"e8993e","cloth")
  bx(x+s*.387,.678,z,.225,.744,.964,"d79143","cloth")
  for k in [-1.,1.]:
   bx(x-.038*k*s,.527,z+.432*k,1.06,.364,.114,"ce8a34","cloth")
  var u=x-.842*s
  bx(u,.691,z,.64,.052,.746,"ca9b67","wood",true)
  bx(u,.353,z,.057,.675,.103,DARK,"metal")
  bx(u,.031,z,.445,.048,.446,DARK,"metal")
  notebooks(u,.726,z-.082)
  cy(x,1.02,z+.644,.026,2.04,DARK,"metal")
  cy(x,.035,z+.644,.208,.065,DARK,"metal")
  ln(Vector3(x,2.012,z+.644),Vector3(u,1.613,z+.14),.022,DARK,"metal")
  frustum(u,1.431,z+.14,.166,.064,.184,"253032",14)
  cy(u,1.436,z+.14,.148,.026,"ffe2a2","glow")
 # Digital drawing pad with an unfinished tangerine and leaf icon.
 bx(1.31,.048,-3.01,.816,.096,.581,BLUE,"metal")
 bx(1.31,.464,-3.01,.326,.787,.313,BLUE,"metal")
 bx(1.31,.924,-3.01,1.36,.139,.908,DARK,"metal",true)
 bx(1.31,.997,-3.01,1.224,.017,.776,"accfc1","glow")
 for k in 8:
  if k in [0,1]:continue
  var a=TAU*k/8
  var p=Vector3(1.31+.231*cos(a),1.018,-3.01+.213*sin(a))
  var q=Vector3(1.31+.231*cos(a+TAU/8),1.018,-3.01+.213*sin(a+TAU/8))
  ln(p,q,.02,"c55521","matte")
 bx(1.39,1.017,-3.269,.204,.011,.063,"46763b","matte",false,.39)
 for i in range(4):
  cy(.816,1.018,-3.191+i*.128,.047,.014,[TEAL,BLUE,GOLD,"dc6b2a"][i])
 ln(Vector3(1.748,1.027,-2.784),Vector3(1.832,1.027,-3.017),.014,"362e2b","metal")
 shade(1.31,0,-3.01,1.903,1.513)
 # A partially played five-in-a-row position on a 9 × 9 screen.
 var x=4.97;var z=-.49
 bx(x,.072,z,1.168,.144,.856,WALNUT,"wood")
 bx(x,.383,z,.845,.646,.61,WOOD,"wood")
 bx(x,.793,z,1.539,.176,1.287,WALNUT,"wood",true)
 bx(x,.877,z,1.378,.035,1.198,DARK,"metal")
 bx(x,.898,z,1.09,.015,1.089,"f1ba6a","glow")
 for k in range(-4,5):
  bx(x+.119*k,.908,z,.006,.005,.975,"503529")
  bx(x,.909,z+.119*k,.975,.005,.006,"503529")
 for p in [[-2,0,0],[-1,0,0],[0,0,0],[1,0,0],[-2,-1,1],[1,-1,1],[2,0,1],[0,1,1]]:
  ell(x+.119*p[0],.926,z+.119*p[1],.095,.038,.095,PALE if p[2] else "172831","gloss")
 for k in [-1.,1.]:
  cy(x+k*1.187,.272,z,.337,.544,"b8763c","cloth",24)
  cy(x+k*1.187,.535,z,.352,.12,"e1b46b","cloth",24)
  w._register(x+k*1.187,z,.596,.604,0.,0.,.581)
  shade(x+k*1.187,0,z,1.36,1.36)
 shade(x,0,z,2.09,1.723)
 greenery(-2.957,0,-6.441,1.68)
 w.block(-2.957,-6.441,.588,.578)
 greenery(10.397,0,-7.735,1.63)
 w.block(10.397,-7.735,.583,.582)

func _coffee_arch():
 # Sculpted doorway in deep blue-green, with a thin illuminated curb.
 var x=-7.18
 var z=-7.262
 var base=2.2
 var span=3.919
 for side in [-1.,1.]:
  var u=x+side*span
  bx(u,1.109,z,.225,2.218,.459,"16464a","matte")
  bx(u,1.078,z+.241,.184,2.154,.048,"2b6361","metal")
  bx(u-.076*side,1.643,z+.273,.025,1.114,.032,"ffc069","glow")
  bx(u,1.182,z+.026,.274,.097,.52,BRASS,"metal")
  bx(u,2.13,z,.275,.128,.51,"996c35","metal")
 for i in 42:
  var a=PI*i/42.
  var d=PI*(i+1)/42.
  var p=Vector3(x+span*cos(a),base+1.297*sin(a),z)
  var q=Vector3(x+span*cos(d),base+1.297*sin(d),z)
  var normal=(q-p).normalized().cross(Vector3.BACK)
  var offset=(q-p).normalized()*.012
  beam(p-offset,q+offset,normal*.244,Vector3.BACK*.467,"184847","134040")
  ln(p+Vector3.BACK*.249-normal*.094,q+Vector3.BACK*.249-normal*.094,.017,"ffbd6e","glow")
  ln(p+Vector3.BACK*.243+normal*.082,q+Vector3.BACK*.243+normal*.082,.019,BRASS,"metal")
  var xx1=Vector3(p.x,4.197,z-.215)
  var xx2=Vector3(q.x,4.197,z-.215)
  quad(p-Vector3.BACK*.215,q-Vector3.BACK*.215,xx2,xx1,"184141")
  var t=lerp(p,q,.5)
  var h=4.14-t.y
  bx(t.x,t.y+.5*h,z-.197,.033,h,.039,"2f6361","wood")
 bx(x,3.38,z+.247,2.652,.521,.117,"173f44","matte")
 for y in [3.144,3.61]:
  bx(x,y,z+.313,2.604,.019,.019,BRASS,"metal")
 txt(x,3.433,z+.319,"伯 川   ·   咖 吧",.212,"ffdeb0")
 txt(x,3.235,z+.319,"COFFEE     /     101",.083,"e5bd75")
 # Lacquered red stools with splayed ash legs along the counter frontage.
 for dx in [-2.241,-1.489,.874]:
  var px=x+dx
  var pz=-5.985
  for k in 4:
   var a=TAU*(k+.5)/4.
   ln(Vector3(px+.215*cos(a),.027,pz+.215*sin(a)),Vector3(px+.141*cos(a),.723,pz+.141*sin(a)),.024,"5d4029","wood")
   var v=a+PI*.5
   ln(Vector3(px+.19*cos(a),.271,pz+.19*sin(a)),Vector3(px+.19*cos(v),.271,pz+.19*sin(v)),.018,BRASS,"metal")
  cy(px,.729,pz,.221,.077,"a3291d","cloth",24)
  cy(px,.765,pz,.219,.008,"ce6244","cloth",24)
  cy(px,.691,pz,.217,.021,DARK,"metal",24)
  w._register(px,pz,.38,.38,0.,0.,.78)
  shade(px,0,pz,.85,.85)

func _headrest(x,z,id):
 # A padded insert, a head cushion with piping and a matching reading light.
 ell(x-.766,1.283,z,.388,1.683,1.601,"162336","cloth")
 for j in 6:
  var u=z-.489+.196*j
  bx(x-.554,1.126,u,.174,.844,.186,"24384c","cloth")
  ell(x-.491,1.423,u,.114,.228,.18,"28374d","cloth")
 ell(x-.433,1.489,z,.197,.273,.674,"b8682b","cloth")
 for s in [-1.,1.]:
  ell(x-.381,1.48,z+.207*s,.074,.044,.044,"6b3a1d","cloth")
  bx(x+.024,.889,z+.609*s,.672,.097,.147,"1b2636","cloth")
  ln(Vector3(x-.469,1.551,z+.556*s),Vector3(x-.164,1.699,z+.591*s),.021,"404342","metal")
  ln(Vector3(x-.164,1.699,z+.591*s),Vector3(x+.015,1.63,z+.473*s),.044,"36485a","metal")
  ell(x+.016,1.627,z+.466*s,.077,.063,.081,"ffd48a","glow")
 for j in 9:
  var t=j*.018
  var y=2.211-.001*absf(j-4)
  bx(x+.189,y,z+t-.074,.283,.016,.008,BLUE,"matte")
 # Dark backlit tablet on the opposite arm, with a playing position bar.
 bx(x+.33,1.124,z+.475,.044,.36,.474,"1b2735","gloss")
 bx(x+.357,1.132,z+.475,.017,.309,.429,"203b4f","glow")
 for j in 18:
  var u=z+.635-j*.019
  var h=.098*absf(sin(j*4.44)*cos(j*.126))+.021
  bx(x+.369,1.157,u,.014,h,.009,"fbc47a" if j<9 else "578c8c","glow")
 bx(x+.372,1.077,z+.472,.014,.007,.345,"d5e9db","glow")
 txt(x+.384,1.026,z+.472,["01    /    00:05","02    /    01:39","03    /    03:12"][id],.034,"ffe6b0",PI*.5)

func _gallery():
 # Thin wood display cases frame freehand representations of the old books.
 # Both frames sit against the wall; the new work never narrows the doorway.
 for s in [-1.,1.]:
  var x=s*7.646
  bx(x,1.973,4.887,3.852,2.844,.176,"66432f","wood")
  bx(x,1.951,4.99,3.671,2.628,.061,"dccfa9","paper")
  for k in [-1.,1.]:
   bx(x+k*1.783,1.951,5.036,.043,2.563,.057,"bc8641","metal")
   bx(x,1.951+k*1.243,5.036,3.549,.044,.052,"bc8641","metal")
  if s<0.:
   txt(x,2.836,5.057,"伯 川 图 书 馆",.245,"3c3733")
   txt(x,2.412,5.059,"馆舍    /    阅览与馆藏",.134,"94542d")
   for i in 3:
    var y=1.941-.354*i
    txt(x-.984,y,5.054,["101","405","406"][i],.183,"1d514b")
    txt(x+.317,y,5.054,["视听阅览室","凌水书屋","百川文库"][i],.166,"36342d")
  else:
   txt(x,2.786,5.056,"音乐     舞蹈     戏曲     影视",.172,"3f362e")
   txt(x,1.06,5.056,"J6    /    J7    /    J8    /    J9",.127,"864638")
   var pen=Vector3(x-1.488,1.501,5.053)
   for j in 45:
    var u=float(j+1)/45.
    var wave=sin(u*TAU*2.8)*.118+cos(u*TAU*5.1)*.042
    var tip=Vector3(x-1.488+u*2.976,1.501+.655*sin(PI*u)+wave,5.054)
    ln(pen,tip,.014+.04*pow(absf(sin(u*PI*3.)),2.),"32444b")
    pen=tip
   ell(x-.487,2.267,5.048,.241,.241,.028,"bf4a35","paper")
  bx(x,3.786,4.918,3.014,.357,.227,"724932","wood")
  txt(x,3.787,5.053,"BOCHUAN    LIBRARY",.143,"f4e5be")
 # Old cinema stub, deliberately tucked under the lower right corner.
 bx(4.899,1.29,5.153,.342,.165,.01,"f1d391","paper")
 txt(4.899,1.304,5.174,"末排   07   08",.035,"733d29")
 for j in 6:bx(4.783,1.228+j*.021,5.167,.004,.009,.002,"4b4844","paper")

func _reading_details():
 # Fill the empty wrapping shelves with art books and brass stack labels.
 for i in 5:
  var x=-1.+2.825*i
  bx(x,2.229,-9.235,1.067,.045,1.369,"815337","wood")
  bx(x,3.102,-9.235,1.539,.049,1.37,"af8058","wood")
  bx(x,3.103,-8.541,1.522,.017,.017,"ddb685","metal")
  bx(x,3.727,-9.179,.517,.027,.209,"ffeece","glow")
  book_run(x-.469,2.252,-8.872,20,.457)
  book_run(x-.433,3.127,-8.943,18,.416)
  bx(x,2.206,-8.496,.68,.144,.046,"80481d","wood")
  txt(x,2.209,-8.464,["J6   音乐","J7   舞蹈","J8   戏曲","J9   影视","艺术期刊"][i],.073,"fff3ce")
  bx(x,.277,-8.49,1.158,.126,.03,"9c632c","wood")
  txt(x,.284,-8.456,"101   /   0"+str(1+i),.062,"fada96")
  for k in 4:
   var a=x-.267+.176*k
   ell(a,.754,-9.291,.038,.047,.036,"ac551d","cloth")
 # The detachable sleeve beside the pickup tray has an unfinished derivation.
 var x=-4.304;var y=1.093;var z=-6.596
 frustum(x,y,z,.084,.097,.133,"b98851",24)
 cy(x,y+.127,z,.097,.016,"67462b","paper")
 cy(x,y+.137,z,.089,.006,"3b2918","paper")
 bx(x,y+.067,z+.089,.155,.092,.018,"ecd09d","paper")
 txt(x,y+.074,z+.103,"f (a) = f (b)",.022,"513d37")
 shade(x,y,z,.241,.222)
 bx(-4.035,1.211,-6.473,.184,.137,.022,"16504d","wood")
 bx(-4.035,1.125,-6.487,.206,.061,.089,"674929","wood")
 txt(-4.035,1.205,-6.455,"B 07",.048,"f2d097")
 # The names from the library catalogue are printed on the actual equipment.
 bx(1.31,.917,-2.549,.946,.108,.031,"274448","metal")
 txt(1.31,.916,-2.526,"电子书画台   /   101",.062,"e6bd7e")
 bx(4.97,.798,.164,.971,.141,.031,"274448","metal")
 txt(4.97,.798,.186,"电子棋桌   /   101",.068,"e6bd7e")
 # Close seat still life. Tiny leaves and strips rather than a floating icon.
 var seat=4.65
 var clip=w.text(Vector3(seat-.152,.748,-7.977),"考完见",.039,"823e2c")
 clip.rotation=Vector3(-PI*.5,.21,0.)
 bx(seat+.316,.743,-7.942,.023,.017,.11,"404043","metal",false,.21)
 for i in range(5):
  bx(seat-.257+.011*i,.734,-7.542,.018,.003,.041,"e0b855","paper",false,.143*i)
