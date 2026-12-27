"""Parametric 3D craniofacial mesh in metres with a hand-landmarked diffuse atlas.
Facial relief, lip parting, eyelid folds and ears are modeled, hair uses separate locks.
UV16 in CUSTOM0 so the original LSC reader is unchanged. No network or ML dependency.
"""
from sculpt import *
from scipy.interpolate import PchipInterpolator as Spline
from scipy.interpolate import CubicSpline
from numpy import exp
# centre x and y of hairline, brows, eyes, nose wings, commissure, chin, jaw breadth
LAND=[(264,94,200,239,329,378,457,.93),(773,84,193,226,318,369,452,1.02),(262,601,691,725,813,866,962,1.09),(781,607,701,733,826,881,969,1.),(264,1103,1200,1246,1336,1378,1469,1.07),(777,1080,1198,1234,1325,1378,1470,1.12)]
WIDTH=[
 [140,139,136,132,118,98,67,22],
 [139,141,139,132,121,111,86,27],
 [144,146,145,139,128,119,93,24],
 [146,148,146,140,128,119,90,27],
 [139,142,141,139,131,112,75,21],
 [145,150,150,149,140,111,80,23]]
SKIN=['f2c5ad','d9a382','d99b7d','e4af91','e6ad90','c69272']
def surface(g,q,colors,rev=False):
 m,n=q.shape[:2]
 i=np.arange((m-1)*(n-1));i+=i//(n-1)
 ind=np.vstack([np.stack([i,i+1,i+n],1),np.stack([i+1,i+n+1,i+n],1)])
 p=q.reshape(-1,3)
 nn=unit(np.cross(np.gradient(q,axis=1),np.gradient(q,axis=0))).reshape(-1,3)
 if rev:ind=ind[:,::-1];nn=-nn
 c=colors.reshape(-1,4)[ind] if isinstance(colors,np.ndarray) and colors.ndim==3 else colors
 g.raw(p[ind],c,nn[ind])
def rgb(uv):
 code=np.rint(np.clip(uv,0,1)*65535).astype('<u2')
 return np.ascontiguousarray(code).view(np.uint8).reshape(*uv.shape[:2],4)
def head(idx):
 # Surface rings, looking down -Z, origin between the ears.
 cx,top,brow,eye,nose,mouth,chin,jaw=LAND[idx]
 f=idx in (0,4)
 H=Shape('face')
 profile=np.array([ # y, width, z-depth at front and back (mm)
 (-106,1,68,-67),(-103,20,77,-51),(-97,31,82,-28),(-88,42,82,7),
 (-79,49,81,29),(-68,55,84,45),(-52,61,85,63),(-36,65,85,77),
 (-21,70,86,87),(-6,72,85,96),(7,72,82,100),(26,71,85,101),(43,72,86,99),
 (64,74,82,94),(82,72,72,85),(99,63,58,71),(116,47,39,52),(126,28,21,32),(131,1,-4,5)],float)
 v=profile[:,0]
 wt=profile[:,1].copy()
 wt*=1.+(jaw-1.)*np.interp(v,[-106,-75,-33,30],[.3,1.,.54,.25])
 # Natural under-jaw curve at the nape. Denser sampling around the eyes and mouth.
 y=np.unique(np.r_[np.arange(-106,132,3),np.arange(-78,-52,1.0),np.arange(-43,-19,1.35),np.arange(-5,20,.90),-63.,131.])
 ang=np.r_[np.linspace(-pi,-1.45,16,endpoint=False),np.linspace(-1.45,1.45,96,endpoint=False),np.linspace(1.45,pi,17)]
 y,a=np.meshgrid(y,ang,indexing='ij')
 ww=Spline(v,wt)(y);front=Spline(v,profile[:,2])(y);back=Spline(v,profile[:,3])(y)
 x=ww*np.sin(a)
 cs=np.cos(a);ax=abs(x)
 frac=1.-np.power(abs(cs),.76)
 # Flatten the facial plane slightly compared with the back of the skull.
 z=(back-front)*.5-(front+back)*.5*np.where(cs>0,1.-frac,cs)
 def gauss(x0,y0,w,d):
  return exp(-((ax-x0)/w)**2-((y-y0)/d)**2)
 disp=3.4*gauss(37,-14,18,21)+2.3*gauss(33,24,25,8)-4.1*gauss(30,8,22,13)
 disp+=3.8*gauss(30,7,13,6)+1.35*gauss(21,1,16,5)+3.2*gauss(0,-54,32,19)
 disp+=gauss(0,-12,8,25)*(8.7 if f else 12.2)+gauss(0,-27,10.6,9.3)*(13.3 if f else 15.2)
 disp+=gauss(11,-33,5.7,5.8)*7.+gauss(0,-36,4.,6.)*5.-gauss(7,-36,3.,2.4)*2.
 disp+=1.55*gauss(4,-46,2.75,8)-1.*gauss(0,-46,2.4,7)
 disp+=2.6*gauss(0,-59,19,4.2)+3.8*gauss(0,-67,17,4.)-2.05*gauss(0,-63,19,1.7)
 disp-=1.65*gauss(21,-62,5,6)+2.*gauss(0,-77,19,5)
 disp+=gauss(0,-88,22,9)*3.3
 z-=disp*np.clip(cs*2.8,0,1)
 # Per-portrait UV landmarks at the jaw, eye line and hairline.
 ys=[-106,-63,-36,7,26,78,131]
 vv=Spline(ys,[chin,mouth,nose,eye,brow,top,top-92])(y)
 pix=np.array(WIDTH[idx])[::-1]
 extent=Spline([-106,-103,-91,-79,-61,-27,2,25,55,95,131],[1,pix[0],pix[1],pix[2],pix[3],pix[4],pix[5],pix[6],pix[7],136,10])(y)
 u=cx+np.sin(a)*extent
 uv=np.stack([u/1024,vv/1536],-1)
 # Lift jaw corners where the skull meets the neck.
 lifted=y+np.clip((-y-23.)/73.,0,1)**1.2*(1.-np.clip(cs,0,1))*21
 p=np.stack([x,lifted,z],-1)*.001
 # Horizontal rings wind down -Z when reversed.
 surface(H,p,rgb(uv),True)
 return H
def accessory(idx):
 f=idx in [0,4]
 g=Shape('trim')
 skin=SKIN[idx]
 for s in (-1,1):
  g.ball((.071*s,-.007,.001),(.013,.028,.013),tint(skin,.97),n=18,rings=12,rot=(8,0,-s*7))
  g.ball((.078*s,-.007,-.006),(.006,.017,.006),tint(skin,.82),n=12,rot=(8,0,-s*7))
  g.ball((.076*s,-.025,-.005),(.006,.009,.006),skin)
  g.line([(.075*s,.009,-.007),(.081*s,.012,-.007),(.083*s,-.002,-.008),(.079*s,-.016,-.011)],[.002,.0021,.0016,.001],tint(skin,.95))
  if idx==0:
   g.ball((s*.078,-.028,-.011),.0024,'fff0c1:1')
   g.tube((s*.078,-.028,-.011),(s*.078,-.041,-.011),.0006,'d8a96a:1')
   g.ball((s*.078,-.041,-.011),(.0022,.0037,.0022),'f7e8d7')
  if idx in (1,4):
   points=[(s*(.032+.0257*cos(a)),.005+.0188*sin(a),-.097+.006*cos(a)) for a in np.linspace(0,2*pi,35)]
   g.line(points,[.00097]*len(points),'543d34:1' if idx==1 else 'a2835f:1')
   g.tube((s*.058,.006,-.091),(s*.074,.004,.014),.00143,'4f4142:1')
 if idx in (1,4):g.tube((-.007,.009,-.102),(.007,.009,-.102),.0011,'725e4d:1')
 if idx in (2,3,4):
  c=['','','e29e42','387073','34735e'][idx]
  g.ball((0,.083,.011),(.092,.079,.109),c+':4',n=36,rings=18)
  g.lathe([(.043,.089,.106),(.047,.093,.110),(.072,.094,.111),(.076,.091,.109)],tint(c,.95),(0,0,.009),n=48)
  if idx==2:g.ball((0,.151,.012),.022,c)
  if idx==4:g.ball((0,.055,-.097),(.092,.009,.064),c,n=26)
  g.box((0,.061,-.099),(.031,.016,.003),'e9d9b6',.001)
 return g
def hair(idx):
 rng=np.random.default_rng(422+idx)
 g=Shape('hair')
 col=['151417','221d20','1a171c','1e1a1b','1e181a','363135'][idx]
 # Swept hair locks with oval section. The third colour channel is not a transparency flag.
 def lock(path,width,depth,hint,light=1.,segments=18,sides=8):
  path=np.array(path,dtype=float)*.001
  up=np.linspace(0,1,len(path))
  t=np.linspace(0,1,segments)
  ctr=CubicSpline(up,path)(t)
  tangent=unit(np.gradient(ctr,axis=0))
  normal=unit(np.cross(tangent,np.array(hint)))
  side=unit(np.cross(normal,tangent))
  theta=np.linspace(0,2*pi,sides+1)[None,:]
  rx=np.interp(t,up,width)[:,None]*.001;rz=np.interp(t,up,depth)[:,None]*.001
  v=ctr[:,None,:]+side[:,None,:]*(rx*np.cos(theta))[:,:,None]+normal[:,None,:]*(rz*np.sin(theta))[:,:,None]
  tint0=c8(col).astype(float)*light
  colors=tint0[None,None,:]*(.8+.31*np.sin(theta)**2+.11*np.sin(5*theta))[:,:,None]*(1.+.23*np.exp(-((t-.28)/.15)**2)[:,None,None])
  surface(g,v,colors)
 # Scalp, sloped parting.
 g.ball((0,.073,.025),(.081,.066,.091),col,n=38,rings=22)
 g.ball((0,.039,.048),(.083,.097,.068),col,n=36,rings=20)
 for s in [-1,1]:
  g.ball((.071*s,.043,.004),(.011,.049,.056),col,n=20,rings=13,rot=(0,0,-s*6.))
 if idx==0:
  # Solid inner mass of straight hair, with a tapered lower hem. Back hair swings separately.
  back=Shape('locks')
  back.lathe([(-.467,.038,.002,0,-.202),(-.416,.128,.011,0,-.199),(-.346,.157,.026,0,-.19),(-.21,.161,.037,0,-.175),(-.152,.145,.054,0,-.144),(-.063,.103,.065,0,-.081),(.031,.086,.064,0,-.057),(.097,.073,.059,0,-.035)],col,n=40,shape=.85)
  # Center part with a root layer under the fine fibers.
  g.ball((.001,.096,-.029),(.065,.040,.049),col,n=44,rings=22)
  g.ball((0,.072,.002),(.079,.061,.078),col,n=40,rings=25)
  for sign in [-1,1]:
   g.ball((sign*.059,.063,-.015),(.019,.041,.052),col,n=22,rings=16,rot=(3,sign*8,-sign*11))
   g.ball((sign*.071,.014,-.007),(.012,.05,.043),col,n=20,rings=19)
  g.lathe([(.041,.077,.082),(.060,.079,.084),(.075,.073,.085),(.086,.07,.079),(.099,.066,.072),(.115,.057,.058),(.128,.041,.041),(.137,.005,.005)],col,(0.,0.,.006),n=44)
  for s in [-1,1]:
   for j in range(32):
    r=j/31; x=sin(r*pi*.5);z=cos(r*pi*.5)
    end=rng.uniform(-471,-391)-26*(1-x)
    path=[(s*(6+7*x),136,17+15*z),(s*65*x,103,6+76*z),(s*83*x,41,12+103*z),(s*97*x,-56,32+96*z),(s*139*x,-146,87+110*z),(s*159*x,-224,145+69*z),(s*156*x,-362,169+54*z),(s*(148*x+rng.uniform(-5,6)),end,184+41*z)]
    old=g;g=back
    lock(path,[9,12,13,14,15,14,12,.16],[4,6,7,8,7,7,5,.1],(z,0,-s*x),rng.uniform(.76,1.76),23)
    g=old
   # Long locks that fall over the shoulders, plus narrow flyaways.
   for j in range(18):
    r=j/17
    x=s*(73+12*r)
    fringe=6.*sin(r*3.1415)
    length=rng.uniform(-383,-284)+52*r+(-64 if s<0 else 6)
    path=[(s*50,89,-42),(x*.90,52,-45+19*r),(x,-5,-43+17*r),(x*1.05,-49,-48+16*r),(s*(87+23*r),-99,-91+4*r),(s*(84+32*r),-151,-129+16*r),(s*(91+29*r),-210,-143+13*r),(s*(91+31*r),-250,-145+13*r),(s*(88+29*r+fringe),length,(-142 if s<0 else -106)+8*r)]
    lock(path,[6,7,9,8,9,8,8,5,.17],[3,5,6,6,6,6,5,4,.14],(1,.01,0),rng.uniform(.86,1.28),31)
   for j in range(14):
    t=j/13;lean=8*sin(t*4)
    lock([(s*28,106,-66),(s*59,67,-70),(s*(62+t*7),30,-68+t*9),(s*(68+t*8),-12,-58+t*9),(s*(70+11*t),-47,-64+t*9),(s*(68+20*t+lean),rng.uniform(-118,-66),-67+t*12)],[3,4,2.7,1.9,1,.02],[1.6,2.,1.7,1.,.8,.06],(1,0,1*s),1.29,20,6)
   # Coarse to fine layered sweep over the hairline. The fine wisps are actual splines.
   for j in range(63):
    t=j/62;z=-76+130*t
    h=138-53*(1.-t)**5-18*t**5
    bend=t**.62
    pts=[(s*.1+1,h,z),(s*18, min(141,h+3),z*.99-3),(s*41,min(125,h-7),z*.945-5),(s*63,58+44*bend,z*.87-6),(s*76,21+52*bend,z*.67+2),(s*79,-4+18*bend,z*.47+5)]
    lock(pts,[3.8,4.,5.,5.,5.,.35],[1.9,2.,2.,2.,3.,.55],(0,.14,1),rng.uniform(.78,1.66),22,6)
   for j in range(11):
    a=rng.uniform(.0,1.)
    lock([(s*(31+8*a),84,-76),(s*(54+8*a),58,-74),(s*(62+6*a),22,-67),(s*(58+10*a),-15,-73),(s*(64+11*a),-46,-78),(s*(60+30*a),-89-17*a,-72)],[.6,1.4,.9,.52,.22,.01],[.56,.67,.48,.3,.22,.01],(1.,0.,s*.8),1.33,25,5)
  return [g,back]
 if idx in (1,5):
  for j in range(32):
   t=j/31.;x=t*152.-76.;z=-88+40*abs(x/76.)**2
   ht=46+10*cos(t*pi)+rng.uniform(-5,6)-abs(x/76.)**4*32
   d=14 if idx!=1 else 31
   if idx==1:ht+=-18*exp(-((x+37)/24)**2)+13
   lock([(x*.6+d,125,19),(x*.82+d,111,z*.6),(x*.94+d*.4,87,z),(x,ht,z-4)],[8.,12,12,.3],[4,7,7,.2],(1,.0,.0),rng.uniform(.9,1.66),12)
 if idx==4:g.ball((0,.042,.121),(.057,.052,.05),col,n=24,rings=15)
 return [g]
