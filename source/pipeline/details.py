"""Near-view detail from DUT-Modeling. Shared templates, local orientation,
object-space motion anchors and footprints for the exterior collision grid."""
import os,struct,zlib,io
import numpy as np
os.environ['LS_BRIDGE']='1'
from geometry import db,fetch,mt,OUT,unit,Image,ImageDraw
T=np.array([[1,0,0],[0,0,1],[0,-1,0]])
# Pre-tessellated models include repeated fasteners. Collapse only sub-pixel
# triangles, using the original triangle's material and normal for each face.
assets={}
places=[]
reservations={}
for i,k,c,m,ma,d,b in db:
 category=1 if k.startswith('停靠') else 2 if k.startswith('自行车') else 3 if k.startswith(('黑天鹅','野鸭')) else 0
 if not category:continue
 key=(i,tuple(ma))
 m=np.asarray(m)
 if key not in assets:
  v,t,f=fetch(i)
  v=v@T.T
  bank=[];sel=[]
  for j,n in enumerate(ma):
   rgb=mt[n][0]
   hint=0
   if n in ('carwindow','glass','wintergrey','lxReflection6'):hint=1
   if n.endswith('paint'):hint=2
   if n in ('cyclealloy','rims','pewter'):hint=3
   if n in ('lampRed','lampIce','lampAmber'):hint=4
   if n=='plateblue':rgb=[.042,.061,.076]
   if category==3:
    if n=='water':hint=7
    elif '嘴' in n:hint=6
    else:hint=5
   bank.append([*rgb,hint])
  a=v[t].copy()
  cidx=np.array(bank)[f]
  a0=a[cidx[:,3]!=7].reshape(-1,3)
  lo=a0.min(0);hi=a0.max(0)
  ctr=(lo+hi)*.5;ctr[1]=lo[1]
  if category==3:ctr[1]=5.86-m[1,3]
  a-=ctr
  cr=np.cross(a[:,1]-a[:,0],a[:,2]-a[:,0])
  eps=.042 if category==1 else .0125 if category==2 else .0115 if '天鹅' in k else .008
  reduced=np.rint(a/eps)*eps
  cross=np.cross(reduced[:,1]-reduced[:,0],reduced[:,2]-reduced[:,0])
  ok=(np.linalg.norm(cross,axis=1)>1.e-7)&(cidx[:,3]!=7)
  a=reduced[ok];cidx=cidx[ok];norm=unit(cr[ok])
  if category==3:
   # Detect forward from the actual head/beak to avoid backward gliding.
   point=a[cidx[:,3]==6].mean((0,1)) if (cidx[:,3]==6).any() else a.reshape(-1,3)[np.argmax(a[:,:,1])]
   heading=np.arctan2(point[2],point[0])
   A=np.array([[np.cos(heading),0,np.sin(heading)],[0,1,0],[-np.sin(heading),0,np.cos(heading)]])
   a=a@A.T;norm=norm@A.T
  rgb=np.sqrt(np.clip(cidx[:,:3],0,1))*255.
  col=np.c_[rgb,cidx[:,3]].round().astype('B')
  nrm=(127.+np.clip(norm,-1.,1.)*127.).round().astype('B')
  raw=a[:,::-1].astype('<f4').tobytes()+np.repeat(col,3,axis=0).tobytes()+np.repeat(np.c_[nrm,np.zeros(len(nrm),'B')],3,0).tobytes()
  packed=zlib.compress(raw,6)
  record=struct.pack('<III',category,len(a)*3,len(packed))+packed
  assets[key]=(len(assets),record,ctr,hi-lo)
 at,_,ctr,sz=assets[key]
 A=m[:3,:3]@T.T
 pos=m[:3,3]+A@ctr
 if category==3:A=np.eye(3);pos[1]=5.86
 else:
  inv=np.linalg.inv(A[np.ix_([0,2],[0,2])])
  radius=6 if category==1 else 3
  for u in range(-radius,radius+1):
   for w in range(-radius,radius+1):
    pt=np.round(pos[[0,2]]*2).astype(int)+[u,w]
    sub=inv@(pt*.5-pos[[0,2]])
    half=sz[[0,2]]*[.429,.485] if category==1 else sz[[0,2]]*[.463,.388]
    if (np.abs(sub)<half+.162).all() and max(abs(pt))<2048:
     id=(pt[1]+2048)*4096+pt[0]+2048
     reservations[id]=max(reservations.get(id,0),pos[1]+sz[1]*(.90 if category==1 else .67))
 places.append(struct.pack('<I',at)+np.r_[pos,A.T.ravel(),sz].astype('<f4').tobytes())
with open(OUT/'details.lsc','wb') as out:
 out.write(struct.pack('<I',len(assets)))
 for _,data,_,_ in assets.values():out.write(data)
 out.write(struct.pack('<I',len(places)))
 for p in places:out.write(p)
 out.write(struct.pack('<I',len(reservations)))
 for id,y in reservations.items():out.write(struct.pack('<II',id,int(np.clip(np.rint((y+16)*128),0,32767))))
print('Templates',len(assets),'placements',len(places),'footprint',len(reservations))
# RGB scalar field. R coverage, G per-blade brightness, B autumn hue.
# Individual lobes, split tips and petioles rasterized into a 4-by-4 m tile.
g=np.random.default_rng(12045)
N=2048
mask=Image.new('RGB',(N,N),(0,0,0));draw=ImageDraw.Draw(mask)
for i in range(2260):
 p=g.random(2)*N
 yaw=g.random()*np.pi*2
 r=g.uniform(30.,65.)
 def pt(a=0.,d=1.):return np.array([np.cos(yaw+a),np.sin(yaw+a)])*r*d
 tone=g.integers(95,256)
 hue=g.integers(34,248)
 polygon=np.array([pt(0.,0.),pt(-.73,.27),pt(-1.18,.75)]+[pt(a,g.uniform(.955,1.045)) for a in np.linspace(-1.12,-.076,9)]+[pt(0.,.664)]+[pt(a,g.uniform(.955,1.045)) for a in np.linspace(.081,1.12,9)]+[pt(1.18,.74),pt(.73,.27)])
 for x in range(-1,2):
  for z in range(-1,2):
   origin=p+[N*x,N*z]
   if max(abs(origin-N/2))>N/2+72:continue
   draw.polygon([tuple(q+origin) for q in polygon],fill=(249,int(tone),int(hue)))
   draw.line([tuple(origin+pt(0,-.482)),tuple(origin+pt(0.,.238))],fill=(247,int(tone*.63),int(hue*.74)),width=2)
   for a in (-.81,-.37,.37,.81):draw.line([tuple(origin),tuple(origin+pt(a,.981))],fill=(245,min(255,int(tone*1.28)),int(hue)),width=1)
mask.resize((1024,1024),Image.Resampling.LANCZOS).save(OUT/'leafmask.png')
