"""Extract outdoor light centre groups from the campus mesh and bake their warm falloff."""
import os,json,re,math,zlib
from pathlib import Path
from scipy.spatial import cKDTree
from scipy.sparse.csgraph import connected_components
from PIL import Image
import numpy as np

W=Path(os.environ['W'])/'bake'
OUT=Path(__file__).resolve().parent.parent/'game'/'art'
R=W/'sky'
db=json.loads((R/'index.json').read_text())
sites=[]
def split(p,r):
 if len(p)==0:return
 tree=cKDTree(p)
 regions=tree.sparse_distance_matrix(tree,r,output_type='coo_matrix')
 count,labels=connected_components(regions,directed=False)
 for idx in range(count):
  q=p[labels==idx]
  d=q.max(0)-q.min(0)
  if d.max()<3.4:yield (q.min(0)+q.max(0))*.5

for i,k,c,m,mt,d,b in db:
 if not re.search('灯',k) or re.search('灯带|廊|室|礼堂|教室|阅览|灯槽',k):continue
 samples=[]
 for j,s in enumerate(mt):
  if re.search('^(lamp|tallglass0|sportwhite|cu_bowl)$|磨砂球|乳白灯|灯面|灯芯|灯泡|肉桂灯|大灯罩',s) or (s=='enamel' and (i in [960,1208,1467,1488,1837,1967])):samples.append(j)
 if not samples:continue
 with np.load(R/(str(i)+'.npz')) as f:
  matrix=np.array(m)
  data=f['pos'][np.unique(f['tri'][np.isin(f['mat'],samples)])]
  xyz=data@matrix[:3,:3].T+matrix[:3,3]
  xyz=np.unique(np.round(xyz,2),axis=0)
  if len(xyz)>3800:xyz=np.unique(np.round(xyz,1),axis=0)
  if len(xyz)>6200:xyz=xyz[::5]
  for v in split(xyz,1.27 if i!=1208 else .67):
   if max(abs(v[0]),abs(v[2]))>1000:continue
   sites.append(v)
   # Skip clusters overlapping the same fixture.
print('Lamp clusters',len(sites))
lanes=np.frombuffer(zlib.decompress((OUT/'walk.lsc').read_bytes()),'<u2').reshape(4096,4096)
lights=[]
out=np.zeros((2048,2048,3),'f')
for x,h,z in sites:
 if any(abs(x-v[0])<.78 and abs(z-v[2])<.78 and abs(h-v[1])<.88 for v in lights):continue
 i,j=int(x*2)+2048,int(z*2)+2048
 a=lanes[j-11:j+12,i-11:i+12]
 a=a[a<32768]
 if not len(a):continue
 y=np.median(a)*.0078125-16
 height=h-y
 if height<.92 or height>19.5:continue
 power=min(1,max(.3,height*.14))
 warm=1 if power<.8 or abs(z)<80. else .76
 lights.append([round(x,3),round(h,3),round(z,3),round(float(power),3),warm])
 w=max(4.,height*1.44)
 d=int(w*2+2)
 u,v=int(x)+1024,int(z)+1024
 if min(u,v)<d or max(u,v)>=2048-d:continue
 cols,rows=np.mgrid[v-d:v+d+1,u-d:u+d+1]
 dist=((cols-(z+1024)+.5)**2+(rows-(x+1024)+.5)**2)/w**2
 strength=np.exp(-dist*1.47)*.68*power
 tile=out[v-d:v+d+1,u-d:u+d+1]
 tile[:,:,0]+=strength*warm
 tile[:,:,1]+=strength*(1-warm)
 tile[:,:,2]+=np.exp(-dist*6.47)*.61*power
print('Lamps',len(lights),'near avenue',len([l for l in lights if -123<l[0]<-72 and 44<l[2]<176]))
Image.fromarray(np.uint8(out.clip(0,1)*255)).save(OUT/'lumen.png')
(OUT/'lanterns.json').write_text(json.dumps(lights,separators=(',',':'))+'\n')
