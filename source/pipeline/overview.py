"""Build a separate, compressed skyline from the broader campus model.
The same retained surfaces are sampled separately for walking and survival.
"""
from marks import has_mark
import os,sys,json,math,struct,collections,re,ctypes,zlib,io
from pathlib import Path
from functools import lru_cache
import numpy as np
from PIL import Image
import roam
foot=roam.Terrain()
from scipy import ndimage as nd
W=Path(os.environ['W'])/'bake'
R=W/'sky'
OUT=Path(__file__).resolve().parents[1]/'game'/'art'
db=json.load(open(R/'index.json'))
mats=json.load(open(R/'mat.json'))
rng=np.random.default_rng(827491)
def unit(x):return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-8)
@lru_cache(54)
def fetch(i):
 with np.load(R/(str(i)+'.npz')) as f:return f['pos'],f['tri'],f['mat']
@lru_cache(None)
def material(name):
 rgb=np.array(mats.get(name,([.37,.4,.42],{}))[0])
 k=0
 if re.search('玻璃|伯川窗|入夜|车窗|skyPane|glass|glazing|mossglass|carwindow|迎宾玻璃|窗景|窗玻璃|窗面|窗幕|窗扇|pane[0-9]',name,re.I):
  k=1;rgb=rgb*.44+[.029,.058,.084]
 elif re.search('^(water|水面)$|池 · 水面|水纹|湖水|河面',name,re.I):k=4;rgb=np.array([.022,.157,.17])
 elif re.search('绿化|绿茵|草|soil|grass|turf|苔|地被|绿地|叶|草甸|olive|bark|garden|植土|灌木|forest|land[0-9]',name,re.I):k=3
 elif re.search('沥青|asphalt|tar|车道|pave|brick|砂浆|明沟|灰浆|铺地|路面',name,re.I):k=2
 elif re.search('钢管|铝|银边|钢板|pewter|silver|steel|metal|bronze',name,re.I):k=5
 return np.r_[np.sqrt(np.clip(rgb,0,1))*255,k]
def cmat(col,k=3):return np.r_[np.sqrt(np.clip(col,0,1))*255.,k]
groups=collections.defaultdict(list)
stat=collections.Counter()
ras=ctypes.CDLL(str(W/'raster.dylib')).rast;ras.restype=None
grid=4608;scale=2.
heights=np.full((grid,grid),-5,'f')
shadows=heights.copy()
def raster(v,field,direct=False):
 if len(v)==0:return
 x=np.array(v,'f',order='C',copy=True)
 x[:,:,1]+=14.
 if direct:
  x[:,:,0]+=x[:,:,1]*1.08
  x[:,:,2]-=x[:,:,1]*.73
 ras(len(v),ctypes.c_void_p(x.ctypes.data),ctypes.c_void_p(field.ctypes.data),grid,grid,ctypes.c_float(scale),ctypes.c_float(170.))
def push(v,col,name,dist=None,norm=None,cast=True,floor=True):
 if len(v)==0:return
 if col.ndim==1:col=np.repeat(col[None],len(v),0)
 v=v.astype('f',copy=False)
 cr=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])
 if norm is None:norm=unit(cr)
 if dist is None:
  size=np.linalg.norm(cr,axis=1)
  dist=np.select([size>.89,size>.08],[0,1],default=2)
 if np.ndim(dist)==0:dist=np.full(len(v),dist,dtype=int)
 if cast:raster(v,shadows,True)
 if floor:raster(v,heights)
 stat[name]+=len(v)
 cells=(np.floor(v.mean(1)[:,[0,2]]/175.)+10).astype('i').clip(0,19)
 code=dist*400+cells[:,0]*20+cells[:,1]
 colors=np.round(col).clip(0,255).astype('B')
 norma=np.round(127+127*norm).clip(0,255).astype('B')
 for key in np.unique(code):
  sub=key==code
  groups[int(key)].append((v[sub],colors[sub],norma[sub]))
def ringmesh(rings,segments):
 p=[];tri=[]
 for j,(rad,height) in enumerate(rings):
  for i in range(segments):
   theta=i*2*np.pi/segments+j*.36
   p.append([math.cos(theta)*rad,height,math.sin(theta)*rad])
   if j>0:
    u=(j-1)*segments+i;v=(j-1)*segments+(i+1)%segments
    tri.extend([(u,u+segments,v),(v,u+segments,v+segments)])
 return np.array(p,'f'),np.array(tri,'i')
def lump(ctr,scale,base,seg,shape,detail,jitter=.11):
 if len(ctr)==0:return
 size=len(ctr)
 v,t=ringmesh(shape,seg)
 pos=v[None]*scale[:,None,:]
 pos[:,:,0::2]*=rng.uniform(1-jitter,1+jitter,pos[:,:,0::2].shape)
 pos[:,:,1]+=rng.normal(0,.035,(len(pos),len(v)))*scale[:,1:2]
 pos+=ctr[:,None,:]
 tri=pos[:,t].reshape(-1,3,3)
 colors=np.repeat(base,len(t),0)
 colors[:,3]=7 if len(shape)==2 else 6
 colors[:,:3]*=rng.uniform(.917,1.067,(len(tri),1))
 push(tri,colors,'trees',detail)
def forest(plants):
 for key,items in plants.items():
  b=np.array([t[0]for t in items]);color=np.array([t[1] for t in items])
  size=b[:,3:]-b[:,:3];center=(b[:,3:]+b[:,:3])*.5;center[:,1]=b[:,1]
  if key=='bush':
   # Capture trimmed hedge dimensions using a low-poly silhouette.
   vec=size*np.array([.47,1.,.47])
   lump(center,vec,color,5,[(.71,.01),(1.,.64),(.55,.965),(.02,1.)],2,.074)
   continue
  trunk=size*np.array([.024,.71,.024]);trunk[:,0::2]=np.minimum(.215,trunk[:,0::2])
  lump(center,trunk,np.tile(cmat([.12,.077,.045]),(len(center),1)),5,[(1.,0.),(.55,1.)],1,.09)
  vec=size*np.array([.432,1.,.432])
  if key=='pine':
   lump(center,vec,color,6,[(.12,.127),(.97,.257),(.74,.612),(.38,.877),(.02,1.)],0,.15)
   continue
  lump(center,vec,color,7,[(.09,.231),(.71,.399),(.99,.663),(.72,.947),(.025,1.)],0,.151)
  for n in range(3):
   offset=np.array([math.cos(n*2.4)*.64,.43+.073*n,math.sin(n*2.4)*.64])
   r=vec*np.array([.54,.4,.51])
   co=color.copy();co[:,:3]*=rng.uniform(.9,1.12,(len(co),1))
   lump(center+offset*vec,r,co,5,[(.11,0.),(.95,.42),(.74,.84),(.01,1.)],1,.19)
plants=collections.defaultdict(list)
excluded=collections.Counter()
# Omit tiny furniture, interior fit-out, hidden high frequency vegetation and insignia.
treeprefix=('悬铃木','桧柏','水杉','阔叶乔木','阔叶幼树','银杏 ','黑松','海棠','元宝枫','造型桧柏','雪松','紫薇','紫丁香','垂柳','白玉兰','紫玉兰','山樱','红枫','紫叶李','银杏秋色','玉兰花期')
bushprefix=('修剪灌木','常青篱','嫩绿篱','金边篱','园篱','红叶篱','低花境','造型灌木')
skip=re.compile('卵石|校徽|校名题字|字牌|铭牌|装饰字|书柜|窗帘|水鸟|自行车|玉簪|麦冬|鸢尾|石竹|红花|早熟禾|花朵|草花|草簇|门内|内装|片叶|灯头|看台座椅|池座|合影区 · 莎草|书脊|天花细木|吊灯|薄板百叶|手扶栏杆|室内|扶手椅|座椅|阶梯排椅|放映厅|排椅|看台椅|[0-9] 席|手推|脚轮|连翘|泥金 · 驳岸|喷头|卵砾|歌剧|小射灯|流苏|草皮细节')
n=0
for i,k,c,m,mt,d,b in db:
 if has_mark(k):continue
 n+=1
 if n%3000==0:print(n,sum(stat.values()),'triangles',flush=True)
 if not mt or d>1450:continue
 w,h,l=b[3]-b[0],b[4]-b[1],b[5]-b[2]
 width=max(w,l)
 plant=False
 if k.startswith(bushprefix) and width<17:
  if width>.58:
   col=[.096,.152,.039] if '常青' not in k else [.033,.094,.041]
   if '红叶' in k:col=[.22,.042,.031]
   plants['bush'].append((b,cmat(np.array(col)*rng.uniform(.81,1.19))))
  continue
 if width<31 and (k.startswith(treeprefix) or any('冠叶' in a or '球冠' in a or '树皮 ·' in a for a in mt)):
  if h<1.56:continue
  kind='pine' if k.startswith(('雪松','水杉','桧柏','黑松','造型桧柏')) else 'leaf'
  hue=[.024,.094,.052] if kind=='pine' else [.082,.168,.042]
  if '杏' in k:hue=[.535,.359,.035] if rng.random()<.6 else [.311,.302,.051]
  if '枫' in k or '紫叶' in k:hue=[.34,.076,.024] if rng.random()<.76 else [.18,.17,.027]
  if '紫薇' in k:hue=[.226,.178,.039]
  plants[kind].append((b,cmat(hue*rng.uniform(.74,1.29,size=3))))
  continue
 if k.startswith(('停靠','一串红','草坪 ·','地被 ·','银杏落叶','睡莲','荷塘','蒲公英','鸢尾花','蓝花','苇丛','黑天鹅','花带 ·','北坡 · 连翘','凌水 · 叶','玉兰大道 · 串蓝','花境','花簇','座位')) or skip.search(k) or ('[冷]' in c):continue
 if width<.51 and h<1.88:continue
 if width<2.5 and h<.87 and not k.startswith('街区'):continue
 if ('花' in c or '草' in c) and width<7 and h<1.2:continue
 v,tri,mi=fetch(i)
 if not len(tri):continue
 m=np.asarray(m,dtype='f');p=v@m[:3,:3].T+m[:3,3];world=p[tri]
 cr=np.cross(world[:,1]-world[:,0],world[:,2]-world[:,0])
 area=np.sqrt(np.maximum((cr*cr).sum(1),0.))
 mid=world.mean(1)
 x,y,z=mid.T
 mask=(area>.0175)&(y>-17.)&(y<255.)
 if '站牌' in k or '标志' in k:continue
 if c=='中心体育场' or k.startswith(('银杏路','彩虹桥','令希 · 门厅','伯川 · 南门')):
  mask=(area>.00014)&(y>-17.)&(y<230.)
 elif len(tri)>60000:mask&=(area>.153)
 elif len(tri)>8000:mask&=(area>.063)
 if '铺' in k or '石材' in c or '车道' in k:mask&=cr[:,1]>-.0006
 if k.startswith('大连丘陵'):
  mask&=(np.abs(x)<3650)&(np.abs(z)<3150)
 else:
  mask&=(np.abs(x)<1580)&(np.abs(z)<1570)
 dist=np.max(abs(mid[:,[0,2]]),axis=-1)
 mask&=((dist<965.)|(area>3.8))
 if not mask.any():continue
 col=np.array([material(a)for a in mt])[mi[mask]]
 sel=world[mask]
 if k.startswith('地貌') or k.startswith('大连丘陵'):col[:,3]=3
 if '灯' in k and len(sel)<10:continue
 foot.geometry(k,sel,col)
 push(sel,col,'terrain' if k.startswith(('地貌','大连丘陵','机动车路网','校园广场与石铺地','建筑散水')) else 'architecture')
print('Foliage',[(k,len(v)) for k,v in plants.items()],flush=True)
json.dump([[k,b,a[:3].tolist()] for k,vals in plants.items() for b,a in vals],open(W/'grove.json','w'))
import groves
groves.output()
foot.plant(plants)
foot.cache()
roam.finish()
forest(plants)
print('Total geometry',stat,len(groups),flush=True)
# Height samples for safe aerial flight. Sky lighting uses a static sun depth map.
height=heights-14.
peak=nd.maximum_filter(height,size=9)
safe=nd.gaussian_filter(nd.maximum_filter(peak[::8,::8],size=7),1.3)
safe=np.maximum(safe,peak.reshape(576,8,576,8).max((1,3)))
(OUT/'sky_floor.lsc').write_bytes(zlib.compress(np.clip(safe,0,250).astype('B').tobytes()))
shade=np.rint(np.clip(nd.maximum_filter(shadows,size=2),0,186)*280.).astype('uint16')
# Two 8-bit lanes avoid depth bands at low solar angles.
aa=nd.gaussian_filter((height[::4,::4]).clip(-10,100),3)
ao=nd.zoom((aa-height[::4,::4]).clip(0,2.5),4,order=1)
out_rgb=np.stack([(shade//256).astype('B'),(shade%256).astype('B'),np.uint8(ao*93)],axis=-1)
Image.fromarray(out_rgb).save(OUT/'sky_shadow.png',compress_level=4)
Image.fromarray(np.uint8((height.clip(-5,100)+5)*2.4)).resize((1152,1152)).save(W/'height-sky.png')
# Split by distance range for rendering and lossless vertex compression.
with open(OUT/'overview.lsc','wb') as f:
 f.write(struct.pack('<I',len(groups)))
 raw=0
 for code,lst in sorted(groups.items()):
  v,col,nrm=[np.concatenate(k,axis=0)for k in zip(*lst)]
  buf=io.BytesIO()
  buf.write(np.round(v[:,::-1]*128.).astype('<f4').__truediv__(128.).astype('<f4').tobytes())
  buf.write(np.repeat(col,3,0).tobytes())
  buf.write(np.repeat(np.column_stack([nrm,np.ones(len(v),'B')*255]),3,0).tobytes())
  packed=zlib.compress(buf.getvalue(),3)
  f.write(struct.pack('<III',code//400,len(packed),len(v)*3))
  f.write(packed)
  raw+=len(buf.getvalue())
 print('Size',raw/1e6,'MB, on disk',f.tell()/1e6,'MB',flush=True)
