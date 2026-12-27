from sculpt import *
from anatomy import sculpt_head
# Local bone space. Positive Y, forward -Z. Fungal overgrowth and lobes are fictional.
shadow='191823:5';slate='31303d:5';gums='612835:5';black='110d18:5';nerve='ae5041:5'
def creature(kind):
 random.seed(221+kind)
 skin=['a0a599:5','aaa490:5','858499:5'][kind]
 sinew=['844236:5','7a453b:5','57394e:5'][kind]
 cloth=['48484a:4','513b38:4','2b373b:4'][kind]
 seam=['646f68:4','c3654a:4','645a6a:4'][kind]
 coat=['495d5e:4','8c4334:4','39364d:4'][kind]
 trim=['907760:4','d59263:4','878799:4'][kind]
 trousers=['22262e:4','272a2d:4','383548:4'][kind]
 tooth='d4b381:5'
 glow=['f8844e:2','fbc435:2','ec769f:2'][kind];hot=['ffb459:3','f2ff92:3','ffbdff:3'][kind]
 body=Shape('body')
 head=Shape('head');jaw=Shape('jaw')
 parts=[body,head,jaw]
 def thorn(g,start,delta,rad,color):
  start=np.array(start);d=np.array(delta)
  g.tube(start,start+d*.66,rad,color,rad*.47,n=6,flat=True)
  g.tube(start+d*.66,start+d+np.array([.0,.008,-.008]),rad*.48,glow if random.random()<.28 else tint(color,1.62),.001,n=5,flat=True)
 # shrunk torso under the shoulder yoke of a torn storm coat
 body.lathe([(-.086,.138,.115),(.0,.164,.128),(.064,.147,.116),(.16,.134,.098),(.243,.158,.121,.002,.017),(.326,.184,.133,0,.028),(.444,.213,.125,.006,.047),(.52,.189,.105,0,.053),(.568,.092,.092,0,.056)],coat,n=15,jitter=.071)
 body.lathe([(-.09,.15,.11),(-.045,.173,.135),(-.009,.172,.131),(.015,.164,.126)],trousers,n=12)
 body.lathe([(.0,.168,.14),(.031,.166,.139)],'392b2a:4',n=12)
 body.box((0,.018,-.139),(.076,.045,.015),'74614e:1',.006)
 body.ball([0,.482,-.025],[.25,.096,.128],cloth,12,5,jitter=.07)
 body.lathe([(.53,.115,.1,0,.058),(.608,.071,.075,0,.123),(.71,.062,.067,0,.161)],skin,n=11,jitter=.105)
 # Hems, gathered fabric, pale collar, frayed storm jacket and zipper.
 inner=['9b9f95:4','383537:4','766774:4'][kind]
 body.lathe([(.268,.096,.029,.002,.109),(.421,.119,.059,.0,.114),(.509,.103,.058,0,.118),(.539,.096,.032,.0,.106)],inner,n=12,jitter=.062)
 body.lathe([(.488,.153,.128,0,.055),(.532,.143,.134,0,.052),(.578,.129,.106,0,.077)],cloth,n=16,jitter=.054)
 body.line([[.013,.015,-.127],[-.009,.105,-.12],[.025,.197,-.125],[-.006,.286,-.155]],[.007,.006,.01,.008],shadow,6)
 for j in range(3):
  body.box((-.002,.087+j*.062,-.127-j*.008),(.009,.014,.008),trim,.002)
 for h in [-1,1]:
  fold=Shape()
  fold.lathe([(.252,.026,.004,.003,.139),(.36,.059,.01,.06*h,.167),(.469,.051,.017,h*.109,.171),(.548,.044,.026,h*.135,.122),(.575,.028,.026,h*.124,.086)],tint(coat,1.19),n=9,jitter=.061,shape=.71)
  body.insert(fold)
  body.line([[h*.114,.578,-.092],[h*.116,.495,-.177],[h*.059,.382,-.175],[h*.009,.272,-.144]],[.013,.009,.005,.004],seam,6)
  body.line([[h*.064,.513,-.157],[h*.035,.445,-.183],[.017,.327,-.188]],[.006,.004,.003],shadow,5)
  for j in range(10):
   phi=random.uniform(.22,2.98)
   x=h*.152*np.sin(phi);z=-.133*cos(phi)
   body.raw([[x-h*.046,.124,z-.01],[x+h*.037,.142,z-.006],[x-h*.024,random.uniform(-.163,.043),z*1.24]],tint(coat,random.uniform(.61,1.17)))
  body.box((h*.103,.161,-.079),(.066,.115,.045),cloth,.007,(0,-h*38,-h*15))
  body.box((h*.105,.204,-.092),(.069,.018,.046),coat,.004,(0,-h*38,-h*14))
  for j in range(5):
   phi=.031+j*.041;z=-.116-.004*j
   body.line([[.016*h,.061+phi,z],[h*.074,.041+phi,z*.93],[h*.149,.085+phi,-.058]],[.001,.006,.003],tint(coat,random.uniform(.76,1.16)),5)
  # seams over shoulders
  body.line([[h*.086,.552,.022],[h*.178,.551,-.008],[h*.193,.506,-.113],[h*.184,.398,-.112]],[.008,.01,.011,.002],cloth,6)
  if kind==1:
   body.line([[h*.124,.513,.066],[h*.16,.536,-.062],[h*.127,.471,-.189],[h*.088,.401,-.179]],[.018,.016,.012,.006],trim,5)
 if kind==0:
  # cracked blank visitor card, no institutional markings
  body.box((.022,.309,-.188),(.058,.086,.01),shadow,.004,(0,-11,9))
  body.box((.023,.312,-.194),(.047,.071,.007),inner,.002,(0,-11,9))
  body.box((.02,.325,-.199),(.04,.011,.002),sinew,.0,(0,-11,9))
 else:
  body.ball([0,.468,.087],[.21,.099,.104],coat,14,6,jitter=.11)
 for i in range(18):
  h=random.choice([-1,1])
  x=h*random.uniform(.015,.137);y=random.uniform(.103,.467)
  zz=np.interp(y,[.103,.23,.35,.46],[.107,.111,.151,.161])
  z=-zz*(1-(x/.192)**2)**.5
  body.raw([[x-.016,y-.006,z-.006],[x+.017,y+.008,z-.009],[x-.028,y-.037,z-.007]],tint(sinew,.72 if i%4==1 else .29))
 # Nodules sit beneath layers of skin, asymmetrically breaking the silhouette.
 hp=[1,-1,1][kind]
 for j in range([10,12,16][kind]):
  a=j*2.4
  r=random.uniform(.021,.048)*[.77,1.,1.46][kind]
  p=np.array([hp*(.164+.057*cos(a)),.506+.061*sin(a),random.uniform(-.157,.024)])
  body.ball(p,[r*1.25,r*1.19,r],sinew,8,5,jitter=.18)
  body.ball(p+[.01*hp,r*.57,-r*.54],[r*.76,r*.58,r*.66],glow if j%5==0 else tint(skin,.66),7,4,shape=.78,jitter=.15)
  if j%2==1:body.tube(p,p+[hp*r*.66,r*1.85,-r*.65],.42*r,skin,.003,7)
 if kind==1:
  body.ball([.0,.421,.094],[.158,.183,.088],sinew,13,6,jitter=.12)
  for i in range(7):
   x=random.uniform(-.139,.139)
   body.line([[x,.451,.126],[x*.58,.477,.21],[x*.87,.562,.23]],[.037,.019,.002],tint(skin,.59),6)
 if kind==2:
  body.ball((0,.371,.137),(.211,.243,.168),slate,12,7,jitter=.13)
  for i in range(12):
   a=i*2.4
   p=np.array([.148*sin(a),.395+.164*cos(a),.214])
   body.ball(p,[.081,.121,.069],sinew,9,6,jitter=.116)
   body.ball(p+[.0,.01,.042],[.064,.09,.053],glow if i%3==0 else skin,8,5,jitter=.13)
  for j in range(6):
   p=[-.067+.029*j,.54,-.16]
   body.ball(p,[.034,.052,.034],sinew,8,5,jitter=.16)
   body.ball([p[0],p[1],p[2]-.026],[.014,.032,.016],glow if j%2 else skin,8,4)
 sculpt_head(head,jaw,kind,skin,sinew,glow,hot)
 for h in [-1,1]:
  a=Shape('arm'+str(h));f=Shape('claw'+str(h));l=Shape('leg'+str(h));b=Shape('shin'+str(h))
  parts+=[a,f,l,b]
  a.lathe([(-.313,.052,.055,.021*h,.0),(-.232,.067,.064,.021*h,0),(-.16,.083,.084,.017*h,.0),(-.072,.092,.088,.013*h,.0),(.024,.089,.077),(.064,.05,.047)],coat,n=10,jitter=.09)
  a.lathe([(-.194,.083,.084,.018*h,0),(-.172,.089,.093,.017*h,.0)],trim if kind==1 else cloth,n=10)
  for k in range(4):
   y0=-.07-k*.024
   a.line([[h*.109,y0,.033],[h*.093,y0-.012,-.04],[h*.04,y0-.015,-.079]],[.003,.009,.001],tint(coat,random.uniform(.71,1.23)),6)
  for j in range(5):
   x=.055*cos(j*1.257);z=.058*sin(j*1.257)
   a.raw([[x-.03,-.19,z],[x+.045,-.18,z],[x*1.4,random.uniform(-.348,-.239),z*1.56]],seam)
  a.ball([.02*h,-.29,.006],[.059,.062,.066],skin,8,5)
  f.lathe([(-.319,.029,.028),(-.226,.043,.037),(-.124,.056,.06),(-.064,.063,.064),(.013,.048,.051)],skin,n=8,jitter=.144)
  f.ball([.003,-.32,-.011],[.047,.073,.031],skin,10,5)
  if h!=hp and kind!=1:
   f.lathe([(-.236,.045,.042),(-.21,.041,.045),(-.188,.058,.052),(-.153,.054,.053),(-.109,.069,.067),(-.08,.063,.072),(.014,.068,.066)],coat,n=11,jitter=.112)
   f.lathe([(-.244,.044,.044),(-.216,.051,.046)],cloth,n=10)
  for j in range(3):
   x=-.018+.019*j
   f.tube([x,-.272,.02],[x*1.56,-.36,.014],.005,tint(skin,.71),.003,6)
  for j in range(4):
   p=[random.uniform(-.04,.04),random.uniform(-.2,-.024),-.044]
   f.tube(p,[p[0]*.65,p[1]-.073,-.04],.01,sinew,.003,n=5)
   x=-.033+j*.022;length=random.uniform(.08,.132)
   p=[[x,-.354,-.012],[x*1.31,-.356-length*.49,-.01],[x*1.36,-.344-length*.89,-.041],[x*1.19,-.338-length,-.069],[x*1.12,-.329-length,-.084]]
   f.line(p[:4],[.013,.011,.009,.006],skin,n=6)
   f.tube(p[3],p[4],.006,shadow,.0006,n=5)
   f.ball(p[1],.0123,sinew if j==2 else skin,6,4)
  f.tube([.039*h,-.32,-.006],[.074*h,-.381,-.055],.019,skin,.006,n=6)
  if h==hp or kind==1:
   for j in range(3):f.ball([.046*h,-.074-j*.054,.012],[.019,.024,.021],sinew,8,5,jitter=.19)
  if kind==2 or h==hp:
   a.ball([.073*h,.001,-.036],[.039,.035,.044],tint(skin,.69),7,4)
  l.lathe([(-.459,.063,.068),(-.371,.079,.078),(-.324,.091,.093),(-.255,.083,.097),(-.124,.098,.118),(.016,.094,.096)],trousers,n=11,jitter=.07)
  l.box([.085*h,-.211,.0],[.041,.14,.108],cloth,.01,(-7,h*5,0))
  l.box([.093*h,-.169,.0],[.042,.043,.119],seam,.006)
  b.lathe([(-.37,.051,.05),(-.252,.06,.063,.0,-.021),(-.16,.064,.075,.0,-.02),(-.104,.083,.078),(-.046,.069,.066),(.049,.072,.07)],trousers,n=9,jitter=.084)
  b.ball([0,.0,-.046],[.066,.074,.045],trousers,8,4,jitter=.063)
  b.lathe([(-.316,.056,.059),(-.304,.068,.065),(-.273,.06,.063),(-.261,.073,.066),(-.23,.062,.061)],trousers,n=11,jitter=.115)
  for k in range(4):
   yy=-.017-k*.082
   l.line([[.073*h,yy,-.05],[.018*h,yy-.031,-.103],[-.069*h,yy-.042,-.064]],[.003,.009,.005],tint(trousers,random.uniform(.84,1.36)),5)
  shoe=Shape('shoe'+str(h))
  sole=Shape('detail')
  sole.lathe([(-.437,.071,.089),(-.306,.066,.073),(-.284,.062,.058)],shadow,n=9)
  sole.lathe([(-.456,.078,.147,0,.057),(-.43,.083,.15,0,.052),(-.382,.072,.142,0,.049),(-.355,.062,.111,.0,.029)],shadow,n=10,shape=.61)
  sole.lathe([(-.454,.078,.15,0,.058),(-.429,.083,.152,0,.054)],seam,n=10,shape=.61)
  for i in range(4):
   z=-.047-i*.027
   sole.line([[.047,-.369,z],[.0,-.348,z-.008],[-.047,-.369,z-.003]],[.003,.003,.003],cloth,6)
  shoe.insert(sole,[.0,.372,.0])
  parts.append(shoe)
 save('husk'+str(kind),parts)
for i in range(3):creature(i)
