"""Bochuan south stairs, reading atrium and reflection basin, in model-local units.
Only the entrance floor is opened. The doors are held apart for the game.
"""
from marks import has_mark
import os,zlib
os.environ['LS_BRIDGE']='1'
from geometry import *
origin=np.array([264.461,3.515,469.163])
theta=.011
T=np.array([[np.cos(theta),0.,-np.sin(theta)],[0.,1.,0.],[np.sin(theta),0.,np.cos(theta)]])
out=OUT/'library';out.mkdir(exist_ok=True)
@lru_cache(None)
def surface(name):
 col=material(name)
 if name=='伯川南池 · 水面':return np.r_[.026,.075,.105,11]
 if name.startswith('书厅大理石') or name in ['书厅 · 灰带','书厅 · 细缝','伯川 · 细缝']:col[-1]=12
 if name=='书厅 · 灯笼':return np.r_[1.,.38,.105,13]
 if name in ('书厅 · 灯带','书厅 · 上层光','书厅 · 指示灯'):return np.r_[1.,.77,.39,14]
 if name in ('书厅 · 深棕染木','书厅 · 胡桃木'):col[-1]=15
 if name.startswith('令希书脊') or name.startswith('书库 · 书脊'):col[-1]=16
 if name in ('伯川 · 门玻璃','伯川 · 透光窗','伯川 · 蓝玻','伯川 · 天窗'):
  col=np.r_[.054,.113,.175,(17 if '天窗' in name else 2)]
 if name=='伯川 · 磷铜':col=np.r_[.475,.302,.105,18]
 if name in ['伯川 · 刻面铝','伯川 · 镀银框']:col[-1]=7
 if name in ('入夜 2 · 伯川窗8','入夜 3 · 伯川窗8','入夜 1 · 伯川窗1'):col=np.r_[.529,.392,.2,4]
 return col
skip=re.compile('银杏落叶|泥金|花蕊|草坡 ·|一串红|小路牙|麦冬|鸢尾|蒲公英|牡丹|校徽|讲堂|研究生|停靠|自行车|蓝花|天鹅|草叶|花草|坡脚|立柱题字|车牌|烤漆字|字牌|残叶|背景装饰|书脊')
ins=np.full_like(height,-2.)
outside=np.full_like(height,-2.)
stairs=np.full_like(height,-2.)
mask_hall=Image.new('L',(nx,nz),0)
d2=ImageDraw.Draw(mask_hall)
def cross_section(p,y):
 # Intersect the public floor, including thin walls, shelving and the display.
 q=p[(p[:,:,1].min(1)<y)&(p[:,:,1].max(1)>y)]
 if len(q)==0:return
 xz=q[:,:,[0,2]]
 a=q[:,:,1];c=np.roll(a,1,axis=1)
 t=(y-a)/np.where(np.abs(c-a)<.000001,.000001,c-a)
 pts=xz+t[:,:,None]*(np.roll(xz,1,axis=1)-xz)
 ix=(a<y)!=(c<y)
 pts=np.round(pts[ix].reshape(-1,2,2)*scale+[768,1152]).astype(int)
 for line in pts:
  d2.line(tuple(line.ravel().tolist()),fill=255,width=2)
for row in db:
 i,name,c,m,ma,d,b=row
 if has_mark(name):continue
 if not ma or b[0]>488 or b[3]<40 or b[2]>704 or b[5]<282:continue
 inside=name.startswith('伯川 ·')
 wide=max(b[3]-b[0],b[5]-b[2])
 mid=(np.array(b[:3])+b[3:])*.5
 dist=np.linalg.norm((mid-origin)[[0,2]])
 if not inside:
  if skip.search(name) or '丘陵' in name or '演示' in name or '地被' in name:continue
  if wide<2 and dist>72 or wide<42 and dist>171:continue
  if '玉簪' in name or '花境' in name:continue
 v,t,f=fetch(i)
 m=np.asarray(m,'f')
 p=(v@m[:3,:3].T+m[:3,3]-origin)@T.T
 if not inside and wide<29 and name.startswith(('悬铃木','桧柏','水杉','阔叶乔木','阔叶幼树','银杏 ·','黑松','海棠','元宝枫','雪松','垂柳','紫丁香','紫薇','山樱','白玉兰','紫叶李','红枫','紫玉兰')):
  if dist<105 or (dist<152 and b[4]-b[1]>8.):branch(name,b,p,t,ma,f,dist)
  continue
 if not inside and name.startswith(('金边篱','常青篱','嫩绿篱','修剪灌木','园篱','红叶篱')):
  if dist<56.:
   bb=np.r_[p.min(0),p.max(0)]
   plants(name.replace('金边','嫩绿').replace('园篱','常青篱').replace('红叶','嫩绿'),c,bb,p,t,ma,f,dist)
  continue
 if not inside and wide<1.3 and b[4]-b[1]<1.2:continue
 q=p[t];centers=q.mean(1);x,y,z=centers.T
 cr=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0])
 area=np.linalg.norm(cr,axis=-1)
 if inside:
  ok=area>1.e-10
  if i==852:
   # Leave the top rail in place and retract only the central pair.
   ok&=~((abs(x)<1.925)&(y<7.33))
  if i in (898,899,900,929,931,932):
   ok&=(cr[:,1]>.0)|(area>.1)
  if i in (835,836,837,838,839,840,841,853,854,855,856,857,858,859,860,861,862,863,864,865,866,867,868,869,870,871,874,876,877,878):
   ok&=(area>.0007)
  if z.max()<-34.:ok&=area>.092
 else:
  ok=(y>-5.)&(y<136.)&(abs(x)<213.)&(abs(z)<226.)&((area>.096)&(abs(x)<62)&(abs(z)<69)|(area>.37))
  if '地貌' in name or '校园广场' in name or '铺地' in name:ok&=((abs(x)>23.)|(z<-31.)|(z>45.))
 if not ok.any():continue
 q=q[ok]
 cols=np.array([surface(a)for a in ma])[f[ok]]
 if inside and i in (887,888,889):
  raster(q,stairs,7.86)
 if inside and i in (887,888,889,890,891,898,899,900,901,902,903,904,905,934,935):raster(q,outside,3.09)
 if inside and i>=833 and i<=886:
  for cut in [5.,5.65,6.22,7.06]:cross_section(q,cut)
  raster(q,ins,7.35)
 if inside and (i in [903,890,891]):point_lights(p,t[ok][cols[:,3]==5])
 if inside and i in (879,902):
  isfloor=(cols[:,3]==11)|((cols[:,3]==12)&(np.abs(y[ok]-4.87)<.125))
  add(q[isfloor],cols[isfloor],2)
  q=q[~isfloor];cols=cols[~isfloor]
 counts[name.split(' · ')[0]]+=len(q)
 add(q,cols)
print('Loaded',sum(counts.values()),counts.most_common(8),len(lights),flush=True)
x=np.arange(nx)[None,:]/scale-64
z=np.arange(nz)[:,None]/scale-96
mx=abs(x)
# Baked street, stairs and the entrance gallery have separate overlapping slabs.
# Pick the walkable slab per room, keeping the side walls as line-of-sight barriers.
door=(z>=-5.49)&(z<-4.48)&(mx<1.84)
atrium=(z>=-31.95)&(z<-5.1)&(mx<10.61)
apron=(z>=12.42)&(z<43.62)&(mx<27.5)
fore=(z>4.68)&(z<15.7)&(mx<29.9)
ramp=(z>=-5.1)&(z<12.81)&(mx<6.49)
pool=(mx<12.48)&(z>20.23)&(z<40.83)
height[:]=np.where(outside>-.85,outside,0.)
height[(z>40.48)&(mx<13.5)&(outside<-.85)]=-.7
height[atrium]=np.maximum(ins[atrium],4.881)
a=(np.asarray(mask_hall)>0)&(z<-4.8)
height[a&atrium]=np.maximum(7.41,height[a&atrium])
ramp&=stairs>-.16
height[ramp]=stairs[ramp]
height[door]=4.873
# The closed side lobbies, and planter edges, remain solid to shots.
height[(z<-4.94)&(mx<47.)&~door&~atrium]=13.5
height[(z<.7)&(mx>6.4)&(mx<20.)&(z>=-5.1)]=12.5
height[pool]=-.056
base_ok=((atrium&~a&(height>4.73)&(height<5.145))|door|(ramp&(height>-.12))|((apron|fore)&(height<.295)&(height>-.93)&~ramp))&~pool
fences=(np.abs(z+5.05)<.18)&(mx>1.82)
height[fences]=9.
slope=(nd.maximum_filter(height,3)-nd.minimum_filter(height,3))>.345
ok=base_ok&~slope&~fences
ok=nd.minimum_filter(ok,size=9)
# The coping here is broad enough to step across, but the wall behind it
# and the pool itself must still occlude. Keep a single continuous nav row.
rim=(z>=40.84)&(z<=41.13)&(x>-11.)&(x<17.)&(height<.25)
ok|=rim
height[rim]=np.maximum(height[rim],.005)
lab,num=nd.label(ok)
walk=lab==lab[1152+204,768]
print("Survey",[(j,int((lab==j).sum()/144))for j in np.argsort(np.bincount(lab.ravel()))[::-1][1:8]],flush=True)
print("Street to gallery", [(j,int(lab[1152+j*12,768]),round(float(height[1152+j*12,768]),2))for j in [-30,-26,-16,-6,-5,-4,0,5,12,18]],flush=True)
def look(data,fp):
 crop=Image.fromarray(data[720:1728,384:1152].astype('B'))
 crop.resize((512,672)).save(W/f'{fp}.png')
assert walk[1152-26*scale,768] and walk[1152+41*scale,710]
print("south edge",np.round(height[1644:1676:3,710],2),walk[1644:1676:3,710])
look(np.where(walk,242,np.where(ok,164,np.maximum(0,height*9+23))),'bochuan')
np.savez_compressed(W/'library-ground.npz',height=height,clear=walk,stair=stairs,outside=outside,inside=ins)
occ=np.zeros_like(height)
hbase=np.where((atrium|door),4.87,np.where(ramp,nd.minimum_filter(height,5),0.))
nearby=np.clip((height-hbase-.127)*2.42,0,1)
for s,w in [(2,.5),(7,.34),(26,.16)]:
 occ+=nd.gaussian_filter(nearby,s)*w
light=np.zeros_like(height)
for pt in lights:
 splat(light,pt[[0,2]],(8.,8.),.83)
for pt,sz in shadows:splat(occ,pt,sz*1.14,.12)
for xp in [-10.96,-5.88,5.88,10.96]:
 for zp in [-32.,-25.45,-15.71,-9.37]:splat(light,np.array([xp,zp]),(5.3,5.3),1.02)
for xp in [-4.98,-1.7,1.7,4.98]:
 splat(light,np.array([xp,-2.64]),(7.,7.),.83)
for xp in [-8.,8.]:splat(light,np.array([xp,4.]),(9.,9.),.95)
Image.fromarray(np.uint8(np.stack([np.clip(occ,0,1),np.clip(light,0,1),np.clip((height+1.)*.14,0,1)],-1)*255)).save(out/'light.png')
json.dump([x.tolist() for x in lights if x[1]>2. and x[1]<10.],open(out/'lamps.json','w'))
(out/'ground.lsc').write_bytes(zlib.compress(height.astype('<f4').tobytes()))
(out/'clearance.lsc').write_bytes(zlib.compress(np.uint8(~walk).tobytes()))
plan=Image.fromarray(np.uint8(walk)*198).resize((768,1152))
draw=ImageDraw.Draw(plan)
for zp in [1,3,5,7,9,11]:draw.line((354,576+6*zp,414,576+6*zp),fill=255,width=2)
draw.rectangle((311,700,457,817),outline=122,width=2)
mapout=Image.new('RGBA',plan.size,'white');mapout.putalpha(plan);mapout.save(out/'plan.png')
write_mesh('library/quadrangle')
