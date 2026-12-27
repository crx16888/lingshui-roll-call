import os,sys,json,math,struct,collections,re,ctypes,pathlib
import numpy as np
from scipy import ndimage as nd
from PIL import Image, ImageDraw
from functools import lru_cache
W=pathlib.Path(os.environ['W'])/'bake'
OUT=pathlib.Path(__file__).resolve().parents[1]/'game'/'art'
R=W/('sky' if os.environ.get('LS_BRIDGE') else 'raw')
db=json.load(open(R/'index.json'))
mt=json.load(open(R/'mat.json'))
random=np.random.default_rng(2101)
def unit(x):return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-8)
@lru_cache(None)
def fetch(i):
 with np.load(R/(str(i)+'.npz')) as f:return f['pos'],f['tri'],f['mat']
def linear(c):return np.array(c,dtype='f')
def material(name):
 rgb,d=mt.get(name,([.33,.33,.33],{}))
 # Extra byte as a physical material code, not transparency.
 kind=1
 rgb=np.array(rgb)
 if name.startswith(('老楼玻璃','伯川窗','入夜','车窗','glass','mossglass','carwindow','迎宾玻璃')):
  kind=2;rgb=rgb*.18+[.027,.046,.075]
  if name.startswith('入夜') and re.search(r'入夜 [0134]',name):kind=4;rgb=np.array([1,.54,.24])*(.45+(.18*int(name[3]) if name[3].isdigit() else .28))
  if name in ('伯川窗6','伯川窗2'):kind=4;rgb=np.array([.37,.50,.57])
 elif name in ('乳白灯球','校道 · 灯芯','肉桂灯','书阶 · 磨砂球','downlight'):
  kind=5;rgb=linear([1,.57,.24])
 elif name.startswith(('伯川灯','伯川阅览灯')):kind=4;rgb=rgb*[.72,.59,.49]
 elif re.search('草|soil|grass|turf|苔|地被|绿地|树皮|叶|草甸|olive|bark|garden|植土',name):kind=3
 elif re.search('沥青|asphalt|tar|车道',name): kind=6
 elif re.search('inox|钢管|银框|金属|alum|pewter|铝|铁|金线|zinc|灯杆|银边|亮条',name):kind=7
 elif re.search('背砖|立砖',name):kind=8
 return np.r_[rgb,kind]
prj=ctypes.CDLL(str(W/'raster.dylib')).projection;prj.restype=None
panels=np.zeros((4,384,2048,4),'f')
def reflect(t,c):
 if not len(t):return
 a=np.ascontiguousarray(t,'f')
 lum=np.where(c[:,3]==5,3,np.where(c[:,3]==4,1.1,np.where(c[:,3]==2,.09,.15)))
 shade=np.minimum(1.,np.sqrt(np.maximum(0,c[:,:3]*lum[:,None])))
 shade[c[:,3]==5]=[1.,.91,.62]
 b=np.ascontiguousarray(shade,'f')
 for side,panel in enumerate(panels):
  prj(len(a),ctypes.c_void_p(a.ctypes.data),ctypes.c_void_p(b.ctypes.data),ctypes.c_void_p(panel.ctypes.data),2048,384,ctypes.c_float(10.),side)
scale=12; nx=128*scale;nz=192*scale
height=np.full((nz,nx),-2,'f');shadow=height.copy()
def raster(t,field=height,cap=3.65):
 if not len(t):return
 a=np.ascontiguousarray(t,'f').copy()
 ras(len(a),ctypes.c_void_p(a.ctypes.data),ctypes.c_void_p(field.ctypes.data),nx,nz,ctypes.c_float(scale),ctypes.c_float(cap))
ras=ctypes.CDLL(str(W/'raster.dylib')).rast;ras.restype=None
data=collections.defaultdict(list);counts=collections.Counter()
def add(world,colors,mode=0,normals=None,uv=None):
 if not len(world):return
 if normals is None:normals=unit(np.cross(world[:,1]-world[:,0],world[:,2]-world[:,0]))
 if normals.ndim==2:normals=np.repeat(normals[:,None,:],3,axis=1)
 if colors.ndim==2:colors=np.repeat(colors[:,None,:],3,axis=1)
 if uv is None:uv=np.zeros((len(world),3,2),'f')
 cells=np.floor(world.mean(1)[:,[0,2]]/[34,34]).astype('i').clip(-6,5)
 if mode==2:cells[:]=0
 codes=cells[:,0]*16+cells[:,1]
 for c in np.unique(codes):
  mask=codes==c
  k=(mode,int(c))
  data[k].append((world[mask].astype('f'),normals[mask].astype('f'),colors[mask].astype('f'),uv[mask].astype('f')))
def cards(pos,size,col,branch=True):
 # leaf bunches fitted to the original canopy samples
 n=len(pos)
 if n==0:return
 angles=random.uniform(0,6.283,n)
 ct=np.cos(angles);st=np.sin(angles)
 axes=np.stack([ct,ct*0,st],1); tilt=random.uniform(-.8,.8,n)
 if not branch:tilt*=.35
 up=np.stack([st*tilt,np.sqrt(1-tilt*tilt),-ct*tilt],1)
 half=np.asarray(size).reshape(-1,1)*.5
 a=axes*half;b=up*half
 verts=np.stack([pos-a-b,pos+a-b,pos+a+b,pos-a+b],1)
 tri=np.array([[0,1,2],[2,3,0]])
 normals=unit(np.cross(a,b));normals[:,1]=abs(normals[:,1])+.32
 normals=unit(normals)
 uv=np.tile(np.array([[0,1],[1,1],[1,0],[0,0]])[tri],(n,1,1))
 add(verts[:,tri].reshape(-1,3,3),np.repeat(col,2,0),1,np.repeat(normals,2,axis=0),uv)
def orb(pos,r,col,nring=4,nseg=7):
 t=np.linspace(0,np.pi,nring+1);phi=np.arange(nseg)*np.pi*2/nseg
 a,p=np.meshgrid(t,phi,indexing='ij')
 q=np.stack([np.sin(a)*np.cos(p),np.cos(a),np.sin(a)*np.sin(p)],2).reshape(-1,3)
 ids=np.arange(nring*nseg)
 j=(ids+1)%nseg+ids//nseg*nseg
 tri=np.vstack([np.stack([ids,j,ids+nseg],1),np.stack([j,j+nseg,ids+nseg],1)])
 xyz=q*random.uniform(.86,1.06,(len(q),1))*r+pos
 add(xyz[tri],np.tile(col,(len(tri),1)),0,q[tri])
def plants(k,c,b,world,tri,ma,mi,d):
 lo=np.array(b[:3]);hi=np.array(b[3:]);size=hi-lo
 isflower=k.startswith(('中国石竹','蓝花','一串红','玉簪'))
 ishedge=k.startswith(('嫩绿篱','常青篱','修剪灌木'))
 if d>135 and hi[1]<3:return
 if isflower or ishedge:
  if lo[1]>2:return
  diag=np.max(size);mean=(lo+hi)*.5
  if ishedge:
   orb(mean,size*.45,[.033,.086,.022,3],3,6)
   if d>86:return
   count=24 if diag>1.45 else 10
   vec=unit(random.normal(size=(count,3)));vec[:,1]=np.maximum(vec[:,1],-.2)
   pos=mean+vec*size*.415
   base=[.075,.158,.038] if '常青' not in k else [.032,.095,.037]
   cs=random.uniform(.52,1.35,(count,1))*np.array(base)
   cards(pos,diag*.47,np.c_[cs,np.full(count,3)])
  else:
   if d>88:return
   color=[.68,.10,.055] if k.startswith('一串红') else [.41,.028,.14] if k.startswith('中国') else [.17,.09,.44] if k.startswith('蓝') else [.06,.19,.053]
   cards(mean[None]+np.array([[0,.055,0],[.05,.02,0],[0,-.061,0]]),diag*.87,np.array([[*color,3],[*np.multiply(color,.75),3],[.046,.125,.024,3]]))
  return
 if k.startswith('造型桧柏') and '活枝' in k:
  add(world[tri],np.tile([.06,.035,.02,3],(len(tri),1)));return
 leaf=np.array([('冠叶' in s or '冠底' in s or '球冠' in s or '叶片' in s) for s in ma])[mi]
 bark=~leaf
 if not leaf.any():return
 if d<105 and bark.any():
  # Voxel-cluster the trunk, preserve main forks.
  ind=tri[bark]; p=world[ind]
  q=np.round(p/(.108 if d<76 else .19))
  ok=(q[:,0]!=q[:,1]).any(-1)&(q[:,0]!=q[:,2]).any(-1)&(q[:,1]!=q[:,2]).any(-1)
  v=p[ok]
  if len(v):
   cc=np.array([material(s) for s in ma])[mi[bark][ok]];cc[:,3]=3
   add(v,cc)
   raster(v)
 if d>=105:
  bottom=np.array([(lo[0]+hi[0])*.5,lo[1],(lo[2]+hi[2])*.5])
  orb(bottom+[0,size[1]*.31,0],[.19,size[1]*.355,.19],[.05,.03,.019,3],3,5)
 nleaf=int(min(750,max(48,(max(size)*2.2)**1.52))*(1 if d<76 else .56 if d<105 else .28))
 sample=random.choice(np.flatnonzero(leaf),size=nleaf)
 pos=world[tri[sample,0]]
 tint=np.array([mt[s][0] for s in ma])[mi[sample]]
 tint*=.88*(.63+.53*(pos[:,1:2]-lo[1])/max(size[1],.1))
 tint=tint.clip(.014,.58)
 cards(pos,random.uniform(.72,1.36,(nleaf,1))*max(size)*(.176 if d<76 else .23 if d<105 else .32),np.c_[tint,np.full(nleaf,3)])
 lights.extend([])
 if d<102:
  shadows.append(((lo+hi)[[0,2]]*.5,size[[0,2]]*.44))
  if hi[1]-lo[1]>3.3:
   base=world[world[:,1]<=world[:,1].min()+.18]
   if len(base):trunks.append((base[:,[0,2]].mean(axis=0),.22))
def point_lights(world,idx):
 pts=world[idx].mean(1)
 if not len(pts):return
 loc=np.round(pts/1.8)
 for k in np.unique(loc,axis=0):
  subset=pts[(loc==k).all(1)]
  lights.append(subset.mean(0))
lights=[];shadows=[];trunks=[]
def splat(arr,center,radius,intens):
 x,z=np.round(center*scale+[nx/2,nz/2]).astype(int)
 rx,rz=np.maximum((np.array(radius)*scale).astype(int),1)
 x0=max(0,x-rx);x1=min(nx,x+rx+1);z0=max(0,z-rz);z1=min(nz,z+rz+1)
 if x0>=x1 or z0>=z1:return
 j,i=np.mgrid[z0:z1,x0:x1];w=np.maximum(1-((j-z)/rz)**2-((i-x)/rx)**2,0)
 arr[z0:z1,x0:x1]+=w*w*intens
def write_mesh(name):
 # Godot clockwise fronts, array packing on disk.
 with open(OUT/(name+'.lsc'),'wb') as f:
  f.write(struct.pack('<i',len(data)))
  for (mode,c),lst in sorted(data.items()):
   verts,norm,col,uv=[np.concatenate(it,axis=0) for it in zip(*lst)]
   import zlib,io
   outer=f;f=io.BytesIO()
   f.write(struct.pack('<ii',mode,len(verts)*3))
   f.write(verts[:,::-1].astype('<f4').tobytes())
   f.write(norm[:,::-1].astype('<f4').tobytes())
   col[:,:,:3]=np.sqrt(np.clip(col[:,:,:3],0,1))*255
   f.write(np.round(col[:,::-1]).clip(0,255).astype('B').tobytes())
   if mode==1:f.write(uv[:,::-1].astype('<f4').tobytes())
   packed=zlib.compress(f.getvalue(),4)
   f=outer
   f.write(struct.pack('<ii',len(packed),len(verts)*3*(36 if mode==1 else 28)+8));f.write(packed)
 print("Done",flush=True)

def branch(k,b,v,tri,ma,mi,dist):
 lo=v.min(0);hi=v.max(0)
 size=hi-lo
 height_tree=hi[1]-lo[1]
 if height_tree<1.1 or height_tree>24:return
 end=lo+size*.5
 base=v[v[:,1]<=lo[1]+.08].mean(0)
 # Coarse bark forks and leaf clusters follow each upstream tree instance.
 bark=np.array(['树皮' in s or s=='bark' or '皮 ·' in s for s in ma])[mi]
 if dist<102. and bark.any():
  q=v[tri[bark]]
  r=np.round(q/(.14 if dist<65 else .221))
  ok=(r[:,0]!=r[:,1]).any(-1)&(r[:,0]!=r[:,2]).any(-1)&(r[:,1]!=r[:,2]).any(-1)
  add(q[ok],np.tile([.078,.036,.018,3],(ok.sum(),1)))
 else:
  orb([base[0],base[1]+size[1]*.285,base[2]],[.17,size[1]*.31,.17],[.08,.045,.022,3],4,5)
 leaves=np.flatnonzero(~bark)
 if not len(leaves):return
 sel=random.choice(leaves,size=int(min(740,(max(size)*2.3)**1.52)*(1.18 if dist<61 else .88 if dist<102 else .56)))
 points=v[tri[sel,0]]
 if k.startswith('银杏'):tint=np.array([.92,.48,.027])
 elif k.startswith(('元宝枫','红枫')):tint=np.array([.64,.101,.025]) if random.random()>.24 else np.array([.185,.261,.039])
 elif k.startswith(('水杉','雪松','黑松')):tint=np.array([.041,.116,.057])
 else:tint=np.array([.118,.205,.047])
 colors=np.clip(tint*random.uniform(.63,1.25,(len(sel),1))*(.63+.52*(points[:,1:2]-lo[1])/size[1]),.011,1.)
 cards(points,random.uniform(.81,1.29,(len(sel),1))*max(size)*(.175 if dist<72 else .214 if dist<110 else .29),np.c_[colors,np.full(len(sel),3)])
 if dist<89:shadows.append((base[[0,2]],size[[0,2]]*.38))
