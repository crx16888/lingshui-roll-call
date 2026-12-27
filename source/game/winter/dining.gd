extends "res://winter/venue_kit.gd"
# Winter 02. Interior interpretation of the first floor of Xishan's main
# dining hall. Menu/terminal artwork, queue, locker layout and prices are fictional.
const W=12.5
const TOP=4.72
const NAMES=["江西瓦罐","早点铺","杂粮煎饼","土豆粉","考研专属窗口","热豆浆"]
const MENUS=["排骨  8    菌菇  6","生煎  5    花卷  1","招牌  6    加蛋  1","番茄  9    酸辣  9","说出你的愿望","原味  2    黑豆  3"]
const IVORY="ebdfc5"
const INK="213439"
const TEAL="2a6360"
const OAK="b68356"
const RED="b64024"

func build(b,night:bool):
 begin(b,night,78241)
 _hall()
 for i in 6:
  _stall(-10.+4*i,i)
 _furniture()
 _collection()
 _dining_details()
 _spots()
 end_geometry()

func _spots():
 key("start",.05,0,8.8,.109)
 key("order",-2.60,1.185,-7.925)
 key("vendor",-2.33,0,-9.63,PI)
 key("queue1",-2.35,0,-7.21)
 key("queue2",-2.56,0,-5.91)
 key("pay",-1.64,1.22,-7.91)
 key("pickup",-.64,1.165,-7.91)
 key("bonus",6.04,1.155,-7.9)
 key("eat",3.41,.97,3.42)
 key("sit",3.63,1.16,4.24)
 key("zhao",6.86,0,3.45,PI*.5)
 key("screen",11.57,1.62,1.23,-PI*.5)
 key("locker",11.55,1.33,4.58,-PI*.5)
 key("exit",.02,1.44,10.65,PI)
 key("return",-11.38,1.26,1.31,PI*.5)
 for i in 6:
  var p=[[-10.2,-6.3],[10.46,-4.91],[-9.0,9.2],[8.88,9.03],[-.42,-3.85],[.44,6.62]][i]
  key("spawn"+str(i+1),p[0],0,p[1],PI if i==0 or i==1 else 0.)

func _hall():
 w.indoor(0,-.5,25.,23.1)
 bx(0,-.157,-.5,25.2,.314,23.04,"afa898","tile")
 bx(0,TOP+.11,-.5,25.2,.22,23.2,"e2dccc","wall")
 bx(0,2.43,-12,25.2,4.86,.24,"d2d1c6","tile",true)
 # Slab fascia, services, exposed T strips and suspended illumination.
 for side in [-1.,1.]:
  window_wall(side,W*side,-12.,11.,TOP,.91,"274448")
  outdoors(W*side,side)
  bx(side*1.18,.003,1.93,.048,.006,18.1,"655748","metal")
  bx(side*1.26,.004,1.93,.032,.008,18.1,"ded3ae","metal")
  for z in [-8.84,-1.9,5.3]:
   bx(side*W,2.21,z,.83,4.43,.66,IVORY,"wall")
   bx(side*12.115,.54,z,.15,1.08,.68,TEAL,"tile")
   bx(side*12.09,1.07,z,.16,.055,.73,INK,"metal")
  for z in [-3.69,3.39]:
   var x=side*5.90
   bx(x,2.34,z,.53,4.68,.53,"e9e0cc","wall",true)
   bx(x,.58,z,.587,1.16,.587,TEAL,"tile")
   bx(x,.082,z,.61,.164,.61,INK,"metal")
   bx(x,1.165,z,.62,.094,.62,OAK,"wood")
   bx(x,3.94,z,.64,.16,.64,"494f4f","metal")
   shade(x,0,z,1.87,1.87)
   if z<0.:
    bx(x,2.26,z+.28,.473,.65,.036,"ea633b","paper")
    txt(x,2.415,z+.306,"早安",.126)
    txt(x,2.212,z+.306,"大工",.136)
    txt(x,2.043,z+.306,"06 : 43",.049,"fae5b2")
  for x in [2.1,6.,9.9]:
   for z in [-4.4,1.76,7.76]:
    _strip(x*side,z)
 for i in 20:
  var xx=-12.22+i*1.28
  bx(xx,4.689,-.5,.031,.066,22.85,"a5a397","metal")
 for z in [-7.03,-3.69,3.39,8.76]:
  bx(0,4.46,z,24.91,.52,.36,"e8e2d5","wall")
  bx(0,4.18,z,24.89,.057,.415,"c5b69b","wall")
  ln(Vector3(-12.,4.39,z+.32),Vector3(12.,4.39,z+.32),.046,"984b36","metal")
  for x in [-9.,-3.,3.,9.]:
   cy(x,4.315,z+.32,.031,.11,"627076","metal")
   cy(x,4.24,z+.32,.062,.017,"a5adb2","metal")
 bx(0,4.45,-.17,1.02,.43,21.78,"87928e","metal")
 for z in [-5.1,-1.8,1.84,5.86,9.07]:
  bx(0,4.19,z,.74,.11,.71,"464e4e","metal")
  for i in range(8):bx(0,4.108,z-.29+i*.083,.62,.085,.036,"a3afa9","metal")
 bx(0,.005,-3.69,24.84,.01,.12,"998872","tile")
 bx(0,.005,8.82,24.84,.01,.12,"998872","tile")
 # Keep the vestibule sealed. Contact with the illuminated door is the route out.
 bx(0,2.38,11.12,25.2,4.76,.28,"d8d1ba","wall",true)
 bx(0,1.48,10.918,5.,2.96,.1,INK,"metal")
 for i in range(4):
  var x=-1.769+i*1.178
  bx(x,1.49,10.85,1.108,2.746,.05,"31576b" if dark else "a0b9c8","gloss")
  bx(x,1.24,10.81,1.115,.164,.017,TEAL,"metal")
  bx(x,1.1,10.79,.918,.065,.051,"80989c","metal")
  bx(x,.164,10.81,1.115,.27,.045,"465655","metal")
 bx(0,3.31,10.855,3.22,.518,.13,"15413d","matte")
 txt(0,3.31,10.78,"西山生活区    /    出口",.21,"acebd5",PI)
 for side in [-1.,1.]:
  var x=side*6.25
  bx(x,1.96,10.94,4.84,1.793,.14,"864a33","wood")
  bx(x,1.96,10.84,4.71,1.66,.07,TEAL,"matte")
  for j in range(11):
   bx(x-2.15+.427*j,rnd(1.5,2.6),10.78,.35,.412,.014,pick([IVORY,"d5bb83","f9dca7","a2c2cd"]),"paper")
  bx(x,1.949,10.719,3.815,.546,.047,"862f22")
  txt(x,1.952,10.686,"备考加油   ·   好好吃饭" if side>0. else "深夜自习室   ·   记得带走书本",.194,"fbf3d6",PI)
  greenery(side*2.83,0,10.39,1.8)
  w.block(side*2.83,10.39,.58,.6)
 for x in [-8.,0.,8.]:
  for z in [-3.,4.7]:
   lit(x,3.6,z,"ffc987" if not dark else "89bcf7",1.68 if not dark else .8,7.7)
 lit(0,3.3,9.91,"9affca",.85,4.3)

func _strip(x,z):
 for p in [-.66,.66]:
  cy(x+p,4.356,z,.012,.632,"2c3944","metal",6)
 bx(x,4.036,z,1.87,.082,.272,"606968","metal")
 bx(x,3.974,z,1.766,.036,.206,"ffedc7" if not dark else "758e9a","glow" if not dark or (x<0. and z>0.) else "matte")

func _stall(x,i):
 var tint=[TEAL,TEAL,RED,TEAL,"a74328",TEAL][i]
 # Counters, service opening, menu lightbox and exhaust.
 bx(x,.503,-8.54,3.998,1.006,.998,"dbc9ae","tile",true)
 bx(x,.498,-8.031,3.92,.765,.043,tint,"wood")
 for j in range(18):bx(x-1.797+.211*j,.486,-7.995,.018,.73,.029,"391e12" if tint==RED else "174441","wood")
 bx(x,.088,-8.017,4.,.176,.086,"273939","metal")
 bx(x,1.002,-8.546,3.988,.098,1.122,"b1b8b0","metal")
 bx(x,.894,-7.969,3.866,.022,.028,"f9cc82" if not dark else "809191","glow" if not dark else "matte")
 bx(x,2.79,-8.52,3.998,.949,.976,tint,"matte")
 bx(x,3.752,-8.51,3.998,.975,.955,"c6a578","wood")
 for j in 19:bx(x-1.8+j*.2,3.772,-8.01,.099,.918,.13,"996640","wood")
 bx(x,2.286,-8.502,3.996,.097,1.208,"dfc487","metal")
 bx(x,2.202,-8.409,3.865,.034,.284,"ffc57e" if dark else "fff3c6","glow")
 bx(x-1.84,2.087,-8.572,.202,4.17,.79,"c79363","wood",true)
 bx(x-1.83,1.612,-8.144,.18,1.12,.055,"94aea5","metal")
 for j in [-1.,1.]:
  bx(x+j*1.415,1.632,-8.382,.035,1.14,.037,"77909a","metal")
  bx(x+j*1.415,2.025,-8.42,.063,.515,.066,"203a40","metal")
 bx(x,1.87,-8.398,2.82,.544,.014,"a2c1bc2c","glass")
 bx(x,1.576,-8.4,2.89,.036,.027,"72878c","metal")
 txt(x-1.426,2.846,-7.997,"0"+str(i+1),.302,"ffe7ae")
 bx(x-1.,2.788,-7.996,.019,.61,.018,"f1d6a0","metal")
 txt(x+.28,2.858,-7.992,NAMES[i],.299 if i==4 else .331)
 txt(x+.28,2.493,-7.987,MENUS[i],.129,"ffde94")
 if i%2==0 or not dark:
  lit(x,2.05,-8.08,"ffba72" if not dark else "ee8d50",1.4 if not dark else .665,4.)
 bx(x,.47,-11.41,3.99,.94,.876,"657172","metal")
 bx(x,.98,-11.39,3.976,.084,.958,"c3c5b5","metal")
 bx(x,2.273,-11.817,3.976,.036,.46,"a6a999","metal")
 bx(x,2.64,-11.55,3.795,.291,.624,"777c78","metal")
 for s in 8:
  cy(x-1.47+s*.4,2.43,-11.77,.089,.26,pick(["b34b2b",IVORY,"424244","976943"]),"matte",10)
 for s in [-1.32,.121,1.22]:
  cy(x+s,1.218,-11.37,.235,.39,"879595","metal",12)
  cy(x+s,1.425,-11.37,.244,.044,"b5ada0","metal",12)
  cy(x+s,1.476,-11.37,.049,.071,INK,"metal")
 if i==2:
  _jianbing(x-.6,1.062,-8.529)
  _payment(x+.36,-8.202,"12.00")
  _paper_bag(x+1.31,1.05,-8.22)
  txt(x+1.226,.558,-7.94,"取餐",.147,"f5e9c9")
 elif i==4:
  _egg_tray(x,1.056,-8.382)
  _payment(x+1.09,-8.23,"0.985")
  _steamer(x-1.11,1.058,-8.45)
  txt(x,.616,-7.94,"阿姨，我要成功上岸！",.197,"ffe5ae")
  txt(x,.357,-7.94,"说出口   ·   送一枚煎蛋",.112)
 else:
  _payment(x+1.31,-8.31)
  for j in 4:
   var p=x-1.325+j*.638
   if i==5:
    cy(p,1.369,-8.5,.226,.634,"a0b3b2","metal")
    cy(p,1.69,-8.5,.24,.064,"2a433e","metal")
    bx(p,1.395,-8.264,.232,.21,.03,TEAL)
    ln(Vector3(p,1.187,-8.3),Vector3(p,1.187,-8.13),.024,"32494c","metal")
   elif i==1:
    for k in 3:
     cy(p,1.12+k*.122,-8.52,.298,.129,"9b6b35","wood")
     cy(p,1.177+k*.122,-8.52,.306,.025,"d9ac66","wood")
    for k in 6:ell(p+.148*cos(k*PI/3),1.473,-8.52+.148*sin(k*PI/3),.144,.115,.138,"f6e1ba")
    mist(p,1.51,-8.5,.51,.423)
   else:
    cy(p,1.18,-8.515,.247,.278,"364a49" if i==0 else "9aa3a4","metal")
    cy(p,1.312,-8.515,.253,.04,"929e9c","metal")
    cy(p,1.32,-8.515,.226,.032,"8e442b" if i==0 else "b87636","gloss")
    ln(Vector3(p,1.311,-8.51),Vector3(p-.14,1.54,-8.33),.019,"dbb58a","metal")
    mist(p,1.31,-8.52,.43,.51)
 # Small matching numbers and line indicators at foot level.
 for k in 3:
  bx(x,.011,-6.55+k*.898,.875,.005,.077,"d8b66b","matte")
  bx(x-.386,.011,-6.481+k*.898,.09,.005,.18,"d8b66b","matte")
  bx(x+.386,.011,-6.481+k*.898,.09,.005,.18,"d8b66b","matte")

func _payment(x,z,amount="7.00"):
 bx(x,1.08,z,.28,.054,.192,INK,"metal")
 bx(x,1.153,z-.045,.066,.15,.064,"96a39c","metal")
 bx(x,1.258,z,.248,.17,.076,INK,"matte")
 bx(x,1.266,z+.043,.224,.132,.016,"07534d","glow")
 txt(x,1.283,z+.065,"￥ "+amount,.043,"e0fff3")
 txt(x,1.216,z+.065,"玉兰卡   /   请刷卡",.022,"acf5de")
 cy(x,1.112,z+.123,.067,.012,TEAL,"gloss")

func _paper_bag(x,y,z):
 bx(x,y+.142,z,.329,.27,.153,"bc8858","paper")
 bx(x,y+.252,z,.339,.061,.165,"deab72","paper")
 bx(x,y+.213,z,.33,.016,.156,"98623a","paper")
 bx(x,y+.115,z+.08,.17,.162,.012,"b33b22","paper")
 txt(x,y+.129,z+.095,"早安",.052,"ffefd2")
 txt(x,y+.076,z+.096,"大　工",.024,"fff4c7")
 for i in 3:bx(x-.101+i*.098,y+.29,z,.083,.135,.063,"df9c41","paper",false,rnd(-.165,.17))
 mist(x,y+.362,z,.28,.27)
 shade(x,y,z,.49,.31)

func _egg_tray(x,y,z):
 bx(x,y+.031,z,1.46,.062,.612,"828b88","metal")
 bx(x,y+.071,z,1.35,.024,.5,"483733","metal")
 for i in range(10):
  var a=x-.515+(i%5)*.255
  var c=z-.12+floori(i/5.)*.24
  var u=sin(float(i)*2.674)
  var v=cos(float(i)*3.09)
  ell(a,y+.087,c,.187+.02*u,.029,.179+.018*v,"df983b")
  ell(a,y+.094,c,.179+.02*u,.033,.170+.018*v,"f6e5bf")
  ell(a+.043*u,y+.097,c+.04*v,.137,.031,.142,"fff3d5")
  ell(a-.017*u,y+.114,c+.012*v,.074,.044,.079,"dd7707","gloss")
  ell(a-.017*u-.014,y+.131,c+.012*v-.012,.016,.008,.019,"fff0b1","gloss")
 mist(x,y+.14,z,.71,.47)

func _jianbing(x,y,z):
 cy(x,y+.04,z,.408,.08,"152831","metal",40)
 cy(x,y+.087,z,.416,.018,"4a4c49","metal",40)
 cy(x,y+.102,z,.366,.013,"d79343","matte",40)
 cy(x+.004,y+.111,z,.335,.008,"ecb562","matte",40)
 for i in range(84):
  var angle=rnd(0,TAU)
  var r=.318*sqrt(rnd(0,1.))
  bx(x+r*cos(angle),y+.117,z+r*sin(angle),rnd(.006,.028),.005,rnd(.006,.018),pick(["f1c978","789238","c68842","f8df98","477938","562e1c"]),"matte",false,angle)
 ell(x-.059,y+.116,z+.037,.302,.022,.223,"fff1bb")
 ell(x-.084,y+.13,z+.045,.128,.039,.127,"efa51d","gloss")
 ln(Vector3(x+.19,y+.14,z-.252),Vector3(x+.29,y+.14,z+.051),.014,"c8986b","wood")
 ln(Vector3(x+.239,y+.141,z-.106),Vector3(x+.51,y+.18,z-.32),.012,"a47741","wood")
 for k in 3:
  var a=x-.688-.19*(k%2)
  var d=z-.197+k*.196
  cy(a,y+.094,d,.086,.18,"b3c1c2","metal")
  cy(a,y+.185,d,.074,.018,["8a3f25","5d8e33","ad3120"][k],"gloss")
  ln(Vector3(a,y+.177,d),Vector3(a-.052,y+.32,d+.03),.009,"c9a675","wood")
 mist(x,y+.147,z,.625,.6)

func _furniture():
 for s in [-1.,1.]:
  for col in [3.68,8.73]:
   for z in [.02,3.41,6.81]:
    var x=col*s
    var hero=s>0. and col<4. and z>3. and z<4.
    _table(x,z,hero)
    if z<3. or z>4.:
     for k in [-.81,.81]:
      cy(x+k,3.852,z,.013,1.51,INK,"metal",6)
     bx(x,3.058,z,1.734,.076,.213,TEAL,"metal")
     bx(x,3.011,z,1.68,.029,.184,"ffdf9f" if not dark else "66594d","glow" if not dark else "matte")
  for z in [-.53,7.59]:
   var x=s*6.
   greenery(x,0,z,1.81)
   w.block(x,z,.51,.51)
   shade(x,0,z,1.36,1.38)
 # Overhead wayfinding sign. Staff doors are scenic only.
 for x in [-1.477,1.477]:cy(x,3.712,6.,.012,1.475,INK,"metal",6)
 bx(0,2.802,6.,3.391,.572,.101,TEAL,"matte")
 bx(0,2.535,6.065,3.364,.046,.034,"d9b777","matte")
 txt(0,2.83,6.06,"西山生活区   /   中心食堂   1F",.189,"ffe7b6")
 txt(0,2.82,5.93,"回收餐具    /    出口",.193,"ffe7b6",PI)

func _table(x,z,hero):
 var hue=pick(["397e77","bb6b32","bc7d42","2d7377"])
 for side in [-1.,1.]:bx(x,.076,z+.686*side,1.26,.059,.154,"525e58","metal",true)
 shade(x,0,z,2.89,2.58)
 for i in [-1.,1.]:
  var leg=x+i*.602
  bx(leg,.34,z,.084,.68,.117,"465151","metal")
  bx(leg,.075,z,.133,.064,1.745,"5c6b69","metal")
  for k in [-1.,1.]:
   var px=x+.473*i
   var pz=z+.691*k
   bx(px,.21,pz,.076,.42,.088,"4a5152","metal")
   cy(px,.432,pz,.232,.085,hue,"gloss")
   cy(px,.395,pz,.199,.056,"233f42","metal")
 bx(x,.678,z,1.738,.083,.71,INK,"metal",true)
 bx(x,.746,z,1.812,.059,.806,"d5c4a8","gloss")
 if hero:
  var xx=x-.258
  bx(xx,.791,z,.532,.028,.368,TEAL,"gloss")
  bx(xx,.808,z,.488,.017,.323,"1f5458","gloss")
  bx(xx,.822,z,.35,.008,.213,IVORY,"paper",false,-.078)
  # Two folded, nested halves of a jianbing, green onion and crisp edges.
  for k in [-1.,1.]:
   var a=xx+k*.092
   bx(a,.845,z,.153,.043,.204,"c47b2e","wood",false,k*.16)
   bx(a,.868,z,.15,.014,.194,"e7b55b","matte",false,k*.16)
   bx(a,.855,z+.098,.111,.011,.027,"628742","matte",false,k*.16)
   for j in 10:bx(a+rnd(-.065,.065),.879,z+rnd(-.081,.078),.011,.005,.014,pick(["a1632d","44421a","b17e38","efd885"]),"matte",false,j*.267)
  mug(x+.158,.78,z+.08,"ba4c29")
  notebooks(x+.616,.78,z-.022)
  bx(x+.307,.787,z-.128,.135,.014,.088,"fee9a4","paper",false,.32)
 elif dice.randf()>.56:
  _tray(x+pick([-.435,.435]),.778,z)
 elif dice.randf()>.34:
  notebooks(x+.31,.78,z)
  mug(x-.31,.78,z-.03,TEAL,true)
 # Tall napkin and chopstick holder.
 bx(x-.735,.866,z-.165,.174,.177,.176,"6b5650","wood")
 for i in range(7):
  cy(x-.79+i*.016,.985,z-.177,.007,rnd(.14,.243),pick(["a97247","6d4a38","4e3630"]),"wood",6)

func _tray(x,y,z):
 bx(x,y+.014,z,.485,.029,.301,TEAL,"gloss")
 bx(x,y+.031,z,.431,.013,.26,"387473","gloss")
 frustum(x-.058,y+.031,z,.055,.117,.142,IVORY)
 cy(x-.058,y+.177,z,.116,.011,"e6dcc2","gloss")
 cy(x-.058,y+.184,z,.101,.006,"bd723a","gloss")
 for i in range(3):ell(x-.07+.034*cos(2.08*i),y+.19,z+.034*sin(2.08*i),.044,.02,.081,"eed8a3")
 for k in [-.01,.01]:
  ln(Vector3(x+.153+k,y+.056,z-.108),Vector3(x+.123+k,y+.056,z+.104),.006,"8f582a","wood")

func _collection():
 # Return point on the west wall and a bank of takeaway lockers on the east.
 bx(-11.928,.45,1.265,.99,.9,3.183,"5d706b","metal",true)
 bx(-11.849,.92,1.265,1.106,.072,3.275,"b8c2b7","metal")
 bx(-12.188,1.55,1.265,.111,1.36,3.212,"24504c","matte")
 txt(-12.076,1.848,1.265,"餐具回收",.233,"f2efe1",PI*.5)
 for i in 3:
  var z=.26+i*.969
  for k in 7:bx(-11.762,.986+k*.034,z,.519,.028,.67,TEAL,"gloss")
  if i==0:
   for k in 6:bx(-11.745,1.211+k*.019,z,.45,.029,.559,"a8b3aa","metal")
  elif i==1:
   for k in 4:
    var y=1.212+k*.045
    frustum(-11.751,y,z,.109,.155,.098,"d8e3dc",18)
    cy(-11.751,y+.096,z,.157,.012,"ede7c7","gloss")
    cy(-11.751,y+.098,z,.145,.012,"b7c3bd","gloss")
  else:
   for k in range(6):
    var a=-11.859+floori(k/3.)*.2;var u=z-.171+.161*(k%3)
    cy(a,1.292,u,.071,.156,"c7b588","gloss")
    cy(a,1.368,u,.071,.014,"f8ecda","gloss")
    cy(a,1.373,u,.061,.009,"745340","gloss")
  txt(-11.394,.61,z,["餐盘","碗碟","杯子"][i],.154,"f3e5ce",PI*.5)
 lit(-10.9,2.94,1.29,"ede4be",.873 if not dark else .47,3.89)
 bx(12.032,1.235,3.444,.784,2.47,6.48,INK,"metal",true)
 bx(11.622,2.172,3.445,.075,.501,6.34,TEAL,"matte")
 txt(11.56,2.186,4.356,"取餐柜   /   B",.226,"f4ebcf",-PI*.5)
 bx(11.612,1.202,1.29,.116,1.904,1.905,"1d3139","metal")
 bx(11.534,1.48,1.29,.067,.961,1.737,"18585a" if not dark else "7c3825","glow")
 txt(11.48,1.704,1.29,"等待领取" if not dark else "备用电源",.132,"f4ddae",-PI*.5)
 txt(11.48,1.339,1.29,"25   27   31" if not dark else "-  -  :  -  -",.21,"fbf4cf",-PI*.5)
 bx(11.534,.842,1.29,.189,.184,.772,"435565","metal")
 bx(11.395,.86,1.29,.113,.042,.621,"8ac5b7","glow")
 for i in range(9):
  var pos=2.728+i*.463
  for j in range(4):
   var y=.405+.426*j
   var number=5+9*j+i
   var hot=number==27
   bx(11.589,y,pos,.098,.399,.441,"b55b32" if hot else ("dfd3b9" if (i+j)%3 else "b0cabf"),"metal")
   bx(11.526,y-.125,pos+.127,.045,.024,.116,INK,"metal")
   bx(11.529,y+.139,pos-.125,.022,.017,.04,"f9a349" if hot else "6eb9b1","glow")
   if j==2 or (i==4 and j==1):txt(11.511,y+.041,pos,str(number),.13,"fff0bc" if hot else "233f43",-PI*.5)
 lit(10.36,2.66,3.702,"ffc97b" if not dark else "ff995a",1.224,5.12)

# The extra egg, stamped buns and 0.985-yuan promotion are separate details.
# The two jianbing on the player's receipt still cost 12 game yuan in total.
func _steamer(x,y,z):
 for i in 3:
  var h=y+.044+.09*i
  cy(x,h,z,.319,.089,"996127","wood",28)
  cy(x,h+.037,z,.325,.016,"deab62","wood",28)
  cy(x,h-.03,z,.325,.009,"c99352","wood",28)
  for j in 4:
   var a=j*PI*.5+i*.4
   bx(x+.312*sin(a),h,z+.312*cos(a),.061,.058,.028,"b17431","wood",false,a)
   for k in [-1.,1.]:
    ell(x+.327*sin(a)+.016*k*cos(a),h,z+.327*cos(a)-.016*k*sin(a),.011,.011,.011,"492b17","metal")
 cy(x,y+.27,z,.293,.004,"67432a","wood",28)
 for i in range(7):
  var u=x+(0. if i==6 else .182*cos(i*PI/3.))
  var v=z+(0. if i==6 else .182*sin(i*PI/3.))
  var top=y+.319+(.022 if i==6 else 0.)
  ell(u,top,v,.165,.137,.16,"f1d9af")
  ell(u,top+.019,v,.157,.121,.153,"fbe8c7")
  # A red stamp over the front of each bread roll.
  var stamp=w.text(Vector3(u,top+.043,v+.076),"满分" if i%2==0 else "上岸",.035,"b5331c")
  stamp.rotation.x=-.387
  stamp.visibility_range_end=4.
 mist(x,y+.40,z,.48,.38)

func _meal_card(x,y,z,nameplate,small,tone):
 bx(x,y+.014,z,.438,.028,.149,"734831","wood")
 bx(x,y+.146,z,.412,.258,.042,"b1693d","wood")
 bx(x,y+.147,z+.028,.386,.232,.018,tone)
 bx(x,y+.141,z+.042,.337,.006,.003,"eec890","metal")
 txt(x,y+.204,z+.045,nameplate,.057,"fff3de")
 txt(x,y+.087,z+.046,small,.036,"ffe0a0")

func _dining_details():
 # The canteen backboard is intentionally legible from the seat across the aisle.
 for x in [-10.,-6.,-2.,2.,6.,10.]:
  for y in [3.235,2.376]:
   bx(x,y,-8.007,3.904,.012,.013,"f1d08d","metal")
  for s in [-1.,1.]:
   for y in [2.434,3.164]:
    ell(x+s*1.853,y,-8.004,.034,.034,.041,"edbb64","metal")
  # Colored lids, stainless utensil rail and individually hung ladles.
  bx(x,1.971,-11.608,3.851,.062,.066,"526867","metal")
  for j in 7:
   var xx=x-1.505+j*.506
   var h=1.547+.112*cos(j*7.35)
   ln(Vector3(xx,1.982,-11.582),Vector3(xx,h,-11.472),.012,"405651","metal")
   ln(Vector3(xx,1.972,-11.581),Vector3(xx,1.822,-11.532),.022,"863b28" if (j%3)==0 else "243f3c","cloth")
   if j%2:
    ell(xx,h-.036,-11.467,.152,.146,.067,"65726d","metal")
    ell(xx,h-.036,-11.435,.118,.102,.016,"a4b3af","metal")
   else:
    bx(xx,h-.071,-11.451,.125,.142,.03,"889895","metal")
    for k in 3:bx(xx-.033+k*.033,h-.071,-11.432,.011,.083,.01,"364545","metal")
  for j in 8:
   var xx=x-1.422+j*.4
   cy(xx,1.097,-10.998,.13,.154,"c9bb88" if j%2==0 else "668479","gloss")
   cy(xx,1.175,-10.998,.14,.028,"563629","wood")
   ell(xx,1.201,-10.998,.071,.056,.067,"4b342a","wood")
 # Separate ticket stand and ginger drink station beside the sunlit egg tray.
 _meal_card(4.861,1.056,-8.113,"985 早餐","0.985 元","9d3320")
 _meal_card(7.588,1.056,-8.129,"热姜汤","凭准考证领取","244e49")
 var x=7.392;var z=-8.699
 cy(x,1.288,z,.163,.466,"647771","metal",24)
 cy(x,1.521,z,.173,.047,"244443","gloss",24)
 cy(x,1.547,z,.052,.052,INK,"gloss")
 for y in [1.126,1.449]:
  cy(x,y,z,.17,.018,"cd9d52","metal",24)
 ln(Vector3(x,1.234,z+.127),Vector3(x,1.234,z+.251),.021,INK,"metal")
 cy(x,1.213,z+.243,.024,.084,RED,"gloss")
 for i in 4:
  cy(x-.317,1.113+.019*i,z,.053,.114,IVORY,"paper")
  cy(x-.317,1.17+.019*i,z,.057,.009,"9e4027","paper")
 # Little receipt, roll, rubber feet and contactless target in the pay close-up.
 x=-1.64;z=-8.202
 shade(x,1.058,z,.395,.31)
 bx(x+.31,1.122,z-.153,.214,.144,.226,"304749","metal")
 bx(x+.31,1.199,z-.153,.202,.013,.207,"28373b","gloss")
 bx(x+.31,1.207,z-.113,.132,.011,.042,"080c0c")
 bx(x+.31,1.283,z-.113,.119,.152,.004,"f4e7c9","paper")
 txt(x+.31,1.321,z-.108,"中心食堂",.021,"293e41")
 txt(x+.31,1.255,z-.108,"27",.049,"963820")
 for j in 3:
  var a=Vector3(x-.041+j*.01,1.123,z+.123)
  for i in range(6):
   var b=-.63+1.26*i/6.;var c=b+.21
   var d=.043+.007*j
   ln(a+Vector3(cos(b)*d,.0,sin(b)*d),a+Vector3(cos(c)*d,.0,sin(c)*d),.0021,"f7ce7f")
 # The soup-counter tally, blue straw and lost spoon match the journal clues.
 _meal_card(-9.56,1.058,-8.126,"瓦罐汤","正  正  正  一","254e47")
 _paper_bag(10.079,1.058,-8.136)
 for k in [-1.,1.]:
  ln(Vector3(10.079+.08*k,1.359,-8.146),Vector3(10.097+.113*k,1.609,-8.147),.009,"436d9b" if k==1 else "b73427","gloss")
 bx(-11.363,.941,.795,.176,.023,.192,"405951","metal")
 ln(Vector3(-11.358,.969,.688),Vector3(-11.358,.969,.862),.011,"c5cecc","metal")
 ell(-11.358,.965,.884,.068,.023,.098,"dae1dd","metal")
 var etch=w.text(Vector3(-11.358,.981,.729),"舟",.016,"4c5050")
 etch.basis=Basis(Vector3.UP,PI*.5)*Basis(Vector3.RIGHT,-PI*.5)
 # One embroidered magnolia-coloured card sleeve and a folded bus ticket.
 var u=4.013;var v=3.282
 bx(u,.799,v,.101,.009,.066,"1e5174","gloss")
 bx(u,.805,v,.096,.006,.057,"669caa","gloss")
 var nameplate=w.text(Vector3(u,.811,v),"玉兰卡",.015,"fff5c2")
 nameplate.rotation.x=-PI*.5
