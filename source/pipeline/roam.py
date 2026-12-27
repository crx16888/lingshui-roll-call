"""Bake a simplified 0.5 m terrain sampler for walking in the wider visual model.
Uses the same retained faces as overview.py. No GPS points or elevation data
are consumed independently of the model. Only one connected region is enabled.
"""
import ctypes,os,sys,re,zlib,json,math
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
W=Path(os.environ['W'])/'bake'
OUT=Path(__file__).resolve().parents[1]/'game'/'art'
SIZE=4096
S=2
CTR=SIZE//2
class Terrain:
 def __init__(self):
  self.ras=ctypes.CDLL(str(W/'raster.dylib')).rast
  self.ras.restype=None
  self.base=np.full((SIZE,SIZE),-5,'f')
  self.water=self.base.copy()
  self.obstacles=np.zeros((SIZE,SIZE),'B')
  self.decks=self.base.copy()
 def raster(self,a,field):
  if len(a)==0:return
  t=np.array(a,'f',order='C',copy=True)
  t[:,:,1]+=16
  self.ras(len(t),ctypes.c_void_p(t.ctypes.data),ctypes.c_void_p(field.ctypes.data),SIZE,SIZE,ctypes.c_float(S),ctypes.c_float(228.))
 def geometry(self,k,v,color):
  if k.startswith(('黄海','大连丘陵','校道 · 灯头','彩虹桥 · 南侧钢拱','彩虹桥 · 北侧钢拱','彩虹桥 · 风撑','彩虹桥 · 锚具')):return
  if k.startswith(('彩虹桥 · 主跨','彩虹桥 · 桥头','桥面')):self.raster(v,self.decks)
  water=color[:,3]==4
  if water.any():self.raster(v[water],self.water)
  if k.startswith(('街道灯杆','路灯','通行灯')):
   # Only poles affect ground clearance.
   return
  self.raster(v[~water],self.base)
 def plant(self,plants):
  for kind,items in plants.items():
   for bound,col in items:
    b=np.array(bound)
    u,v=np.round(((b[:3]+b[3:])*.5)[[0,2]]*S+CTR).astype(int)
    if u<3 or u>=SIZE-3 or v<3 or v>=SIZE-3:continue
    if kind=='bush':
     w,h=np.rint((b[3:]-b[:3])[[0,2]]*S*.46).astype(int)
     w=min(16,w);h=min(16,h)
     self.obstacles[max(0,v-h):v+h+1,max(0,u-w):u+w+1]=1
    else:
     self.obstacles[v,u]=1
 def cache(self):
  np.savez(W/'walkraw.npz',base=self.base,water=self.water,obs=self.obstacles,deck=self.decks)
def finish():
 data=np.load(W/'walkraw.npz')
 ground=data['base']-16.
 water=data['water']-16.
 obs=data['obs']
 decks=data['deck']-16.
 y,x=np.ogrid[-CTR:CTR,-CTR:CTR]
 x=x*.5;y=y*.5
 # Arch bracing and the lamp mesh should not be ceilings on the walking surface.
 deck=decks>-.5
 ground[deck]=decks[deck]
 bad=(water>ground-.12)|(obs!=0)|(ground<-11.)|(ground>92.)
 # Clip the generic bounding cityscape to the approximate neighborhood of campus.
 bad|=(x<-963.)|(x>924.)|(y>794.)|(y<-958.)
 bad|=(x<-768.)&(y>428.)|(x>820.)&(y<-640.)|(x>675.)&(y>702.)
 slope=nd.maximum_filter(ground,size=3)-nd.minimum_filter(ground,size=3)
 steep=(slope>.765)
 passable=~(bad|steep)
 seed=(CTR+2*280,CTR+2*262)
 labels,num=nd.label(passable)
 idx=labels[seed]
 if not idx:idx=np.bincount(labels[labels>0].ravel()).argmax()
 usable=labels==idx
 print('CONNECTED',round(float(usable.sum())/(S*S)), 'm2. groups',num,flush=True)
 # High bit set for impassable terrain. Remaining bits are height relative to -16m.
 wire=np.rint(np.clip((ground+16.)*128.,0,32760)).astype('<u2')|((~usable).astype('<u2')<<15)
 (OUT/'walk.lsc').write_bytes(zlib.compress(wire.tobytes(),6))
 # Legibility atlas for the game, in local model space.
 preview=np.zeros((SIZE,SIZE,3),'B')
 preview[:]=[16,31,43]
 preview[steep & ~bad]=[68,88,103]
 preview[usable]=[98,142,140]
 preview[(water>ground-.12)]=[37,82,123]
 preview[~usable & ~bad & ~steep]=[45,61,72]
 Image.fromarray(preview).resize((1280,1280),Image.Resampling.LANCZOS).save(W/'walk.png')
 # Validate all proposed starts on the same component.
 points=[(262,294),(271,377),(-54,-78),(422,532),(-697,-191),(-189,-192),(-101,124),(554,-468),(262,281)]
 for x,z in points:
  si,sj=CTR+2*x,CTR+2*z
  sub=usable[sj-192:sj+193,si-192:si+193]
  margin=nd.distance_transform_edt(sub)
  z2,x2=np.nonzero(margin>3.5)
  if not len(z2):print(x,z,'missing');continue
  k=np.argmin((x2-192)**2+(z2-192)**2)
  i,j=si+x2[k]-192,sj+z2[k]-192
  print((x,z),'nearest',((i-CTR)/S,(j-CTR)/S), 'y',round(float(ground[j,i]),2))
if __name__=='__main__':finish()
