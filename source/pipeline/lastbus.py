"""Bake one compact next-step direction map per fictional relay in the campus level."""
import ctypes,os,zlib,math,json
from pathlib import Path
import numpy as np
from scipy import ndimage as nd
from PIL import Image,ImageDraw
W=Path(os.environ['W'])/'bake'
OUT=Path(__file__).resolve().parents[1]/'game'/'art'
n=4096
origin=2048
road=ctypes.CDLL(str(W/'street.dylib')).approach
pointer=lambda v:ctypes.c_void_p(v.ctypes.data)
field=np.frombuffer(zlib.decompress((OUT/'walk.lsc').read_bytes()),'<u2').reshape(n,n)
allowed=field<32768
assert not (allowed[:,[0,-1]].any() or allowed[[0,-1],:].any())
gap=nd.distance_transform_cdt(allowed)
penalty=np.take(np.array([0,85,37,19,9,4,2,1,0],np.uint8),np.minimum(8,gap))
checkpoints=[(-617,-226),(-189,-192),(-67.5,-71),(-101,124),(262,294),(263,516),(422,532)]
def cell(x,y):
 u,v=round(x*2+origin),round(y*2+origin)
 sub=gap[v-25:v+26,u-25:u+26]
 j,i=np.where(sub>=5)
 k=np.argmin((i-25)**2+(j-25)**2)
 return int(u+i[k]-25),int(v+j[k]-25)
points=[cell(*xy) for xy in checkpoints]
def coords(x,y):return ((x-origin)*.5,(y-origin)*.5)
def screen(p):return tuple(round((k-638)*.82) for k in p)
im=Image.fromarray(np.where(allowed[:,:,None],np.uint8([54,88,91]),np.uint8([13,25,37]))).crop((638,638,3028,3260)).resize((1960,2150))
draw=ImageDraw.Draw(im)
directions=[(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1),(0,-1),(1,-1)]
legs=[]
for leg,(end,prev) in enumerate(zip(points[1:],points)):
 data=np.full((n,n),255,'B')
 total=road(n,end[1]*n+end[0],pointer(field),pointer(penalty),pointer(data))
 print('flow',leg,coords(*end),total,flush=True)
 assert total==int(allowed.sum())
 x,y=prev
 points2=[]
 length=0.
 while (x,y)!=end and len(points2)<10000:
  points2.append((x,y))
  dx,dy=directions[data[y,x]]
  x+=dx;y+=dy
  length+=math.hypot(dx,dy)*.5
 assert (x,y)==end
 points2.append(end)
 heights=np.array([(int(field[y,x])-2048)/128. for x,y in points2])
 gaps=np.array([gap[y,x] for x,y in points2])
 print('length',round(length,1),'clearance',gaps.min()/2,'height range',heights.min(),heights.max(),'steps',np.abs(np.diff(heights)).max(),flush=True)
 draw.line([screen(p) for p in points2],fill=(250,151,69),width=5)
 draw.ellipse(tuple(v-9 for v in screen(prev))+tuple(v+9 for v in screen(prev)),fill=(140,255,231))
 (OUT/f'line{leg}.lsc').write_bytes(zlib.compress(data.tobytes(),7))
 legs.append(dict(start=coords(*prev),stop=coords(*end),length=round(length,1),route=[coords(*p) for p in points2[:-1:14]+[end]]))
draw.ellipse(tuple(v-9 for v in screen(end))+tuple(v+9 for v in screen(end)),fill=(140,255,231))
im.resize((955,1047),Image.Resampling.LANCZOS).save(W/'route.jpg',quality=95)
(OUT/'lastbus.json').write_text(json.dumps(legs,separators=(',',':')))
print('total',sum(x['length'] for x in legs))

