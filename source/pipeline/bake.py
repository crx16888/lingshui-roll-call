from marks import has_mark
from geometry import *
for i,k,c,m,ma,d,b in db:
 if has_mark(k):continue
 if d>155 or b[2]>124 or b[5]<-104:continue
 if not ma:continue
 pos,tri,mi=fetch(i)
 m=np.array(m,dtype='f')
 world=pos@m[:3,:3].T+m[:3,3]
 if k.startswith(('修剪灌木','嫩绿篱','常青篱','悬铃木','桧柏','水杉','阔叶乔木','银杏','黑松','海棠','元宝枫','造型桧柏','雪松','一串红','中国石竹','玉簪','蓝花鼠尾')):
  plants(k,c,b,world,tri,ma,mi,d); continue
 if k.startswith(('自行车','停靠')) and (d>99 or abs(b[0])>44):continue
 if b[2]>94 and b[4]<4: continue
 if c in ['书架','开架区','楼板及核心筒','阅读桌','天井与门厅','南侧台阶','南门大框','南广场与水池']:continue
 v=world[tri];middle=v.mean(1);xx,h,zz=middle.T
 cr=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0]); ar=np.linalg.norm(cr,axis=-1)
 ok=(ar>1.e-6)&(h>-1.7)&(zz<133)&(zz>-122)&(np.abs(xx)<156)
 if c=='12 · 周边衬景': continue
 if '建筑散水' in k or '机动车路网' in k:ok&=(np.abs(xx)<130)
 dst=np.sqrt(xx*xx+zz*zz)
 ok&=(dst<100)|(ar>.16)
 if c in ('石材','停车与通行') or '踏步' in k:ok &= (cr[:,1]>.0)|(v[:,:,1].ptp(1)>.055 if hasattr(v,'ptp') else np.ptp(v[:,:,1],axis=1)>.055)
 if '停靠' in k or '自行车' in k:ok &= ar>.0014
 if c in ('西侧楼','东侧楼','外门','外门.001') and ('外院' in k or '拱窗' in k):ok&=ar>.11
 if '中楼' in c and ('后立面' in k or '后厅' in k):ok&=ar>.24
 if not ok.any():continue
 ct=np.array([material(s) for s in ma]);columns=ct[mi[ok]];v=v[ok]
 if np.any(columns[:,3]==5):point_lights(world,tri[ok][columns[:,3]==5])
 if not ('旗杆' in k or '天花' in k):
  raster(v,shadow,40.)
 raster(v)
 if '灯' in k or '车' in k or '窗' in k or '门' in k or '石' in k:pass
 reflect(v,columns)
 add(v,columns)
 counts[c]+=len(v)
print('Static',sum(counts.values()),counts.most_common(10),flush=True)
print('total cells',len(data),collections.Counter({t:sum(len(a[0]) for k in data if k[0]==t for a in data[k]) for t in [0,1,2]}),flush=True)
for center,r in trunks:splat(height,center,(r*1.5,r*1.5),4.5)
lightspots=[]
for l in lights:
 if not any(np.linalg.norm(l-a)<3.1 for a in lightspots) and l[1]>1.0:lightspots.append(l)
print("lights",np.round(lightspots,1)[:12],len(lightspots))
np.save(W/'height.npy',height)
# Bake contact gradients and secondary lamp glow on the floor.
occ=np.zeros_like(height)
for s,w in [(1,.23),(4,.32),(18,.27),(48,.25)]:
 occ+=nd.gaussian_filter(np.clip((shadow-.12)*3,0,1),s)*w
for center,size in shadows:splat(occ,center,size*1.6,.36)
lamps=np.zeros_like(height)
for l in lightspots:
 a=7+l[1]*.52
 splat(lamps,l[[0,2]],(a,a),.6)
for x,z in [(-6,-61),(0,-63),(6,-61),(-49,-46),(52,-46),(1,77),(11,77),(-9,77)]:
 splat(lamps,np.array([x,z]),(9,13),.79)
im=np.stack([np.clip(occ,0,1),np.clip(lamps,0,1),np.clip((height+.25)*.45,0,1)],-1)
Image.fromarray((im*255).astype('B')).save(OUT/'light.png')
json.dump([np.round(a,2).tolist() for a in lightspots if -93<a[2]<94 and abs(a[0])<67],open(OUT/'lamps.json','w'))
import zlib
# Fill isolated empty samples and block dense bushes to keep sight lines fair.
height=nd.maximum_filter(height,size=2)
for i,k,c,m,ma,d,b in db:
 if k.startswith(('常青篱','修剪灌木','嫩绿篱')) and b[1]<.65 and b[4]>.53 and d<96:
  lo=np.array([b[0],b[2]]);hi=np.array([b[3],b[5]])
  center=(lo+hi)*.5;sz=(hi-lo)*.405
  x,z=np.round(center*scale+[nx/2,nz/2]).astype(int)
  rx,rz=np.maximum((np.array(sz)*scale).astype(int),1)
  x0=max(0,x-rx);x1=min(nx,x+rx+1);z0=max(0,z-rz);z1=min(nz,z+rz+1)
  if x0<x1 and z0<z1:
   j,u=np.mgrid[z0:z1,x0:x1];w=((j-z)/rz)**2+((u-x)/rx)**2<1
   height[z0:z1,x0:x1][w]=np.maximum(height[z0:z1,x0:x1][w],b[4]*.9)
np.save(W/'height.npy',height)
(OUT/'ground.lsc').write_bytes(zlib.compress((np.round(np.clip(height,-1,5)*500)*.002).astype('<f4').tobytes()))
panels[:,:,:,3]=np.clip(panels[:,:,:,3],0,1)
Image.fromarray(np.uint8(nd.gaussian_filter(panels.reshape(1536,2048,4),(.54,.5,0))*255)).save(OUT/'reflect.png')
write_mesh('quadrangle')
