"""Near-field trees derived from the source model's branch geometry and canopy samples.
Place instances in sparse bins so leaves load only around the viewer.
"""
import os, json, struct, zlib, math
import numpy as np
from pathlib import Path
from collections import defaultdict
W=Path(os.environ['W'])/'bake'
OUT=Path(__file__).resolve().parents[1]/'game'/'art'
db=json.load(open(W/'sky'/'index.json'))
rng=np.random.default_rng(8712341)
samples=[663,669,673,654,764,1838,217]
names={tuple(b):k for i,k,c,m,ma,d,b in db}
def make(i):
 row=next(z for z in db if z[0]==i)
 h=np.asarray(row[3]);a=np.load(W/'sky'/(str(i)+'.npz'))
 v=a['pos']@h[:3,:3].T+h[:3,3];tri=a['tri'];mi=a['mat']
 v=(v-v.min(0))/(v.max(0)-v.min(0))
 v[:,0::2]-=.5
 bark=np.array([('树皮' in k or k=='bark') for k in row[4]])[mi]
 brush=i==217
 stems=v[tri[bark]]
 ratio=.028 if i!=1838 else .04
 s=np.round(stems/ratio)
 ok=(s[:,0]!=s[:,1]).any(-1)&(s[:,0]!=s[:,2]).any(-1)&(s[:,1]!=s[:,2]).any(-1)
 area=np.linalg.norm(np.cross(stems[:,1]-stems[:,0],stems[:,2]-stems[:,0]),axis=-1)
 cap=190 if brush else 1330
 ok|=area>.00082
 stems=stems[np.argsort(area*ok)[-cap:]]
 count=89 if brush else (531 if i in (654,764) else 728 if i!=1838 else 923)
 src=np.flatnonzero(~bark)
 if brush:src=np.flatnonzero(mi>1)
 sel=rng.choice(src,count)
 center=v[tri[sel,0]]
 yaw=rng.uniform(-np.pi,np.pi,count)
 slope=rng.uniform(-.9,.9,count)
 ca,sa=np.cos(yaw),np.sin(yaw)
 xdir=np.stack([ca,ca*0.,sa],1)
 ydir=np.stack([-sa*slope,np.sqrt(1.-slope*slope),ca*slope],1)
 scale=rng.uniform(.75,1.24,(count,1))
 size=(.427 if brush else .217 if i==654 else .19 if i==764 else .143 if i==1838 else .199)
 half=xdir*size*scale*.5
 rise=ydir*size*scale*(.43 if i in [654,764] else .65 if i==1838 else .54)
 p=np.stack([center-half-rise,center+half-rise,center+half+rise,center-half+rise],1)
 t=np.array([[0,1,2],[2,3,0]])
 on=p[:,t].reshape(-1,3,3)
 uv=np.tile(np.array([[0,1],[1,1],[1,0],[0,0]])[t],(count,1,1))
 pos=np.concatenate([stems,on],axis=0)
 uvall=np.concatenate([np.full((len(stems),3,2),-1.),uv],axis=0)
 tint=np.repeat(rng.random(count),2)
 data=np.repeat(np.r_[rng.uniform(.8,1.,len(stems)),tint],3)
 print('Template',i,len(pos),len(stems))
 return pos[:,::-1].astype('<f4').tobytes()+uvall[:,::-1].astype('<f4').tobytes()+np.rint(data*255).astype('B').tobytes(),len(pos)*3
def output():
 records=json.load(open(W/'grove.json'))
 groups=defaultdict(list)
 for mode,b,hue in records:
  k=names[tuple(b)]
  family=6 if mode=='bush' else 5 if k.startswith('垂柳') else 4 if k.startswith('桧柏') else 3 if mode=='pine' else 2 if k.startswith('银杏') else 1 if k.startswith('悬铃') else 0
  lo,hi=np.array(b[:3]),np.array(b[3:])
  size=np.maximum(hi-lo,.12)
  loc=(lo+hi)*.5;loc[1]=lo[1]
  a=rng.uniform(-np.pi,np.pi)
  if family==6:a=0.
  rgb=(np.array(hue)/255)**2
  if family==2:rgb=rgb*np.array([1.42,1.48,1.31])
  groups[int(loc[0]//42),int(loc[2]//42),family].append([*loc,*size,*rgb,a])
 print(len(records),'trees',len(groups),'bins')
 with open(OUT/'groves.lsc','wb') as f:
  f.write(struct.pack('<I',len(samples)))
  for i in samples:
   b,n=make(i)
   f.write(struct.pack('<II',n,len(b)));f.write(b)
  f.write(struct.pack('<I',len(groups)))
  for (*_,fam),items in groups.items():
   f.write(struct.pack('<II',fam,len(items)))
   f.write(np.asarray(items,dtype='<f4').tobytes())
if __name__=='__main__':output()
