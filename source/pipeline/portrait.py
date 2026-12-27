"""Parametric 3D craniofacial mesh in metres with a hand-landmarked diffuse atlas.
Facial relief, lip parting, eyelid folds and ears are modeled, hair uses separate locks.
UV16 in CUSTOM0 so the original LSC reader is unchanged. No network or ML dependency.
"""
from sculpt import *
from scipy.interpolate import PchipInterpolator as Spline
from scipy.interpolate import CubicSpline
from numpy import exp
# centre x and y of hairline, brows, eyes, nose wings, commissure, chin, jaw breadth
LAND=[(264,94,200,239,329,378,457,.965),(773,84,193,226,318,369,452,1.02),(262,601,691,725,813,866,962,1.09),(781,607,701,733,826,881,969,1.),(264,1103,1200,1246,1336,1378,1469,1.07),(519,54,265,329,510,607,756,.966),(518,817,1028,1103,1271,1377,1530,.98)]
WIDTH=[
 [140,139,136,132,118,98,67,22],
 [139,141,139,132,121,111,86,27],
 [144,146,145,139,128,119,93,24],
 [146,148,146,140,128,119,90,27],
 [139,142,141,139,131,112,75,21],
 [282,280,268,249,220,193,132,43],
 [278,277,275,252,229,187,117,42]]
SKIN=['f2c5ad','d9a382','d99b7d','e4af91','e6ad90','e7b095','efb69d']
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
# Full-resolution portraits. The origin moves by a few pixels through the jaw,
# rather than mirroring one half of the face onto the other.
CLOSE={
 0:([652,653,647,637,636,617,625],[1206,960,836,550,443,123,1],5.97),
 5:([637,642,637,634,630,626,624],[1219,983,857,576,466,142,6],5.78),
 6:([669,670,662,658,657,662,647],[1199,949,831,555,460,101,1],5.63)}
def head(idx):
 # Surface rings, looking down -Z, origin between the ears.
 cx,top,brow,eye,nose,mouth,chin,jaw=LAND[idx]
 f=idx in (0,4,5,6)
 H=Shape('face')
 profile=np.array([ # y, width, z-depth at front and back (mm)
 (-106,1,68,-67),(-103,20,77,-51),(-97,31,82,-28),(-88,42,82,7),
 (-79,49,81,29),(-68,55,84,45),(-52,61,85,63),(-36,65,85,77),
 (-21,70,86,87),(-6,72,85,96),(7,72,82,100),(26,71,85,101),(43,72,86,99),
 (64,74,82,94),(82,72,72,85),(99,63,58,71),(116,47,39,52),(126,28,21,32),(131,1,-4,5)],float)
 if idx in CLOSE:
  # Mandible cross-sections measured across a softly rounded chin, not a cone.
  profile[:10,1]={
     0:[3,19,32,45,52.5,58,63,67,70,71],
     5:[3,18,31,43,51,57,63,67,70,71],
     6:[3,20,35,46,54,61,66,69,71.5,72.5]}[idx]

  profile[:6,2]=[72,76,80,81,80,83]

  profile[:,2]-=np.array([0,0,.4,.4,1.,1.3,1.1,.8,1,1,.7,.5,.1,0,0,0,0,0,0])
  jaw={0:1.0,5:.982,6:1.01}[idx]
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
 disp+=2.9*gauss(0,-59,19,4.2)+3.8*gauss(0,-67,17,4.)-2.05*gauss(0,-63,19,1.7)
 disp-=1.65*gauss(21,-62,5,6)+2.*gauss(0,-77,19,5)
 disp+=gauss(0,-88,22,9)*3.3
 if idx in CLOSE:
  disp+=gauss(27,-64,16,11)*.8
  disp+=gauss(43,-24,22,24)*{0:1.6,5:.8,6:2.4}[idx]
  disp+=gauss(0,-16,11,24)*{0:-.55,5:1.3,6:-1.45}[idx]
  disp+=gauss(38,8,16,7)*1.32-gauss(31,15,22,6)*.65
  disp-=gauss(12,-36,4.,3.1)*1.1
  disp+=gauss(28,-53,5.2,8.7)*(-1.85 if idx==6 else -.77)
  disp+=.46*np.sin(x*.053)*gauss(22,-44,33,51)
 z-=disp*np.clip(cs*2.8,0,1)
 # Per-portrait UV landmarks at the jaw, eye line and hairline.
 ys=[-106,-63,-36,7,26,78,131]
 vv=Spline(ys,[chin,mouth,nose,eye,brow,top,max(0,top-126) if idx>4 else top-92])(y)
 pix=np.array(WIDTH[idx])[::-1]
 extent=Spline([-106,-103,-91,-79,-61,-27,2,25,55,95,131],[1,pix[0],pix[1],pix[2],pix[3],pix[4],pix[5],pix[6],pix[7],pix[7]*.93,10])(y)
 u=cx+np.sin(a)*extent
 uv=np.stack([u/1024,vv/1536],-1)
 if idx in CLOSE:
  cx0,positions,scale0=CLOSE[idx]
  center=Spline(ys,cx0)(y)
  yuv=Spline(ys,positions)(y)
  # Keep vertical proportions of the actual mouth and eyelid arcs. The temples
  # taper a little before the ears to avoid streaking hair into the cheeks.
  falloff=np.interp(y,[-106,-103,-96,-83,-52,5,36,86],[.84,.878,.93,1.,1.03,1.,1.,1.])
  width0=x*scale0*falloff
  u=center+width0
  vv=yuv-3.1*np.sign(x)*np.exp(-((y+60)/23)**2)*np.clip(abs(x)/38.,0,1)
  uv=np.stack([u/1254,vv/1254],-1)
 # Lift jaw corners where the skull meets the neck.
 lifted=y+np.clip((-y-23.)/73.,0,1)**1.2*(1.-np.clip(cs,0,1))*21
 if idx in CLOSE:
  # Lift the jowl behind the chin. Fill the angular cut between the upper and
  # lower jaw and retain a wider contact patch against the neck.
  lifted+=np.exp(-((y+105.)/11.)**2)*3.65
  # A rounded mandible blends into the submental plane behind the chin.
  below=np.clip((-y-69.)/29.,0.,1.)
  lifted-=below*(1.-np.clip(cs,.0,1.))*10.5
  lifted-=below*2.7*np.exp(-((ax-21.)/11.)**2)
  z+=2.6*np.exp(-((y+95.)/14.)**2)*np.clip(cs,0.,1.)
  lifted+=np.exp(-((y+69.)/26.)**2)*(1.-np.clip(cs,.0,1.))*1.4
  lifted+=np.clip((-y-78.)/20.,0.,1.)*np.clip((ax-17.)/22.,0,1)*1.43
 p=np.stack([x,lifted,z],-1)*.001
 # Horizontal rings wind down -Z when reversed.
 surface(H,p,rgb(uv),True)
 return H
def accessory(idx):
 f=idx in [0,4,5,6]
 g=Shape('trim')
 skin=SKIN[idx]
 for s in (-1,1):
  g.ball((.070*s,-.009,.001),(.011,.025,.011),tint(skin,.84),n=18,rings=12,rot=(8,0,-s*7))
  g.ball((.078*s,-.007,-.006),(.006,.017,.006),tint(skin,.68),n=12,rot=(8,0,-s*7))
  g.ball((.075*s,-.025,-.005),(.006,.009,.006),tint(skin,.85))
  g.line([(.075*s,.009,-.007),(.081*s,.012,-.007),(.083*s,-.002,-.008),(.079*s,-.016,-.011)],[.002,.0021,.0016,.001],tint(skin,.95))
  if idx==0:
   g.ball((s*.078,-.028,-.011),.0024,'fff0c1:1')
   g.tube((s*.078,-.028,-.011),(s*.078,-.041,-.011),.0006,'d8a96a:1')
   g.ball((s*.078,-.041,-.011),(.0022,.0037,.0022),'f7e8d7')
  if idx==5:
   # Slender bronze hoops and a dark enamel amber drop.
   g.line([(.080*s,-.033+.009*cos(a),-.004+.007*sin(a)) for a in np.linspace(0,2*pi,19)],[.001]*19,'dfa257:1')
   g.ball((.080*s,-.048,-.005),(.0038,.009,.0038),'9d3e26:1')
  if idx==6:
   g.ball((.079*s,-.029,-.009),.004,'f6eee4:1')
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
 col=['151417','221d20','1a171c','1e1a1b','1e181a','2e1e1b','3e271d'][idx]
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
 if idx==6:
  # A narrow curved bob tucked behind one ear. A contrasting enamel barrette
  # is attached to the head above the right eye, not projected on the face.
  g.ball((0,.016,.043),(.09,.120,.085),col,n=38,rings=26)
  g.ball((0,.079,-.012),(.077,.064,.066),col,n=34,rings=22)
  g.ball((0,-.037,.073),(.095,.088,.051),col,n=34,rings=24)
  for s in [-1,1]:
   for j in range(35):
    a=j/34*pi*.61
    x=sin(a);z=cos(a)
    pts=[(-20,137,-10),(s*68*x,104,71*z),(s*88*x,58,101*z+21),(s*95*x,4,107*z+21),(s*100*x,-54,101*z+20),(s*94*x,-103,93*z+27),(s*83*x,-122+rng.uniform(-13.,10.),86*z+35)]
    lock(pts,[9,10,12,11,10,8,.31],[5,5,7,7,6,5,.19],(z,0,-s*x),rng.uniform(.71,1.4),21,7)
   for j in range(30):
    a=j/29
    x=-25+30*a
    end=-88+rng.uniform(-19,9.) if s==1 else -50+rng.uniform(-12,6.)
    pts=[(17,138,-4+45*a),(13+s*37,116+17*a,-66+56*a),(s*66,68+38*a,-67+54*a),(s*80,32,-48+55*a),(s*86,-12,-48+54*a),(s*81,end,-36+61*a)]
    lock(pts,[6,7,9,11,9,.15],[4,4,5,4,3,.12],(0,.07,1),rng.uniform(.76,1.33),22,7)
   for r in np.linspace(.0,1.,41):
    x=21.+r*7.
    if s==1:
     pts=[(x,131,-36+r*43),(51,112,-57+r*33),(68,77,-61+32*r),(78,26,-41+22*r),(79,-38+42*r,-27+21*r)]
    else:
     pts=[(x,94+33*r,-71+r*36),(-10,80+35*r,-86+29*r),(-45,57+46*r,-85+26*r),(-71,18+49*r,-65+20*r),(-82,-9+17*r,-43+19*r),(-88,-42+9*r,-23+26*r)]
    lock(pts,[2]+[4]*(len(pts)-2)+[.18],[1.2]+[3]*(len(pts)-2)+[.09],(0,.22,1),rng.uniform(.59,1.35),23,6)
   for j in range(26):
    r=j/25.
    # Face framing wisps in front of each ear
    x=72+8*r
    pts=[(s*43,107,-52),(s*68,64,-59+r*21),(s*x,23,-55+r*27),(s*(x+1),-28,-54+21*r),(s*(x+5),-63,-50+11*r),(s*(x-4),-89-r*6,-50+r*8)]
    lock(pts,[4,5,5,5,4,.04],[2,3,4,3,2,.05],(1,0,.2),rng.uniform(.57,1.05),18,6)
   for i in range(12):
    r=i/11.
    pts=[(21.,99+r*10,-68.),(s*34,74+r*20,-83.),(s*56,43+r*17,-77.),(s*(62+r*7),3+r*15,-64.),(s*(69+r*4),-32+r*10,-54.)]
    lock(pts,[1.,1.7,.98,.72,.03],[.65,.82,.6,.38,.05],(0,.6,1),rng.uniform(.77,1.32),16,5)
   for j in range(43):
    a=j/42
    pts=[(s,141,12.),(s*47,122,-27+48*a),(s*74,94,-51+76*a),(s*83,48,-43+94*a),(s*90,15,-25+77*a)]
    lock(pts,[2,4,6,7,.21],[1,2,3,3,.1],(0,.03,1),rng.uniform(.62,1.17),16,6)
  return [g]
 if idx in (0,5):
  # Solid inner mass of straight hair, with a tapered lower hem. Back hair swings separately.
  back=Shape('locks')
  back.lathe([(-.462,.03,.002,0,-.202),(-.416,.128,.011,0,-.199),(-.346,.157,.026,0,-.19),(-.21,.152,.032,0,-.175),(-.152,.145,.054,0,-.144),(-.063,.103,.065,0,-.081),(.031,.086,.064,0,-.057),(.097,.073,.059,0,-.035)],col,n=40,shape=.85)
  # Center part with a root layer under the fine fibers.
  g.ball((.001,.096,-.024),(.065,.040,.046),col,n=44,rings=22)
  g.ball((0,.072,.002),(.079,.061,.078),col,n=40,rings=25)
  for sign in [-1,1]:
   g.ball((sign*.059,.063,-.015),(.019,.041,.052),col,n=22,rings=16,rot=(3,sign*8,-sign*11))
   g.ball((sign*.071,.014,-.007),(.012,.05,.043),col,n=20,rings=19)
  g.lathe([(.041,.077,.082),(.060,.079,.084),(.075,.073,.085),(.086,.07,.079),(.099,.066,.072),(.115,.057,.058),(.128,.041,.041),(.137,.005,.005)],col,(0.,0.,.006),n=44)
  if idx==5:
   g.ball((.007,.089,-.021),(.071,.048,.061),col,n=38,rings=19)
   for j in range(29):
    a=j/28
    pts=[(19,94+38*a,-70+26*a),(-12,88+44*a,-81+31*a),(-53,68+43*a,-77+27*a),(-70,29+38*a,-57+19*a),(-78,-2+40*a,-41+13*a)]
    lock(pts,[1,3,5,4,.12],[1.25,3,3,3,.08],(0,.8,1),rng.uniform(.72,1.48),18,6)
  for s in [-1,1]:
   for j in range(32):
    r=j/31; x=sin(r*pi*.5);z=cos(r*pi*.5)
    end=rng.uniform(-471,-391)-26*(1-x)
    path=[(s*(6+7*x),136,17+15*z),(s*65*x,103,6+76*z),(s*83*x,41,12+103*z),(s*97*x,-56,32+96*z),(s*139*x,-146,87+110*z),(s*154*x,-224,145+69*z),(s*156*x,-362,169+54*z),(s*(148*x+rng.uniform(-5,6)),end,184+41*z)]
    old=g;g=back
    lock(path,[9,12,13,14,15,14,12,.16],[4,6,7,8,7,7,5,.1],(z,0,-s*x),rng.uniform(.76,1.76),23)
    g=old
   if idx==5:
    # Long asymmetrical waves, swept across one shoulder.
    for j in range(25):
     r=j/24.;x=s*(76+11*r)
     d=rng.uniform(-438,-334)-26*r
     if s<0:
      pts=[(-54,87,-46),(-76,37,-34+31*r),(-84,-31,-15+42*r),(-99,-84,21+44*r),(-132,-176,125+41*r),(-129,-260,176+46*r),(-94-38*r,d,165+32*r)]
     else:
      pts=[(52,88,-43),(x*.92,36,-37+19*r),(x,-44,-42+28*r),(82+37*r,-104,-109+12*r),(89+40*r,-172,-146+18*r),(72+43*r,-242,-158+8*r),(92+39*r,-305,-158+12*r),(72+46*r,d,-158+16*r)]
     lock(pts,[8]+[10]*(len(pts)-2)+[.15],[3]+[6]*(len(pts)-2)+[.13],(1,.01,.0),rng.uniform(.73,1.65),28,7)
    for j in range(48):
     r=j/47;z=-63+116*r
     h=137-44*(1-r)**5-18*r**4
     x=17-6*r
     pts=[(x,h,z),(x+23*s,h+2,z-9),(s*59,91+27*r,z*.98-13),(s*79,46+36*r,z*.74-2),(s*82,2+19*r,z*.44+7)]
     lock(pts,[5,6,6,6,.2],[3,4,5,5,.1],(0,.08,1),rng.uniform(.72,1.5),17,7)
    for j in range(13):
     r=j/12
     pts=[(24,96,-69),(34*s,85,-80),(67*s,42,-63),(69*s,-10,-59-r*8),(61*s,-58,-72-r*8),((71+11*r)*s,-93-r*24,-78)]
     lock(pts,[3,3,2,1.2,1,.03],[1.5,1,1,.85,.45,.05],(1,0,.3),rng.uniform(.86,1.48),22,6)
    continue
   # Long locks that fall over the shoulders, plus narrow flyaways.
   for j in range(18):
    r=j/17
    x=s*(73+12*r)
    fringe=6.*sin(r*3.1415)
    length=rng.uniform(-383,-284)+52*r+(-64 if s<0 else 6)
    path=[(s*50,89,-42),(x*.90,52,-45+19*r),(x,-5,-43+17*r),(x*1.05,-49,-48+16*r),(s*(87+23*r),-99,-91+4*r),(s*(84+32*r),-151,-129+16*r),(s*(91+29*r),-210,-149+13*r),(s*(91+31*r),-250,-148+13*r),(s*(88+29*r+fringe),length,(-155 if s<0 else -134)+8*r)]
    lock(path,[6,7,9,8,9,8,8,5,.17],[3,5,6,6,6,6,5,4,.14],(1,.01,0),rng.uniform(.86,1.28),31)
   for j in range(14):
    t=j/13;lean=8*sin(t*4)
    lock([(s*28,106,-66),(s*59,67,-70),(s*(62+t*7),30,-68+t*9),(s*(68+t*8),-12,-58+t*9),(s*(70+11*t),-47,-64+t*9),(s*(68+20*t+lean),rng.uniform(-118,-66),-67+t*12)],[3,4,2.7,1.9,1,.02],[1.6,2.,1.7,1.,.8,.06],(1,0,1*s),1.29,20,6)
   # Coarse to fine layered sweep over the hairline. The fine wisps are actual splines.
   for j in range(63):
    t=j/62;z=-76+130*t
    h=138-49*(1.-t)**5-18*t**5
    bend=t**.62
    pts=[(s*.1+1,h,z),(s*18, min(141,h+3),z*.99-3),(s*41,min(125,h-7),z*.945-5),(s*63,58+44*bend,z*.87-6),(s*76,21+52*bend,z*.67+2),(s*79,-4+18*bend,z*.47+5)]
    lock(pts,[3.8,4.,5.,5.,5.,.35],[1.9,2.,2.,2.,3.,.55],(0,.14,1),rng.uniform(.78,1.66),22,6)
   for j in range(11):
    a=rng.uniform(.0,1.)
    lock([(s*(31+8*a),84,-76),(s*(54+8*a),58,-74),(s*(62+6*a),22,-67),(s*(58+10*a),-15,-73),(s*(64+11*a),-46,-78),(s*(60+30*a),-89-17*a,-72)],[.6,1.4,.9,.52,.22,.01],[.56,.67,.48,.3,.22,.01],(1.,0.,s*.8),1.33,25,5)
   # A soft curtain behind the outer lock covers the transition at the neck.
   if idx==0 or s==1:
    for j in range(24):
     r=j/23
     x=s*(68+r*9)
     pts=[(s*65,45,-19+31*r),(x,6,-28+34*r),(x*1.07,-46,-27+43*r),(s*(75+14*r),-88,-47+59*r),(s*(74+19*r),-118,-75+101*r),(s*(86+42*r),-168,-128+130*r),(s*(97+28*r),-225,-137+138*r)]
     lock(pts,[4,6,6,7,7,8,.1],[3.,5.,6.,7.,6.,6.,.15],(0,.17,1),rng.uniform(.69,1.13),19,6)
   # Irregular separator fibres break the hard edge of the fringe.
   for j in range(19):
    v=rng.uniform(.15,.85)
    x=s*(71+9*v)
    pts=[(s*38,104,-67),(x*.92,50,-64+rng.uniform(-8,8)),(x,-18,-62+21*v),(x*1.1,-84,-75+14*v),(x*1.24,-143,-124+17*v)]
    if idx==5 and s<0:pts=pts[:3]+[(-91,-62,-17),(-88,-119,69)]
    lock(pts,[1.3,1.,.75,.5,.02],[.67,.57,.33,.26,.04],(1,0,.47),rng.uniform(.8,1.62),19,5)
   for j in range(26):
    r=rng.uniform(.0,1.)
    x=6 if idx==0 else 19
    pts=[(x,97+16*r,-69+r*3),(x*.52+s*37,84+21*r,-80+16*r),(s*63,53+26*r,-66+11*r),(s*73,18+21*r,-47+10*r)]
    lock(pts,[.8,.88,.44,.03],[.55,.67,.33,.02],(0.,.45,1.),rng.uniform(.79,1.94),12,4)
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
