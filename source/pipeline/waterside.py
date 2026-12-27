"""Map simplified model heights and tree tint around the river for distant reflection."""
from roam import *
rng=np.random.default_rng(731)
# One texel per 0.5 m. Texture origin (-375, -385), span 512 metres.
x0=CTR-750;z0=CTR-770;n=1024
raw=np.load(W/'walkraw.npz')
sub=np.s_[z0:z0+n,x0:x0+n]
base=raw["base"][sub]-16.
water=raw["water"][sub]-16.
deck=raw["deck"][sub]-16.
yy,xx=np.ogrid[:n,:n]
height=base.copy()
rgb=np.zeros((n,n,3),'f')
rgb[:]=[.226,.26,.24]
rgb[base>10]=[.27,.257,.22]
rgb[base>14]=[.395,.263,.166]
rgb[base>18]=[.475,.29,.196]
rgb[deck>-.2]=[.327,.321,.28]
rgb[(water>0)&(water>=base-.18)]=[.06,.172,.181]
for typ,b,c in json.load(open(W/'grove.json')):
 x,y,z=(np.array(b[3:])+b[:3])*.5
 if not -384<x<144 or not -395<z<137:continue
 w=(b[3]-b[0])*.46; h=b[4]-b[1];d=(b[5]-b[2])*.46
 if min(w,h,d)<.1:continue
 cx,cz=(x+375.)*2,(z+385.)*2
 left=max(0,int(cx-w*2));right=min(n,int(cx+w*2)+1)
 top=max(0,int(cz-d*2));bot=min(n,int(cz+d*2)+1)
 if left>=right or top>=bot:continue
 sl=np.s_[top:bot,left:right]
 radius=1.-((xx[:,left:right]-cx)/(w*2))**2-((yy[top:bot]-cz)/(d*2))**2
 actual=y+np.sqrt(np.clip(radius,0,1))*h*.5
 sel=(radius>0)&(height[sl]<actual)
 rgb[sl][sel]=(np.array(c)/255.)**2*.72
 height[sl][sel]=actual[sel]
shade=np.sqrt(np.clip(rgb*rng.uniform(.75,1.1,(n,n,1)),.008,1.))
tex=np.concatenate([shade*255.,np.clip(height[:,:,None]*3.,0.,255.)],axis=-1)
Image.fromarray(np.rint(tex).astype('B')).save(OUT/'shore.png')
