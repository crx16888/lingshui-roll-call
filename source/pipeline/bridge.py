"""Second playable site, local origin derived from the centre of the model's road deck."""
from marks import has_mark
import os
os.environ['LS_BRIDGE']='1'
from geometry import *
from scipy import ndimage as nd
from pathlib import Path
import zlib
centre=np.array([-199.45,10.73,-189.01])
axis=np.array([[-.25730673,0.,-.96632978],[0.,1.,0.],[.96632978,.0,-.25730673]])
skip=re.compile('莲梗|荷塘|睡莲|泥金|草坡 ·|落花|玉簪|石竹|一串红|地被|小路牙|麦冬|鸢尾|蒲公英|牡丹|红蜻|装饰字|校徽|人物|停靠|自行车|蓝花|苇丛|荷花|字样|天鹅|草叶|花草|坡脚|银杏落叶')
@lru_cache(None)
def surface(s):
 col=material(s)
 if s.startswith('bridge_') and 'red' in s:col=np.r_[.63,.038,.014,9]
 if s=='bridge_sat':col=np.r_[.88,.099,.035,9]
 if s=='bridge_top':col=np.r_[.86,.152,.044,9]
 if s=='bridge_under':col=np.r_[.33,.029,.018,9]
 if s in ['water','lilypool']:col=np.r_[.008,.176,.184,10]
 if s in ['lamp','校道 · 灯芯']:col=np.r_[1.,.62,.36,5]
 if s in ['paintline','mark','white','caution']:col[-1]=11;col[:3]=np.maximum(col[:3],.45) if s!='caution' else np.array([.94,.42,.042])
 if s=='asphalt':col=np.r_[.131,.146,.167,6]
 if s=='grass':col=np.r_[.092,.217,.058,3]
 if s.startswith(('bridge_wall','桥体 · 现浇')):col=np.r_[.48,.456,.45,1]
 return col
for i,k,c,m,ma,d,b in db:
 if has_mark(k):continue
 if not ma:continue
 if b[0]>10 or b[3]<-410 or b[2]>14 or b[5]<-415:continue
 key=k.split(' · ')[0]
 if skip.search(key) and not '水面' in k:continue
 if b[4]-b[1]<.91 and max(b[3]-b[0],b[5]-b[2])<2.2:continue
 if '丘陵' in k or '演示' in k:continue
 mid=(np.array(b[:3])+b[3:])*.5
 local=(mid-centre)@axis.T
 dst=np.hypot(local[0],local[2])
 if dst>190 and max(b[3]-b[0],b[5]-b[2])<135:continue
 mat=np.array(m,'f')
 pos,tri,mi=fetch(i)
 v=((pos@mat[:3,:3].T)+mat[:3,3]-centre)@axis.T
 if k.startswith(('悬铃木','桧柏','水杉','阔叶乔木','阔叶幼树','银杏 ·','黑松','海棠','元宝枫','雪松','垂柳','紫丁香','紫薇','山樱','白玉兰','紫叶李','红枫','紫玉兰')) and max(b[3]-b[0],b[5]-b[2])<27:
  branch(k,b,v,tri,ma,mi,dst)
  continue
 if k.startswith(('修剪灌木','常青篱','嫩绿篱','红叶篱','园篱','金边篱')):
  plants(k,c,np.r_[v.min(0),v.max(0)],v,tri,ma,mi,dst);continue
 points=v[tri]
 pos=points.mean(1)
 x,y,z=pos.T
 area=np.linalg.norm(np.cross(points[:,1]-points[:,0],points[:,2]-points[:,0]),axis=-1)
 ok=(y>-13.)&(y<107.)&(np.abs(x)<215.)&(np.abs(z)<207.)&(area>1.e-5)
 if not k.startswith('彩虹桥'):ok &= ((np.abs(z)<116)&(np.abs(x)<84)&(area>.004)|(area>.154))
 if k.startswith("彩虹桥 · 接坡"):ok&=area>.024
 if not np.any(ok):continue
 col=np.array([surface(name) for name in ma])[mi[ok]]
 points=points[ok]
 if np.any(col[:,3]==5):point_lights(v,tri[ok][col[:,3]==5])
 if k.startswith(('彩虹桥','机动车','场地边界','地貌','建筑散水','校园广场')):
  # Keep the actual deck, approaches and navigable paths; the steel arch is overhead.
  if not ('钢拱' in k or '风撑' in k):
   raster(points, height, 2.8)
   raster(points,shadow,2.98)
 counts[key]+=len(points)
 add(points,col)
print('Bridge objects',counts.most_common(15),flush=True)
print('Total',sum(len(a[0]) for k in data for a in data[k]),flush=True)
lightspots=[]
for l in lights:
 if not any(np.linalg.norm(l-a)<2. for a in lightspots) and l[1]>.3 and abs(l[0])<57 and abs(l[2])<92:lightspots.append(l)
print('lights',np.round(lightspots[:12],2),len(lightspots))
out=OUT/'bridge'
out.mkdir(exist_ok=True)
height=nd.maximum_filter(height,size=2)
h=height.copy()
for x in [0,-3,5,6,7]:
 print('street',x,[(i,round(float(h[1152+i*12,768+x*12]),2)) for i in range(-65,80,5)])
np.save(W/'bridge_h.npy',height)
(out/'ground.lsc').write_bytes(zlib.compress((np.round(np.clip(height,-2,4)*500)*.002).astype('<f4').tobytes()))
occ=np.zeros_like(height)
for s,w in [(2,.44),(12,.34),(27,.23)]:
 occ+=nd.gaussian_filter(np.clip((shadow-.24)*2,0,1),s)*w
lamps=np.zeros_like(height)
for l in lightspots:splat(lamps,l[[0,2]],(9.7,9.7),1.22)
for pt,sz in shadows:splat(occ,pt,sz*1.09,.17)
Image.fromarray((np.stack([np.clip(occ,0,1),np.clip(lamps,0,1),np.clip((height+.68)*.23,0,1)],-1)*255).astype('B')).save(out/'light.png')
json.dump([np.round(a,2).tolist() for a in lightspots],open(out/'lamps.json','w'))
write_mesh('bridge/quadrangle')
# The approach slabs are slightly curved and slope down at the eastern end.
x=np.arange(nx)[None,:]/scale-64
z=np.arange(nz)[:,None]/scale-96
offset=np.maximum(0,z-40)**1.58*.034
baseline=np.median(height[:,766:771],axis=1)[:,None]
bad=(abs(x-offset)>7.52)|(height-baseline>.435)|(baseline-height>.32)|(z<-57.)|(z>51.8)
walk=nd.maximum_filter(np.uint8(bad),size=9)
walk[np.abs(z[:,0])>58,:]=1
ids,num=nd.label(walk==0)
assert ids[1152,768]!=0
walk=np.uint8(ids!=ids[1152,768])
print("Bridge navigable",np.sum(walk==0)/144)
(out/'clearance.lsc').write_bytes(zlib.compress(walk.tobytes()))
plan=Image.fromarray(np.uint8((1-walk)*231)).resize((768,1152))
mapout=Image.new('RGBA',plan.size,'white');mapout.putalpha(plan);mapout.save(out/'plan.png')
