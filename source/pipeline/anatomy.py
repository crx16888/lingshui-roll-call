"""Author the three distinct stylised, asymmetric infected heads in local coordinates.
The lower jaw remains a separate surface for breathing, impacts and the warning cry.
"""
from sculpt import *
def shell(g,p,col,base=.67):
 # Closed loops along y. Fit averaged normals to irregular skin and assign colour per vertex.
 p=np.asarray(p); m,n,_=p.shape
 norm=unit(np.cross(np.roll(p,-1,axis=1)-np.roll(p,1,axis=1),np.gradient(p,axis=0)))
 i=np.arange((m-1)*n);j=i//n*n+(i+1)%n
 tri=np.stack([[i,j,i+n],[i+n,j,j+n]],axis=-1).transpose(1,2,0).reshape(-1,3)
 g.raw(p.reshape(-1,3)[tri],np.array(col).reshape(-1,4)[tri],norm.reshape(-1,3)[tri])
def cblend(x,t,col):
 a=c8(x)*1.;a[:3]=a[:3]*(1-t)+c8(col)[:3]*t
 return a
def sculpt_head(head,jaw,kind,skin,sinew,glow,hot):
 rand=random.uniform
 tooth='c8b58e:6'; bone='b6ae97:5'; eye='150e19:6'; dusk='322129:5'; gums='56252d:5';dark='100e18:6';hair=['231f25:4','35282a:4','2b2226:5'][kind]
 # y, width, frontal and occipital sagittal limits, flatter mid-face than the cranium
 loops=[[.031,.055,.072,.032],[.058,.079,.102,.062],[.071,.086,.127,.074],[.086,.087,.136,.083],[.102,.094,.128,.089],[.116,.101,.122,.096],[.128,.104,.118,.102],[.139,.102,.113,.104],[.15,.1,.111,.106],[.16,.101,.114,.108],[.173,.102,.124,.11],[.182,.104,.125,.112],[.197,.105,.121,.11],[.209,.105,.116,.109],[.223,.101,.111,.106],[.235,.095,.102,.099],[.249,.084,.09,.086],[.26,.069,.077,.071],[.268,.049,.054,.056],[.275,.032,.032,.035],[.277,.011,.014,.013],[.279,.001,.001,.001]]
 p=[];cols=[]
 for row,(y0,w,front,back) in enumerate(loops):
  r=[];c=[]
  for j in range(48):
   angle=2*pi*j/48; y=y0
   x=w*cos(angle)
   ss=sin(angle)
   z=-ss*(back if ss<0 else front)
   ff=max(ss,0)**.33
   # the eyes sink into the skull, the malar ridge and brow come forward.
   def falloff(X,Y,rx,ry):return math.exp(-((abs(x)-X)/rx)**2-((y-Y)/ry)**2)
   orbit=falloff(.043,.148,.033,.021)*ff
   brow=falloff(.043,.172,.052,.013)*ff
   cheek=falloff(.063,.12,.028,.012)*ff
   jawh=falloff(.062,.082,.027,.026)*ff
   nose=falloff(.0,.14,.016,.032)*ff
   bruising=max(.0,min(1.,.75*orbit+.58*jawh+.21*(1.-ss)+.48*falloff(.071,.18,.018,.029)))
   z+=(.017*orbit+.008*jawh-.009*brow-.016*cheek-.022*nose-.008*ss**3*math.exp(-((y-.085)/.026)**2))
   y+=.0057*math.sin(x*23.-kind*.32)*ff-.004*brow*(1.-abs(x)*15.)
   d=.0015*sin(197*x+ss*7)+.0008*sin(j*3.71+y*331)
   z+=d;x+=.002*sin(y*41.-.78)+.0028*kind*ss
   # rough, dry lesions on one side of forehead; mottling is baked so it follows the skull.
   lesion=max(.0,min(1.,(sin(57*x-y*64)+.48*sin(117*y+83*z)+.36*sin(127*x+277*z)-.46)*1.24)) 
   lesion*=max(.0,min(1.,(y-.12)*11+abs(x)*4))
   col=cblend(skin,bruising,dusk)
   col=cblend(col,lesion*.54,sinew)
   col=tint(col,rand(.9,1.045)+.11*max(.0,ss)+.08*cheek)
   r.append([x,y,z]);c.append(col)
  p.append(r);cols.append(c)
 shell(head,p,cols)
 # nasal bridge, fractured tip, nostrils
 head.lathe([(.106,.009,.011,0,.135),(.114,.02,.014,0,.14),(.122,.016,.022,0,.142),(.135,.011,.021,-.001,.133),(.163,.009,.015,0,.121),(.178,.006,.008,0,.119)],cblend(skin,.16,sinew),n=11,jitter=.086)
 for h in [-1,1]:
  head.ball((.013*h,.114,-.14),(.011,.009,.012),skin,8,5,jitter=.095)
  head.ball((.01*h,.11,-.149),(.006,.004,.007),dark,7,4,rot=(-19,0,h*18))
  # rolled, folded ears and neck sinews
  head.ball([.099*h,.113,.003],[.018,.037,.023],cblend(skin,.19,sinew),9,6,rot=(15,0,-h*4),jitter=.052)
  head.ball([.109*h,.113,-.008],[.009,.026,.014],dusk,7,5,rot=(20,0,h*6))
  # hollow socket, dimly lit sclera and a single sharply readable pinpoint
  x=.042*h;y=.148+.0045*h
  head.ball([x,y,-.103],[.034,.021,.019],dusk,12,6,rot=(1,-h*17,h*5),jitter=.067)
  head.ball([x,y,-.112],[.026,.014,.015],eye,11,6,rot=(1,-h*14,h*7))
  head.ball([x,y,-.118],[.016,.009,.011],['d8ac7c:2','d9c376:2','e2b6dc:2'][kind],11,5,rot=(1,-h*15,h*7))
  head.ball([x-.002*h,y-.001,-.128],[.0068,.0072,.0041],glow,9,5)
  head.ball([x-.003*h,y+.0005,-.132],[.0022,.0047,.0015],dark,7,4)
  # sharp lids, stained cheek sockets
  head.line([[.019*h,y+.001,-.126],[.033*h,y+.009,-.13],[.047*h,y+.01,-.125],[.063*h,y+.008,-.116],[.074*h,y+.004,-.105]],[.005,.005,.005,.004,.001],dusk,6)
  head.line([[.019*h,y-.001,-.126],[.031*h,y-.006,-.129],[.043*h,y-.009,-.126],[.059*h,y-.006,-.119],[.067*h,y,-.107]],[.003,.004,.005,.003,.001],sinew,6)
  for j in range(4):
   x=h*rand(.026,.071)
   head.line([[x,y-.011,-.127+abs(x)*.169],[x+h*.004,y-.022,-.13+abs(x)*.19],[x-h*.007,y-rand(.035,.061),-.123+abs(x)*.213]], [.0018,.0012,.0002],dusk if j!=1 else sinew,4)
  # A lopsided eyebrow. No forehead spikes.
  head.line([[.011*h,y+.014,-.135],[.036*h,y+.024,-.129],[.059*h,y+.025,-.116],[.076*h,y+.017,-.095]],[.004,.005,.003,.0001],hair,6)
  for j in range(4):
   x=rand(.017,.082)*h
   z=-.122*math.sqrt(max(.1,1-(x/.11)**2))
   yy=.186+rand(.001,.039)
   head.line([[x,yy,z-.001],[x+.005*h,yy+.013,z+.003],[x+.001*h,yy+.028,z+.012]],[.0018,.0011,.0001],sinew,4)
 # ragged upper lip / gum line; asymmetric chipped teeth
 head.ball([0,.068,-.127],[.057,.026,.024],dark,15,7,rot=(0,1,3))
 head.ball([.0,.08,-.136],[.051,.016,.016],gums,13,6,jitter=.1)
 for h in [-1,1]:
  head.line([[.0,.089,-.151],[.02*h,.09,-.148],[.043*h,.082,-.14],[.057*h,.066,-.117],[.064*h,.074,-.098]],[.004,.004,.006,.005,.0005],cblend(skin,.42,sinew),8)
  head.line([[.017*h,.106,-.14],[.034*h,.104,-.133],[.053*h,.091,-.122],[.064*h,.077,-.095]],[.0015,.0027,.002,.0001],dusk,5)
 jaw.ball([0,-.018,-.042],[.064,.031,.079],dark,12,6)
 jaw.ball([.002,-.048,-.049],[.061,.039,.071],cblend(skin,.19,sinew),12,6,jitter=.08)
 jaw.ball([.004,-.043,-.083],[.051,.028,.04],cblend(skin,.22,gums),12,6)
 jaw.ball([.003,-.028,-.079],[.053,.014,.047],gums,12,6)
 jaw.ball([0,-.019,-.074],[.031,.008,.035],sinew,10,4)
 for h in [-1,1]:
  jaw.line([[.054*h,.0,.012],[.077*h,-.024,-.014],[.058*h,-.049,-.061],[.023*h,-.054,-.101]],[.015,.016,.014,.013],cblend(skin,.23,gums),8)
 for i in range(-5,6):
  x=i*.0093;z=-.152+.014*(i/5)**2
  ln=rand(.006,.015)
  if i!=[3,-1,4][kind]:head.box((x,.072-ln*.41,z),(.0088,ln,.009),tint(tooth,rand(.81,1.07)),.0019,(rand(-14,9),-4*i,rand(-7,7)))
  if i not in [-2,3]:
   jaw.box((x*.96,-.023+ln*.26,z+.04),(.008,ln*.85,.007),tint(tooth,rand(.82,1)),.0013,(rand(-9,18),-4*i,rand(-7,7)))
 # irregular damp hairline, locks falling to the temple or across one eye
 if kind!=2:
  if kind==0:
   head.lathe([(.173,.089,.058,0,-.047),(.213,.106,.103,0,-.012),(.247,.095,.089,0,.002),(.273,.062,.06,0,-.002),(.286,.024,.025,0,-.006)],hair,n=23,jitter=.067)
   for j in range(21):
    x=rand(-.064,.085)
    z=-.116*math.sqrt(1-(x/.113)**2)
    head.line([[x*.35,.267,-.044],[x-.017,.24,.79*z],[x,.211,z-.005],[x+.011,rand(.147,.206),z-.018]],[.012,.009,.005,.0001],tint(hair,rand(.62,1.49)),4)
  for j in range(78 if kind==0 else 28):
   a=j*2.39996
   x=.092*cos(a);z=.094*sin(a)
   lean=rand(-.8,.8)
   y=.239+rand(-.006,.021)
   ym=(.13 if z>.0 else .18)+rand(-.036,.03)
   if z<-.036:ym+=.043
   if kind==1:ym+=.01
   p=np.array([x*.31-.014,.263+rand(.0,.019),z*.16])
   q=np.array([x*.84-.011,y,z*.81])
   r=np.array([x*1.13-.005,.204+rand(.0,.016),z*1.23])
   tip=np.array([x*1.2+lean*.022,ym,z*1.3+.009])
   width=.009 if kind==0 else .007
   col=tint(hair,rand(.63,1.38))
   if kind==1 and (x<.025 or z<.055):continue
   head.line([p,q,r,tip],[width*1.12,width,width*.59,.0005],col,5)
   if j%3==0:head.line([q+[.004,.009,.002],r,tip+[.02,-.035,.015]],[.004,.003,.0001],col,4)
  for i in range(8 if kind==0 else 2):
   x=-.088+.009*i;z=-.115*math.sqrt(1-(x/.113)**2)
   head.line([[x*.41,.255,-.071],[x,.223,z-.009],[x+.01,rand(.183,.209),z-.019],[x+rand(.009,.021),rand(.134,.192),z-.028]],[.016,.008,.005,.0002],hair,5)
 # Slender growths, thicker around the echoer's left temple (readable in silhouette).
 side=-1 if kind==1 else 1
 for j in range([6,9,22][kind]):
  a=j*2.4
  x=(.085+.021*cos(a))*side
  y=.177+.057*sin(a)
  z=.024+rand(-.078,.044)
  radius=rand(.007,.022)*[.64,.9,1.89][kind]
  p=np.array([x,y,z])
  head.ball(p,[radius,radius*.92,radius*1.22],cblend(sinew,.27,skin),7,5,jitter=.19)
  d=np.array([side*.76,.36,-.49])*radius
  head.ball(p+d,[radius*.46,radius*.7,radius*.53],glow if j%5==0 else cblend(sinew,.43,bone),7,4,rot=(9,0,-41*side),jitter=.13)
 if kind==2:
  for i in range(11):
   a=i*2.397
   p=np.array([.05+.048*cos(a),.222+.043*sin(a),.065])
   head.ball(p,[.061,.047,.04],sinew,8,5,jitter=.22)
   head.ball(p+[.017,.021,.014],[.046,.021,.051],cblend(skin,.14,sinew),8,4,rot=(-24,0,i*22),jitter=.14)
