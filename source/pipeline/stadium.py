"""Extract centre stadium track, markings, training apparatus, stands and skyline."""
from marks import has_mark
import os
os.environ['LS_BRIDGE']='1'
from geometry import *
import zlib
centre=np.array([463.,1.059,509.5])
ang=.011
axis=np.array([[np.cos(ang),0.,-np.sin(ang)],[0.,1.,0.],[np.sin(ang),0.,np.cos(ang)]])
skip=re.compile('莲梗|荷塘|睡莲|泥金|草坡 ·|落花|玉簪|石竹|一串红|地被|小路牙|麦冬|鸢尾|蒲公英|牡丹|红蜻|装饰字|校徽|人物|停靠|自行车|蓝花|苇丛|荷花|字样|天鹅|草叶|花草|坡脚|银杏落叶|书架|室内|书库|立柱题字|车牌|烤漆字|字牌')
@lru_cache(None)
def surface(s):
 col=material(s)
 if s.startswith('sod'):col=np.r_[.073,.236,.065,12] if s=='sodA' else np.r_[.111,.289,.072,12]
 if s=='EPDM':col=np.r_[.045,.222,.336,13]
 if s=='apronRed':col=np.r_[.53,.091,.06,13]
 if s.startswith('bleach'):col[-1]=14
 if s in ['stadiumMark','sportwhite','mark']:col=np.r_[.943,.943,.89,15]
 if s in ['net','meshgreen']:col[-1]=16
 if 'glass' in s or s=='smoked':
  col[-1]=2;col[:3]=col[:3]*.62
 if s=='lamp':col=np.r_[.85,.63,.36,5]
 return col
solid=np.zeros_like(height,dtype=bool)
for i,k,c,m,ma,d,b in db:
 if has_mark(k):continue
 direct=c=='中心体育场'
 if not ma or b[0]>745 or b[3]<180 or b[2]>767 or b[5]<229:continue
 if not direct and (skip.search(k) or '丘陵' in k or '演示' in k):continue
 span=max(b[3]-b[0],b[5]-b[2])
 mid=(np.array(b[:3])+b[3:])*.5
 local=(mid-centre)@axis.T
 dist=np.linalg.norm(local[[0,2]])
 if not direct:
  if b[4]-b[1]<1.71 and span<4:continue
  if dist>240 and span<65:continue
 key=k.split(' · ')[0]
 mat=np.array(m,'f')
 pos,tri,mi=fetch(i)
 v=((pos@mat[:3,:3].T)+mat[:3,3]-centre)@axis.T
 if not direct and k.startswith(('悬铃木','桧柏','水杉','阔叶乔木','阔叶幼树','银杏 ·','黑松','海棠','元宝枫','雪松','垂柳','紫丁香','紫薇','山樱','白玉兰','紫叶李','红枫','紫玉兰')) and span<29:
  if dist<138 or (dist<187 and b[4]-b[1]>8.):branch(k,b,v,tri,ma,mi,dist)
  continue
 if not direct and k.startswith(('修剪灌木','常青篱','嫩绿篱','红叶篱','园篱','金边篱')):continue
 points=v[tri]
 x,y,z=points.mean(1).T
 cr=np.cross(points[:,1]-points[:,0],points[:,2]-points[:,0])
 area=np.linalg.norm(cr,axis=-1)
 if direct:
  ok=area>1.e-9
 else:
  ok=(y>-4.)&(y<111.)&(np.abs(x)<270.)&(np.abs(z)<271.)&((area>.073)&(abs(x)<122)&(abs(z)<164)|(area>.39))
  if '地貌' in k or '校园广场' in k or '铺地' in k:ok&=(np.hypot(x,np.maximum(0.,abs(z)-42.))>51.1)
 if not np.any(ok):continue
 col=np.array([surface(name) for name in ma])[mi[ok]]
 points=points[ok]
 if direct:
  if k.startswith("中心场"):
   raster(points,height,3.55)
   if "训练区" in k or "球门" in k:
    q=v[v[:,1]>.38]
    u,w=np.rint(q[:,[0,2]]*12+[768,1152]).astype(int).T
    solid[w,u]=True
  raster(points,shadow,8.)
 elif np.any(col[:,3]==5):point_lights(v,tri[ok][col[:,3]==5])
 counts[key]+=len(points)
 add(points,col)
print('Total',sum(len(a[0]) for k in data for a in data[k]),'tris',counts.most_common(13),flush=True)
out=OUT/'stadium'
out.mkdir(exist_ok=True)
x=np.arange(nx)[None,:]/scale-64
z=np.arange(nz)[:,None]/scale-96
height=nd.maximum_filter(height,size=2)
# Original turf, lane paint, goals, training net and high-jump mats.
solid=nd.maximum_filter(solid,size=4)
height[solid]=np.maximum(height[solid],1.82)
mask=np.hypot(x,np.maximum(.0,abs(z)-42.2))<49.6
height[(height<-.06)&mask]=.002
np.save(W/'stadium_h.npy',height)
(out/'ground.lsc').write_bytes(zlib.compress((np.round(np.clip(height,-2,4)*500)*.002).astype('<f4').tobytes()))
occ=np.zeros_like(height)
for s,w in [(2,.51),(9,.29),(32,.2)]:
 occ+=nd.gaussian_filter(np.clip((shadow-.12)*1.84,0,1),s)*w
# Four virtual floodlight clusters for the night event, separate from the venue.
light=np.zeros_like(height)
for i in [-1,1]:
 for j in [-1,1]:
  splat(light,np.array([i*41,j*42]),(88.,92.),1.12)
light/=light.max()
for pt,sz in shadows:splat(occ,pt,sz*1.09,.14)
Image.fromarray((np.stack([np.clip(occ,0,1),light,np.clip((height+.68)*.23,0,1)],-1)*255).astype('B')).save(out/'light.png')
json.dump([],open(out/'lamps.json','w'))
write_mesh('stadium/quadrangle')
bad=(~mask)|(height>.35)|(height<-.12)
walk=nd.maximum_filter(np.uint8(bad),size=9)
ids,num=nd.label(walk==0)
assert ids[1152,768]!=0
walk=np.uint8(ids!=ids[1152,768])
print("Stadium navigable",np.sum(walk==0)/144)
(out/'clearance.lsc').write_bytes(zlib.compress(walk.tobytes()))
plan=Image.fromarray(np.uint8((1-walk)*197)).resize((768,1152))
draw=ImageDraw.Draw(plan)
for r in range(37,46,2):
 draw.rounded_rectangle(((64-r)*6,(96-r-42)*6,(64+r)*6,(96+r+42)*6),radius=6*r,outline=252,width=2)
draw.rectangle((178,262,590,890),outline=240,width=3)
draw.line((178,576,590,576),fill=240,width=3)
draw.ellipse((328,520,440,632),outline=239,width=2)
mapout=Image.new('RGBA',plan.size,'white');mapout.putalpha(plan);mapout.save(out/'plan.png')
