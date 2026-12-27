"""Small mesh tools for the original articulated characters, props and viewmodels."""
from pathlib import Path
import numpy as np, struct, zlib, math, random
from math import pi,cos,sin
from scipy.spatial.transform import Rotation
D=Path(__file__).resolve().parents[1]/'game/art'
def unit(a):return np.asarray(a)/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-10)
def c8(col):
 if isinstance(col,str):
  col,_,flag=col.partition(':')
  return np.array([int(col[i:i+2],16)for i in range(0,6,2)]+[int(flag or 0)])
 return np.array(col)
def tint(col,num):
 a=c8(col).astype(float);a[:3]*=num
 return np.clip(a,0,255)
def angles(rot):return Rotation.from_euler("xyz",rot,degrees=True).as_matrix()
def frame(normal):
 z=unit(normal)
 x=unit(np.cross([0,1,0] if abs(z[1])<.995 else [0,0,-1],z))
 return np.array([x,np.cross(z,x),z]).T
def ring(w,h,bevel):
 r=min(bevel,.99*w,.99*h)
 if r<=0:return [(w,h),(-w,h),(-w,-h),(w,-h)]
 return [(w,h-r),(w-r,h),(-w+r,h),(-w,h-r),(-w,-h+r),(-w+r,-h),(w-r,-h),(w,-h+r)]
class Shape:
 def __init__(self,name='shape'):
  self.name=name;self.batch=[]
 def raw(self,v,cols,norm=None):
  v=np.asarray(v,float)
  if v.ndim==2:v=v.reshape(-1,3,3)
  count=len(v)
  if norm is None:norm=unit(np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0]))
  if norm.ndim==2:norm=np.repeat(norm[:,None,:],3,1)
  if isinstance(cols,str) or np.ndim(cols)==1:cols=np.tile(c8(cols),(count,3,1))
  elif np.ndim(cols)==2:cols=np.repeat(np.array(cols)[:,None,:],3,1)
  self.batch.append((v,norm,cols))
 def lathe(self,sections,col,origin=(0,0,0),axis='y',rot=None,n=12,smooth=True,shape=1.,jitter=0,bevel=None):
  slices=[]
  for sec in sections:
   z,w,h,*rest=sec
   cx,cy=(rest+[0,0])[:2]
   if bevel is not None:
    points=ring(w,h,bevel)
   else:
    points=[(np.sign(cos(2*pi*i/n))*abs(cos(2*pi*i/n))**shape*w,np.sign(sin(2*pi*i/n))*abs(sin(2*pi*i/n))**shape*h)for i in range(n)]
   slices.append([[cx+x*random.uniform(1-jitter,1+jitter),cy+y*random.uniform(1-jitter,1+jitter),z]for x,y in points])
  v=np.asarray(slices);n=v.shape[1];L=len(v)
  tr=frame(dict(x=(1,0,0),y=(0,1,0),z=(0,0,1))[axis]) if isinstance(axis,str) else frame(axis)
  if rot is not None:tr=angles(rot)@tr
  v=v.reshape(-1,3)@tr.T+origin
  i=np.arange((L-1)*n);j=i//n*n+(i+1)%n
  ind=np.stack([np.stack([i,j,i+n],-1),np.stack([i+n,j,j+n],-1)],1).reshape(-1,3)
  co=c8(col) if isinstance(col,str) or np.ndim(col)==1 else np.array([c8(c)for c in col])
  if np.ndim(co)==2:co=np.repeat(co,n*2,axis=0)
  if smooth:
   q=v.reshape(L,n,3)
   around=np.roll(q,-1,axis=1)-np.roll(q,1,axis=1)
   along=np.gradient(q,axis=0)
   normals=unit(np.cross(around,along)).reshape(-1,3)
   self.raw(v[ind],co,normals[ind])
  else:self.raw(v[ind],co)
  a=np.arange(1,n-1)
  caps=np.stack([a*0,a+1,a],1)
  self.raw(v[caps],co if co.ndim==1 else co[0]);self.raw(v[caps[:,::-1]+(L-1)*n],co if co.ndim==1 else co[-1])
 def ball(self,center,r,col,n=10,rings=7,rot=None,jitter=0,shape=1):
  if np.isscalar(r):r=[r]*3
  self.lathe([(sin(a)*r[1],cos(a)*r[0],cos(a)*r[2])for a in np.linspace(-1.51,1.51,rings)],col,center,rot=rot,n=n,shape=shape,jitter=jitter)
 def box(self,center,size,col,b=.0,rot=None,axis='z'):
  a,h,d=np.array(size)*.5
  if axis=='x':a,d=d,a
  elif axis=='y':h,d=d,h
  b=min(b,a*.87,h*.87,d*.87)
  rings=[(-d,a,h),(d,a,h)] if b<=.000001 else [(-d,a-b,h-b),(-d+b,a,h),(d-b,a,h),(d,a-b,h-b)]
  self.lathe(rings,col,center,rot=rot,smooth=False,axis=axis,bevel=b)
 def tube(self,a,b,r,col,r2=None,n=9,flat=False):
  axis=np.asarray(b)-a
  length=np.linalg.norm(axis)
  r2=r if r2 is None else r2
  self.lathe([(0,r,r),(length,r2,r2)],col,a,axis,n=n,smooth=not flat)
 def line(self,points,r,col,n=8,flat=False):
  for i,(a,b) in enumerate(zip(points,points[1:])):
   self.tube(a,b,r[i],col,r[i+1],n,flat)
 def arrays(self):
  return [np.concatenate(x) for x in zip(*self.batch)]
 def insert(self,other,pos=(0,0,0),rot=(0,0,0),scale=(1,1,1),t=1.):
  v,n,co=other.arrays()
  tr=angles(rot)
  c=co.copy().astype(float);c[:,:,:3]*=t
  self.raw((v*scale)@tr.T+pos,norm=unit((n/scale)@tr.T),cols=c)
def save(name,parts):
 result=bytearray(struct.pack('<I',len(parts)))
 count=0
 for part in parts:
  v,n,c=part.arrays()
  key=part.name.encode()
  count+=len(v)
  result.extend(struct.pack('<I',len(key))+key+struct.pack('<I',len(v)*3))
  result.extend(v[:,::-1].astype('<f4').tobytes())
  result.extend(n[:,::-1].astype('<f4').tobytes())
  result.extend(np.clip(c[:,::-1],0,255).astype('B').tobytes())
 (D/(name+'.lsc')).write_bytes(struct.pack('<I',len(result))+zlib.compress(result,6))
 print(name,count,'triangles',len(parts),'parts')
