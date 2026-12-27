"""Small, weathered campus props. The only upstream prop here is a campus bicycle."""
from sculpt import *
import os,json
from scipy.spatial import ConvexHull
random.seed(793)
asphalt='161f26';iron='424e5b:1';alloy='8796a1:1';charcoal='212831:4';rim='3a4752:4'
linen='ab9472:4';worn='695144:4';olive='3a5653:4';leather='553421:4';fabric='465b6d:4';rust='b34532:4';ivory='e6dec4:4'
def cycle():
 R=Path(os.environ['W'])/'bake/sky'
 db=json.load(open(R/'index.json'));mats=json.load(open(R/'mat.json'))
 part=next(q for q in db if q[1]=='自行车 · 01')
 f=np.load(R/(str(part[0])+'.npz'))
 v=f['pos'][:,[0,2,1]];v[:,2]*=-1;v=v[f['tri']]
 c=np.array([np.r_[np.sqrt(np.asarray(mats[q][0]))*255,1 if q in ['cyclealloy','cycleiron']else 0] for q in part[4]])[f['mat']]
 tri=v.mean(1);orig=np.array([.562,.336,0.])
 off=tri-orig
 # Spokes and tire swivel around their measured front axle.
 mask=((f['mat']==0)|((np.abs(tri[:,2])<.036)&(f['mat']==1))) & (np.linalg.norm(off,axis=1)<.347)&(tri[:,0]>.20)
 frame=Shape('bicycle');wheel=Shape('wheel')
 frame.raw(v[~mask],c[~mask]);wheel.raw(v[mask]-orig,c[mask])
 for s in [-1,1]:
  wheel.box([0,.258,s*.017],[.071,.023,.01],'e68333:1',.003)
 frame.ball((-.491,.74,-.028),(.041,.026,.021),'ff4e2c:2',8,5)
 frame.box([-.793,.707,.011],[.061,.024,.093],asphalt,.004)
 save("campus_cycle",[frame,wheel])
cycle()
def pack():
 g=Shape('pack')
 g.lathe([(.0,.136,.088),(.043,.16,.119),(.183,.178,.124),(.254,.156,.118),(.32,.169,.124),(.365,.17,.117),(.415,.143,.106),(.45,.096,.067),(.469,.041,.036)],fabric,shape=.64,n=17,jitter=.054)
 g.lathe([(.0,.141,.099),(.012,.149,.112),(.065,.17,.12),(.074,.17,.123)],worn,shape=.78,n=16)
 g.lathe([(.074,.125,.016,0,.112),(.108,.137,.033,0,.115),(.164,.135,.044,0,.115),(.211,.136,.031,0,.115),(.229,.119,.025,0,.115)],olive,n=13,shape=.66,jitter=.045)
 g.box([-.022,.173,-.155],[.076,.039,.011],linen,.004)
 for j in range(3):
  g.box([-.04+j*.014,.169,-.162],[.008,.013+j*.004,.004],leather)
 for h in [-1,1]:
  g.line([[h*.066,.415,.04],[h*.079,.487,.023],[0,.49,.021]],[.015,.011,.013],worn,6)
  g.line([[h*.09,.376,.072],[h*.129,.32,.164],[h*.186,.131,.17],[h*.123,.04,.016]],[.029,.028,.033,.017],rim,8)
  g.line([[h*.156,.044,-.05],[h*.16,.239,-.079],[h*.15,.378,-.051],[h*.093,.449,-.014],[0,.457,.0]],[.006,.005,.005,.005,.006],charcoal,6)
  g.box((.156*h,.257,-.041),(.035,.02,.027),iron,.005)
  g.line([[h*.037,.442,-.05],[h*.082,.393,-.099],[h*.095,.325,-.121],[h*.091,.206,-.147]],[.017,.014,.014,.012],leather,8)
  g.box([h*.091,.255,-.142],[.042,.031,.022],alloy,.005)
  g.box([h*.091,.256,-.151],[.029,.019,.01],charcoal,.003)
 g.box([.0,.326,-.124],[.059,.049,.012],worn,.002,(0,0,45))
 g.box([.0,.32,-.134],[.025,.009,.008],linen)
 g.line([[-.14,.08,.04],[-.237,.04,.083],[-.296,.01,.169],[-.441,.015,.108]],[.025,.014,.012,.011],rim,6)
 g.tube((.173,.036,.013),(.178,.198,.012),.046,'50787c:1',n=10)
 g.tube((.178,.18,.012),(.178,.223,.012),.037,alloy,n=10)
 g.tube((.178,.218,.012),(.18,.249,.012),.029,charcoal,n=10)
 save('bookbag',[g])
pack()
def canopy():
 # Open umbrella cast aside, with curved gores and exposed ribs.
 g=Shape("umbrella")
 def rt(a,r,height):
  return np.array([math.cos(a)*r,height,math.sin(a)*r])
 for j in range(8):
  a=j*pi/4;verts=[]
  for k in range(4):
   phi=a+k*pi/16;arc=[]
   for n in range(5):
    r=.002+n*.154
    rad=r*(1.-.041*sin(k*pi/4)*n/4)
    arc.append(rt(phi,rad,-.59*r*r-.016*(n/4)*sin(k*pi/4)))
   if k==0:g.line(arc,[.007,.006,.005,.004,.003],alloy,6)
   verts.append(arc)
  verts.append([rt(a+pi/4,.002+n*.154,-.59*(.002+n*.154)**2) for n in range(5)])
  v=np.array(verts).reshape(-1,3);ind=np.array([i*5+k for i in range(4)for k in range(4)])
  tri=np.vstack([np.stack([ind,ind+1,ind+5],1),np.stack([ind+5,ind+1,ind+6],1)])
  g.raw(v[tri],tint(rust,.88+j%2*.24))
  for k in range(4):
   g.tube(verts[k][4],verts[k+1][4],.004,worn,n=5)
  g.tube([0,-.336,0],verts[0][2],.0037,iron,n=5)
 g.tube((0,.053,0),(0,-.711,0),.008,alloy)
 g.line([[0,-.648,0],[0,-.731,0],[.015,-.762,0],[.049,-.777,0],[.08,-.761,0],[.084,-.73,0]],[.016,.017,.016,.016,.018,.016],leather)
 # Rest almost on its side, with the handle touching the ground.
 obj=Shape('shade')
 obj.insert(g,[.0,.537,0.],(114,0,0))
 v,_,_=obj.arrays()
 lo=obj.arrays()[0][:,:,1].min()
 for v,n,c in obj.batch:v[:,:,1]-=lo
 save('umbrella',[obj])
canopy()
def debris():
 g=Shape('notes')
 for j in range(8):
  s=Shape()
  w=.105;d=.144
  points=[]
  for z in [-d,0,d]:
   for x in [-w,0,w]:points.append([x,random.uniform(0,.008)+.008*(abs(x)/w)**2,z])
  for a in [0,1,3,4]:s.raw(np.array(points)[[a,a+3,a+1,a+1,a+3,a+4]],tint(ivory,random.uniform(.66,1.03)))
  for n in range(6):
   s.box([random.uniform(-.02,.02),.011,.102-n*.032],[random.uniform(.072,.144),.0012,.006 if n>0 else .011],worn)
  g.insert(s,[random.uniform(-.72,.78),.003+j*.0006,random.uniform(-1.1,1.)],(0,random.random()*360,0))
 g.box([.176,.021,.108],[.215,.036,.308],olive,.005,(0,61,0))
 g.box([.176,.024,.11],[.208,.031,.297],ivory,.005,(0,61,0))
 g.box([.171,.041,.104],[.22,.009,.316],olive,.004,(0,61,0))
 g.box([.171,.049,.104],[.12,.007,.059],linen,.001,(0,61,0))
 save('papers',[g])
debris()
def bicycle_rack():
 g=Shape("rack")
 for j in range(7):
  x=-1.08+j*.36
  g.line([[x,.01,-.22],[x,.33,-.16],[x,.45,-.09],[x,.48,.0],[x,.45,.09],[x,.33,.16],[x,.01,.22]],[.015]*7,'666d67:1')
 for h in [-1,1]:g.tube([-1.22,.025,.21*h],[1.22,.025,.21*h],.025,iron,n=8)
 save('rack',[g])
bicycle_rack()
def drift():
 g=Shape('leaf')
 for j in range(5):
  def p(k):
   return [math.sin(k*.34-.82)*.074,.003+.007*math.cos(k*2),math.cos(k*.34-.82)*.07-.034]
  g.raw([[.0,.005,-.028],p(j),p(j+1)],tint("ce8a2a:4",.95+j*.018))
 g.tube((0,.007,-.014),(0,.002,-.081),.0019,worn,.0007,4)
 save('ginkgo',[g])
drift()
