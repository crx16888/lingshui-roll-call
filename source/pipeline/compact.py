"""A fictional short automatic viewmodel. Purely decorative camera-facing shapes."""
from arms import *
def compact():
 random.seed(337)
 a=Shape('body');m=Shape('mag');b=Shape('slide');reticle=Shape('reticle')
 petrol='1d474a:1';algae='568880:1';dark='16262c:1';lime='afffb6:2';light='c9d0bf:1'
 a.lathe([(-.473,.023,.026),(-.449,.032,.034),(-.217,.034,.043),(-.167,.039,.045),(-.007,.039,.045),(.061,.026,.034),(.073,.026,.027)],petrol,(0,-.004,0),'z',smooth=False,bevel=.011)
 a.box((0.,-.091,-.019),(.04,.123,.065),glove,.008,(-16,0,0))
 a.box((0.,-.046,.074),(.044,.071,.13),dark,.011,(14,0,0))
 a.box((0.,-.052,.105),(.041,.058,.075),matte,.012,(14,0,0))
 a.box((0.,.028,-.207),(.061,.021,.458),dark,.006)
 a.box((0.,.039,-.215),(.056,.011,.474),metal,.002)
 a.box((0.,.044,-.215),(.047,.006,.46),blk,.002)
 for i in range(23):
  a.box((0,.047,.014-i*.021),(.055,.006,.012),matte,.001)
 a.box((0,-.042,-.402),(.062,.044,.127),pad,.008)
 for i in range(8):a.box((0,-.041,-.34-i*.016),(.07,.048,.007),blk,.0016)
 a.tube((0,.0,-.476),(0,.0,-.582),.026,matte,n=20)
 a.tube((0,.0,-.483),(0,.0,-.492),.027,algae,n=22)
 for i in range(5):
  a.tube((0,.0,-.509-i*.013),(0,.0,-.514-i*.013),.028,blk,n=20)
 for side in [-1,1]:
  h=float(side)
  a.box((.0387*h,.011,-.086),(.0037,.034,.194),dark,.001)
  a.box((.0389*h,-.029,-.104),(.004,.004,.167),algae,.001)
  a.box((.0411*h,.011,-.025),(.0037,.015,.031),matte,.001)
  a.box((.04*h,.011,-.124),(.003,.018,.082),ink,.001)
  a.box((.041*h,-.011,-.082),(.0035,.003,.04),light,.0007)
  for i in range(5):a.box((.037*h,.004,-.207-.019*i),(.004,.025,.01),blk,.001,(22.,0.,0.))
  for i in range(3):a.box((.042*h,.006,-.033+.008*i),(.002,.013,.003),teal,.0005,(-17.,0.,0.))
  for i in range(4):screw(a,(.042*h,-.007,-.031-.044*i),h,.00364)
  b.box((.0425*h,.014,-.136),(.008,.018,.048),metal,.002)
  b.box((.052*h,.014,-.13),(.022,.014,.02),blk,.001)
  for j in range(3):b.box((.053*h,.021,-.134+j*.005),(.015,.002,.002),edge)
 a.box((0,-.046,-.207),(.066,.049,.102),dark,.009,(7.,0.,0.))
 m.lathe([(-.202,.024,.038),(-.161,.026,.041),(-.009,.023,.037)],matte,(0,0,-.212),'y',smooth=False,bevel=.006)
 m.box((0,-.195,-.212),(.059,.026,.087),metal,.004)
 m.box((0,-.189,-.212),(.061,.005,.088),algae,.001)
 for i in range(4):m.box((0,-.116-i*.015,-.171),(.039,.005,.006),ink,.001)
 for h in [-1,1]:
  m.box((h*.025,-.13,-.217),(.0026,.082,.02),dark,.001)
  for j in range(6):m.box((h*.027,-.097-j*.013,-.218),(.002,.004,.014),lime if j<2 else metal)
 # Arch sight with a clear centre. Its optical axes are defined in viewmodel space.
 a.box((0,.051,-.148),(.08,.02,.115),blk,.004)
 a.box((0,.064,-.131),(.071,.014,.094),metal,.004)
 a.box((0,.07,-.132),(.063,.006,.088),dark,.001)
 for h in [-1.,1.]:
  a.box((h*.0315,.095,-.147),(.0077,.055,.043),matte,.002)
  a.box((h*.031,.095,-.124),(.0072,.046,.0038),metal,.001)
  a.box((h*.032,.084,-.12),(.004,.009,.003),teal,.0005)
  a.box((h*.0267,.123,-.147),(.008,.017,.044),matte,.001,(0.,0.,h*40.))
  a.tube((h*.034,.088,-.138),(h*.042,.088,-.138),.012,metal,n=16)
  a.tube((h*.041,.088,-.138),(h*.044,.088,-.138),.009,blk,n=16)
 a.box((0,.129,-.147),(.046,.007,.044),matte,.002)
 a.box((0,.13,-.124),(.042,.004,.004),steel,.001)
 # Fine illuminated segmented reticle, with a gap above the centre dot.
 reticle.ball((0,.099,-.18),(.00115,.00115,.0006),'ff5120:3',n=10,rings=6)
 for k in range(24):
  if k in (0,6,12,18):continue
  ang=2*pi*k/24
  reticle.box((.008*cos(ang),.099+.008*sin(ang),-.182),(.00074,.0023,.00072),'ff7433:2',.00007,(0,0,k*15))
 for h in [-1,1]:
  reticle.box((h*.013,.099,-.181),(.005,.00083,.0007),'ff7031:2')
 # Backplate with luminous ammo indicator and folded brace.
 a.box((0,.013,.071),(.047,.031,.014),dark,.004)
 a.box((0,.013,.079),(.037,.021,.003),ink,.001)
 a.box((0,.002,.08),(.03,.002,.001),algae)
 for h in [-1.,1.]:
  a.tube((.019*h,.011,.075),(.019*h,.011,.079),.0028,edge,n=9)
  a.box((h*.032,-.015,.04),(.007,.006,.064),metal,.001)
  a.box((.016*h,.032,.019),(.008,.01,.019),dark,.002)
 gauges=[]
 for i in range(6):
  indicator=Shape("level"+str(i))
  indicator.box((-.0125+i*.005,.013,.081),(.0033,.009,.0012),teal if i>0 else orange,.0004)
  gauges.append(indicator)
 return [a,b,m,reticle]+gauges
save('compact',compact()+hands(True))
