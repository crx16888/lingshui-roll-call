"""Original winter cast. Bind poses point down -Z, shoulders on a separate trunk."""
from sculpt import *
random.seed(423)
def curve(g,pts,thickness,col):
 g.line(pts,thickness if isinstance(thickness,list) else [thickness]*len(pts),col,n=7)
def roll(g,y,x,z,h,c):
 g.lathe([(y-h*.5,x*.92,z*.95),(y-h*.28,x,z),(y+h*.28,x,z),(y+h*.5,x*.92,z*.97)],c,n=20)
def avatar(idx):
 girl=idx in [0,4]
 hair=['36252a','261f22','212127','40302a','2e2322'][idx]
 hair2=['583930','422d26','383036','55392f','432c28'][idx]
 skin=['f5c6a7','e8b493','e8b08d','e9b99b','eac1a0'][idx]
 cloth=['eedcc0','25556a','b86c36','40536c','e3dcd6'][idx]
 scarf=['bb3a29','f6b454','2f404c','518287','417260'][idx]
 pant=['4b4040','394353','334650','333b48','394146'][idx]
 boot=['825238','d3cdbc','674530','212734','5c534b'][idx]
 cap=idx in (2,3,4)
 coat=Shape('coat')
 face=Shape('face')
 eyes=Shape('eyes')
 lower=Shape('lips')
 bundle=[coat,face,eyes,lower]
 # A full silhouette, cheeks tapering into chin, faint blush, brows and hair layers.
 face.lathe([(-.09,.018,.021,0,.062),(-.082,.048,.044,0,.046),(-.056,.076,.079,0,.021),(-.02,.092,.095,0,.012),(.024,.096,.102,0,.002),(.069,.093,.098),(.104,.085,.086),(.134,.058,.065),(.146,.022,.024)],skin,n=32,shape=.89)
 face.lathe([(-.036,.009,.006,0,.105),(-.026,.012,.011,0,.105),(-.012,.0075,.009,0,.103),(.019,.005,.005,0,.098)],tint(skin,.99),n=10)
 for s in (-1,1):
  face.ball((.092*s,-.009,.001),(.017,.028,.016),skin,n=12)
  face.ball((.099*s,-.008,-.009),(.008,.018,.01),tint(skin,.85))
  # Eyes in their own group for blinking.
  cx=.039*s;yy=.007
  eyes.ball((cx,0,-.0977),(.019,.0093,.0075),'ffefdb',n=18,rings=10,rot=[0,-s*18,s*4])
  eyes.ball((cx-.002*s,.0002,-.1032),(.0089,.0091,.0031),'372427',n=14)
  eyes.ball((cx-.002*s,.0006,-.1052),(.0059,.0066,.0022),'181720')
  eyes.ball((cx-.0042*s,.0036,-.1075),.00193,'fff2dd:2',n=8)
  curve(eyes,[(.020*s,-.0003,-.103),(.029*s,.007,-.105),(.039*s,.009,-.103),(.05*s,.008,-.10),(.059*s,.003,-.094),(.063*s,.006,-.092)],[.0004,.0016,.0018,.0017,.0013,.0001],'382222')
  curve(face,[(.021*s,.027,-.102),(.037*s,.033,-.0995),(.052*s,.034,-.0945),(.061*s,.031,-.089)],[.0014,.003,.0026,.0002],hair)
  face.ball((s*.051,-.018,-.096),(.018,.006,.0022),tint('ed967c',1.03),rot=(0,-s*22,3),n=14)
  if idx in (1,4):
   pts=[(s*.04+.031*cos(a),.005+.022*sin(a),-.114+.003*s*cos(a)) for a in np.linspace(0,2*pi,17)]
   curve(face,pts,.00165,'52372c:1')
   face.tube((s*.071,.006,-.111),(s*.096,.014,-.003),.0016,'34302e:1')
   face.tube((0,.009,-.117),(s*.01,.01,-.116),.0015,'453636:1')
 curve(lower,[(-.019,.004,-.096),(-.009,0,-.0995),(0,-.001,-.1002),(.009,0,-.0995),(.019,.004,-.096)],[.0003,.0017,.0021,.0016,.0003],'933f40')
 lower.ball((0,0,-.0985),(.011,.003,.0027),'b85c51')
 # Scalp, ears, short/long bangs with tapered locks.
 face.ball((0,.069,.023),(.11,.112,.113),hair,n=22,rings=14)
 face.ball((0,.025,.065),(.105,.114,.079),hair,n=20)
 for s in [-1,1]:
  face.ball((s*.086,.038,.006),(.023,.083,.066),hair,rot=(8,0,s*9),n=12)
  if idx==0:
   face.ball((s*.092,-.016,.016),(.026,.11,.073),hair,rot=(-8,0,0))
   for l in range(5):
    x=s*(.081+.004*l)
    curve(face,[(x,.055,-.053),(x+s*.006,-.015,-.071+.004*l),(x+s*.009,-.123,-.037+.004*l)],[.015,.012,.0005],hair2 if l==1 else hair)
   for j in [0,1]:face.tube((s*.082,.032+.008*j,-.087),(s*.099,.018+.008*j,-.064),.002,'e7ab55:1')
  if idx==4:face.ball((0,.09,.133),.063,hair)
 for j,t in enumerate(np.linspace(-1,1,15)):
  x=t*.089;z=-.115+.062*t*t
  edge=(.035+.03*(1.-abs(t))**2+random.uniform(-.009,.009)) if not girl else (.035+.021*abs(t-.25)+random.uniform(-.01,.01))
  if abs(t)>.84:edge-=.072
  off=.011 if idx!=0 or t<.27 else -.016
  curve(face,[(x*.7+off,.144,-.009),(x*.83+off,.12,z+.032),(x+off,.091,z+.009),(x,.066,z),(x-off,edge,z+.002)],[.022,.022,.017,.014,.001],hair if j%4 else hair2)
 if cap:
  c=scarf if idx!=2 else 'ebb74f'
  face.ball((0,.127,.012),(.127,.103,.143),c,n=24)
  roll(face,.111,.129,.144,.044,tint(c,.82))
  if idx==2:face.ball((0,.228,.02),.035,c)
  if idx==4:face.ball((0,.092,-.104),(.104,.014,.072),scarf)
  face.box((0,.11,-.144),(.038,.025,.003),'e5d6ac',.001)
 if idx==0:
  face.ball((0,-.021,.09),(.103,.134,.065),hair)
  face.tube((.112,-.021,-.012),(.113,-.043,-.017),.0026,'ddba6d:1')
 # Shoulder seams, quilted coat, pockets and crossbody accessories.
 coat.tube((0,.446,0),(0,.624,.0),.062,skin,.058,n=14)
 coat.lathe([(-.102,.18,.134),(.0,.203,.139),(.102,.18,.124),(.396,.204,.149),(.494,.202,.131),(.54,.138,.098),(.557,.068,.063)],cloth,n=18,shape=.88)
 for j in range(5):
  y=-.09+j*.111;w=[.208,.201,.193,.205,.214][j];d=[.147,.144,.143,.154,.157][j]
  roll(coat,y+.048,w,d,.115,tint(cloth,1-j*.012))
 coat.box((0,.187,-.151),(.015,.655,.016),tint(cloth,.79),.004)
 for u in range(6):coat.ball((.003,u*.096-.034,-.159),(.0067,.0067,.003),'776c59:1')
 for s in [-1,1]:
  coat.tube((.122*s,.027,-.119),(.155*s,.148,-.085),.013,tint(cloth,.76))
 roll(coat,.484,.174,.155,.094,scarf)
 roll(coat,.524,.16,.144,.065,tint(scarf,1.07))
 coat.box((-.078,.372,-.157),(.105,.286,.043),scarf,.014,rot=(0,-5,-6))
 for y in [.261,.274,.286]:coat.box((-.09,y,-.181),(.102,.005,.004),tint(scarf,1.39),.002,rot=(0,-5,-6))
 if idx==4:
  coat.box((0,.213,-.163),(.365,.57,.028),scarf,.015)
  coat.box((0,.11,-.185),(.217,.119,.016),tint(scarf,.79),.006)
 else:
  coat.box((0,.247,.173),(.348,.477,.175),'334046',.056)
  coat.box((0,.162,.261),(.31,.171,.044),'785c48',.025)
  for s in [-1,1]:
   curve(coat,[(s*.142,.186,.167),(s*.144,.51,.102),(s*.155,.531,-.044),(s*.16,.34,-.114),(s*.19,.13,-.044)],.022,'383943')
 coat.box((.104,.334,-.152),(.07,.039,.009),'fcdea7',.004)
 coat.box((.104,.334,-.158),(.048,.006,.002),scarf)
 for s in [-1,1]:
  arm=Shape('arm'+str(s));hand=Shape('hand'+str(s));leg=Shape('leg'+str(s));shin=Shape('shin'+str(s))
  bundle.extend([arm,hand,leg,shin])
  for j in range(3):roll(arm,-.06-j*.099,.084-j*.003,.089,.135,cloth)
  arm.ball((0,.0,.0),(.085,.089,.09),cloth)
  hand.lathe([(-.236,.053,.056),(-.159,.071,.076),(-.04,.082,.076),(.033,.07,.063)],cloth)
  roll(hand,-.22,.058,.059,.06,tint(scarf,.65))
  hand.ball((0,-.276,-.005),(.042,.073,.049),skin)
  for i in range(4):hand.tube((0,-.282,(i-1.5)*.021),(-s*.014,-.348-abs(i-1.5)*-.006,(i-1.5)*.0195),.013,skin,.009)
  hand.ball((-s*.034,-.281,-.034),(.019,.042,.018),skin)
  leg.lathe([(-.464,.078,.092),(-.37,.08,.09),(-.06,.096,.116),(.058,.088,.092)],pant)
  shin.ball((0,0,0),(.081,.082,.093),pant)
  shin.lathe([(-.347,.066,.068),(-.147,.078,.092),(-.004,.08,.088)],pant)
  roll(shin,-.343,.071,.073,.056,tint(pant,.8))
  shin.box((0,-.402,-.05),(.151,.122,.283),boot,.042)
  shin.box((0,-.468,-.052),(.153,.033,.288),'c5baab',.015)
  for j in range(3):shin.tube((-.04,-.343,-.124+j*.018),(.04,-.343,-.124+j*.018),.005,'e9d8bf')
 save('winter'+str(idx),bundle)
if __name__=='__main__':
 for idx in range(5):avatar(idx)
