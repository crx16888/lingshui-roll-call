"""Construct the head in mm. Skin and mobile tissue share perimeter vertices.
CUSTOM0 stores 12+12 bit portrait coordinates and an 8-bit region/weight.
Eye caps and the oral surfaces lie behind real apertures in the skin.
"""
from sculpt import Shape,unit
from surface import fit
from portrait import LAND,WIDTH,CLOSE,Spline
import others
CLOSE={**CLOSE,**others.CLOSE}
import numpy as np
from numpy import exp,pi

def pack(u,v,code):
 a,b=[np.rint(np.clip(k,0,1)*4095).astype(int) for k in [u,v]]
 return np.stack([a&255,b&255,(a>>8)+16*(b>>8),np.broadcast_to(code,a.shape)],-1).astype('uint8')

def patch(h,points,attr,omit=None,flip=False,rim=None):
 m,n=points.shape[:2]
 ind=np.arange((m-1)*(n-1));ind+=ind//(n-1)
 if omit is not None:ind=ind[~omit.ravel()]
 tri=np.vstack([np.stack([ind,ind+1,ind+n],1),np.stack([ind+1,ind+n+1,ind+n],1)])
 nn=unit(np.cross(np.gradient(points,axis=1),np.gradient(points,axis=0)))
 if flip:tri=tri[:,::-1];nn=-nn
 if rim is not None:
  nn[-1]=rim
  nn[:,0]=nn[:,-1]=unit(nn[:,0]+nn[:,-1])
 # Collinear endpoints can occur where the two halves of the lip meet.
 triad=points.reshape(-1,3)[tri]
 valid=np.linalg.norm(np.cross(triad[:,1]-triad[:,0],triad[:,2]-triad[:,0]),axis=-1)>1e-8
 tri=tri[valid]
 h.raw(triad[valid]*.001,attr.reshape(-1,4)[tri],nn.reshape(-1,3)[tri])
 return nn

# Each reference uses its native proportions. Samples run along the eye
# margin from the image left to the right, and along the interlabial line.
# The two rings share boundary samples with the skull and can slide freely
# over the optical cap or the teeth. Coordinates are independent per side.
GUIDES={
 0:(634,[(180,273,[285,276,270,268,268,270,275,282,294],[285,288,290,291,292,291,290,290,294]),
         (373,464,[293,280,273,269,267,268,271,276,282],[293,290,290,290,290,289,288,286,282])],
       (253,415,[472,480,483,484,486,484,480,476,466],[472,471,467,463,466,462,461,463,466],[472,491,506,513,516,513,506,490,466])),
 5:(1254,[(368,534,[515,507,496,488,486,488,496,514,547],[515,529,537,542,543,541,537,538,547]),
          (717,887,[543,514,494,484,481,484,492,503,514],[543,534,534,536,538,536,531,524,514])],
       (502,776,[923,926,925,922,925,922,922,922,918],[923,906,889,877,883,875,890,904,918],[923,945,970,988,992,985,969,941,918])),
 6:(526,[(167,237,[237,231,228,227,227,228,231,238,249],[237,241,243,244,244,243,244,245,249]),
         (315,381,[248,236,229,226,225,226,228,231,235],[248,244,243,243,242,241,240,238,235])],
       (216,351,[389,395,397,398,399,396,392,388,382],[389,386,383,381,384,380,380,382,382],[389,403,413,420,423,418,410,398,382]))}

GUIDES.update(others.GUIDES)

def sample(data,c):
 return Spline(np.linspace(-1,1,len(data)),data)(np.clip(c,-1,1))

def head(idx):
 h=Shape('face')
 cx,top,brow,eye,nose,mouth,chin,jaw=LAND[idx]
 female=idx in (0,4,5,6)
 profile=np.array([
 (-106,2,66,-65),(-104,16,74,-51),(-99,28,80,-31),(-89,42,81,1),
 (-79,49,80,24),(-68,55,82,45),(-52,61,84,63),(-36,65,84,77),
 (-21,70,85,87),(-6,72,84,96),(7,72,82,100),(26,71,85,101),(43,72,86,99),
 (64,74,82,94),(82,72,72,85),(99,63,58,71),(116,47,39,52),(126,28,21,32),(131,1,-4,5)],float)
 if idx in CLOSE:
  profile[:10,1]={**others.PROFILE,
   0:[2,15.3,25.1,36.7,45.3,52.9,60.1,64.6,67.9,70.3],
   5:[2,14.6,24.8,37.7,46.6,53.5,60.6,65.9,69.3,71.5],
   6:[2,16.2,26.,37.9,46.7,53.6,60.7,65.3,68.7,70.6]}[idx]
  # Fill out the buccal plane and ease the transition under the chin.
  profile[:9,2]=[69.,74.8,78.3,80.4,81.3,83.5,84.6,84.9,85.]
  jaw={0:1.,5:.996,6:1.}.get(idx,1.)
 v=profile[:,0]
 profile[:,1]*=1.+(jaw-1.)*np.interp(v,[-106,-75,-33,30],[.3,1.,.54,.25])
 width,fr,bk=[Spline(v,col) for col in profile.T[1:]]
 ys=[-106,-63,-36,7,26,78,131]
 if idx in CLOSE:
  cx0,positions,pixel=CLOSE[idx]
  center=Spline(ys,cx0);yuv=Spline(ys,positions)
 else:
  yuv=Spline(ys,[chin,mouth,nose,eye,brow,top,top-92])
  pix=np.array(WIDTH[idx])[::-1]
  extent=Spline([-106,-103,-91,-79,-61,-27,2,25,55,95,131],[1,pix[0],pix[1],pix[2],pix[3],pix[4],pix[5],pix[6],pix[7],pix[7]*.93,10])
 def coords(x,y):
  if idx in CLOSE:
   falloff=np.interp(y,[-106,-103,-96,-83,-52,5,36,86],[.82,.86,.93,1.,1.018,1.,1.,1.])
   return (center(y)+x*pixel*falloff)/1254,yuv(y)/1254
  return (cx+extent(y)*x/np.maximum(width(y),2))/1024,yuv(y)/1536
 def paint(x,y,code=0):
  return pack(*coords(x,y),code)
 def map_rim(xx,yy,us,vs,k,code):
  us0,vs0=coords(xx[-1],yy[-1])
  return pack(us*(1-k)+us0*k,vs*(1-k)+vs0*k,code)
 # Dense frontal grid at the nose and brows, coarse cranium under the hair.
 u=np.r_[np.arange(0,18,1.5),np.arange(18,55,2),[57,60,63,65,67,68.5,69.5,70]]
 if idx in CLOSE:u=np.unique(np.r_[u,np.arange(0,18,.75),np.arange(18,54,1.0)])
 a=np.arcsin(u/70.)
 a=np.r_[a,np.linspace(pi/2,pi,19)[1:]]
 if idx==5:
  # Additional silhouette samples under the ear on three-quarter shots.
  a=np.unique(np.r_[a,np.linspace(1.31,2.11,17)])
 a=np.r_[-a[:0:-1],a]
 y=np.unique(np.r_[[-106,-105,-104,-102,-99],np.arange(-96,-44,3),np.arange(-44,-22,1.1),np.arange(-22,26,2),np.arange(26,130,4),[-81,-63,-45,-10,6,22,131]])
 if idx in CLOSE:y=np.unique(np.r_[y,np.arange(-99,41,1.5),np.arange(-42,-23,.75)])
 if idx==5:y=np.unique(np.r_[y,np.arange(-105.,-74.)])
 y,a=np.meshgrid(y,a,indexing='ij')
 cs=np.cos(a);u=np.round(70*np.sin(a),6)
 x=width(y)*np.sin(a);ax=abs(x)
 z=(bk(y)-fr(y))*.5-(fr(y)+bk(y))*.5*np.where(cs>0,abs(cs)**.79,cs)
 def G(x0,y0,w,d):return exp(-((ax-x0)/w)**2-((y-y0)/d)**2)
 # Malar process, soft cheek volume, brow ridge and the concave orbit.
 disp=(5.3 if female else 4.6)*G(38,-16,21,23)+1.25*G(48,-6,15,13)
 disp+=2.9*G(31,24,24,10)-4.8*G(30,8,22,14)+1.9*G(20,-4,17,5)
 disp+=3.9*G(0,-54,34,20)+1.52*G(33,-44,17,20)
 disp+=1.8*G(0,15,13,13)
 # Bridge and supratip break, nasal tip, alae, recessed nostrils and columella.
 bridge={0:9.7,5:11.58,6:8.74}.get(idx,10.3 if female else 13.4)
 disp+=bridge*G(0,-11,8.1,26)+1.6*G(0,-14,15,18)
 disp+=(13.84 if female else 16.)*G(0,-27.6,10.1,8.05)
 disp+=7.2*G(11.8,-32.3,5.1,5.6)+4.56*G(0,-36.8,4.1,5.8)
 disp-=2.15*G(7.3,-36.2,3.9,2.1)+1.02*G(17.1,-34.,2.4,5.3)
 disp+=1.37*G(4,-46,2.6,8)-.8*G(0,-46,2.4,7)
 disp+=3.7*G(0,-90,21,10)-1.2*G(0,-78,18,5)
 disp+=G(43,-24,22,23)*{0:1.35,5:.68,6:2.6}.get(idx,1.)
 disp+=.57*np.sin(x*.052)*G(22,-44,34,54)
 z-=disp*np.clip(cs*2.8,0,1)
 if idx in CLOSE:
  if idx==5:
   from single import face
   z=face(x,y,z)
  else:z=others.refine(idx,x,y,z) if idx in others.CLOSE else fit(idx,x,y,z)
  if idx in (0,6):z+=1.326*G(33,-19,23,19)*np.clip(cs*2,0,1)
  if idx in (0,5,6):
   # At this scale a millimetre changes the alignment of the lips,
   # pogonion and brow. Keep the three profiles distinct.
   z-=np.clip(cs*2.1,0,1)*({0:1.61,5:1.21,6:1.48}[idx]*G(0,-92,22,12)
       +{0:.3,5:.61,6:-.43}[idx]*G(0,-26,8,11))
   if idx==5:z+=np.clip(cs*2.,0,1)*(.91*G(28,-18,16,11)-.93*G(20,-44,21,12)+.78*G(0,-82,22,8))
   if idx==0:z+=.88*G(12,-31,6,7)*np.clip(cs*2.,0,1)
  # Smooth in physical units, including the uneven grid around the
  # nostrils. Avoid propagating the steep temporal slope into the cheeks.
  from scipy.interpolate import RegularGridInterpolator
  from scipy.ndimage import gaussian_filter
  active=np.where(cs[0]>.002)[0]
  gy,gu=np.arange(-106,132.),np.arange(-69,70.)
  yy,uu=np.meshgrid(gy,gu,indexing='ij')
  work=RegularGridInterpolator((y[:,0],u[0,active]),z[:,active])((yy,uu))
  smoothed=gaussian_filter(work,(2.36,2.25))
  dz=RegularGridInterpolator((gy,gu),smoothed-work,bounds_error=False,fill_value=0.)((y,u))
  z+=dz*(1.-.54*G(0,-30,17,15))*np.clip(cs*2.,0.,1.)*np.clip((64.-abs(u))*.08,0,1)*np.clip((y+105.)*.13,0,1)
 lift=np.clip((-y-25.)/73.,0,1)**1.57*(1.-np.clip(cs,0,1))*9.2
 if idx in others.CLOSE:lift=others.jaw_lift(y,cs,lift)
 elif idx in (0,5,6):
  # Seen from the front the gonion is higher than the menton.
  # Ease into an elliptical chin instead of a single apex.
  lift*=.41+.49*(1.-np.clip(cs,0,1))
  lift-=1.05*(1.-np.clip(cs,0,1))*exp(-((y+100.)/11.)**2)
  lift+=(2.44 if idx==5 else 3.29)*exp(-((y+103.)/19.)**2)
 else:lift+=exp(-((y+106.)/7.)**2)*1.44
 if idx==5:
  from cranial import skull
  x,z=skull(x,y,z,cs)
  # Even out the last 1 cm of the chin and blend it into the underside
  # of the mandible before computing the shared shading normals.
  # Use one continuous convex profile for the submental plane.
  # The scan support tapers very quickly here as the chin meets the throat.
  ch=Spline([-106,-104,-100,-96,-92,-88,-84,-80,-74,-64],
            [-65.,-73.,-77.8,-80.6,-82.65,-83.64,-83.99,-84.12,-85.,-87.])
  central=ch(np.clip(y,-106,-64))+.0088*x*x+.00000127*x**4
  z+=(central-z)*np.clip((cs-.14)*1.67,0.,1.)*np.clip((-y-74.)/13.,0,1)*np.clip((42.-abs(x))/13.,0,1)
  z+=.5*G(23,-95,19,8)*np.clip(cs*2.,0.,1.)
 pos=np.stack([x,y+lift,z],-1)
 regions=[(-52,-9,-10,22,-1),(9,52,-10,22,1),(-36,36,-81,-45,0)]
 omit=np.zeros((len(y)-1,len(y[0])-1),bool)
 patches=[]
 for left,right,low,high,side in regions:
  i,j=[np.flatnonzero(y[:,0]==val)[0] for val in (low,high)]
  l,r=[np.flatnonzero((u[0]==val)&(cs[0]>0))[0] for val in (left,right)]
  omit[i:j,l:r]=True
  ix,iy=np.meshgrid(np.arange(l,r+1),np.arange(i,j+1))
  border=(ix==l)|(ix==r)|(iy==i)|(iy==j)
  ix,iy=ix[border],iy[border]
  theta=np.arctan2((y[iy,ix]-(low+high)*.5)/(high-low),(u[iy,ix]-(left+right)*.5)/(right-left))
  order=np.argsort(theta);order=np.r_[order,order[0]]
  patches.append((iy[order],ix[order],theta[order],side))
 if idx in CLOSE:
  from scipy.interpolate import RegularGridInterpolator
  front=np.where(cs[0]>.002)[0]
  skin=RegularGridInterpolator((y[:,0],u[0,front]),z[:,front])
  def tissue(xx,yy):
   return skin((yy,np.clip(xx*70/width(yy),-69.49,69.49)))
 normals=patch(h,pos,paint(x,y),omit,True)
 def globe(x,y):
  a=abs(x)-31.
  return -81.06+.304*a+.0187*a*a+.022*(y-6.5)**2
 for iy,ix,theta,side in patches:
  quad=pos[iy,ix]
  c=np.cos(theta);s=np.sin(theta)
  s[abs(s)<1e-7]=0
  if side:
   half={**others.EYE_RADIUS,0:14.88,5:14.51,6:14.63}.get(idx,15.25)
   span=np.where(s>0,{0:5.9,5:6.23,6:5.46}.get(idx,5.5),{0:3.83,5:4.,6:3.6}.get(idx,3.5))
   ex=side*30.8+half*c
   ey=5.58+side*c*{0:1.56,5:2.02,6:1.13}.get(idx,1.3)+span*s*abs(s)**.36
   if idx in GUIDES:
    res,eyes,labium=GUIDES[idx]
    start,end,top,bottom=eyes[int(side>0)]
    rim_y=np.where(s>0,sample(top,c),sample(bottom,c))
    shift=(np.mean(top[3:6])+np.mean(bottom[3:6]))*.5
    # Blend the observed asymmetry with the continuous edge of the globe.
    ey=.66*(6.62+(shift-rim_y)*1254/(res*others.EYE_PX.get(idx,5.24)))+.34*ey
    rim_x=(start+end+c*(end-start))*.5
    ey=6.4+(ey-6.4)*{0:.975,5:.94,6:.945}.get(idx,1.)+side*c*(.24 if idx==5 else .065)
    ey-=.047*np.maximum(-s,0.)**1.53+.117*np.maximum(s,0.)**1.53
    ey-=.064*(1.-np.abs(s))*(1.-side*c)
    if idx==5:
     # Close the medial canthus above the bottom of the eye. The
     # lower lid hugs the limbus and curves up at the tear duct.
     ey+=.17-.44*side*c+.25*np.maximum(-s,0.)-.21*np.maximum(s,0.)
     ey+=2.09*np.maximum(-side*c,0.)**4+.92*np.maximum(side*c,0.)**4
    if idx==0:ey+=.19*s+.206*side*c
    if idx==6:ey-=.24*s+.088*side*c
   ts=np.array([0,.027,.068,.14,.216,.264,.302,.358,.46,.65,.83,1.])[:,None]
   xx=ex+(quad[:,0]-ex)*ts;yy=ey+(quad[:,1]-ey)*ts
   # One continuous wet rim, tarsal plate, upper crease and infraorbital fold.
   roll=np.interp(ts[:,0],[0,.027,.068,.14,.216,.264,.302,.358,.46,.65,.83,1],[.53,.99,1.05,1.24,.94,.24,.7,1.02,.81,.44,.12,0])[:,None]
   roll=roll*(.82+.18*s)+.49*(1-ts)
   st=np.minimum(1.,ts*1.32);st=st*st*(3-2*st)
   zz=globe(xx,yy)-roll*.87
   # Hermite interpolation brings the orbit smoothly back to the cheek.
   n=normals[iy,ix]
   tangent=-np.sum(n[:,:2]*np.stack([xx-quad[:,0],yy-quad[:,1]],-1),-1)/np.minimum(n[:,2],-.41)
   zz=(1-st)*zz+st*(quad[:,2]+tangent*np.clip(1.-(1-ts)**2*1.28,0,1))
   if idx in CLOSE:
    zz=zz*(1.-st)+st*tissue(xx,yy)
   zz-=np.where(s>0,.65,1.17)*abs(s)*np.sin(pi*ts)**2
   zz+=ts**3*(quad[:,2]-zz[-1])
   weight=(1.-ts)**1.54
   attr=paint(xx,yy,1+np.rint(99*weight))
   if idx in GUIDES:
    attr=map_rim(xx,yy,rim_x/res,rim_y/res,ts,1+np.rint(99*weight))
   patch(h,np.stack([xx,yy,zz],-1),attr,rim=n)
   # Turn the free edge of the eyelid inwards. The two millimetres
   # behind the canthi must still occlude the sky on an oblique view.
   inner=np.stack([xx[0],yy[0],zz[0]],-1)
   seal=np.stack([inner,inner+[0,0,.47],inner+[0,0,2.8]])
   patch(h,seal,pack(np.broadcast_to(np.array([[0],[.46],[1.]]),seal.shape[:-1]),np.zeros(seal.shape[:-1]),241))
   # Sclerocorneal cap + dark lash strip. The cap ends inside the eyelid pocket.
   scale=np.linspace(.002,1.,10)[:,None]
   ex=side*30.8+half*1.079*scale*c
   ey=6.2+(ey-6.2)*1.21*scale
   pp=np.stack([ex,ey,globe(ex,ey)],-1)
   patch(h,pp,paint(ex,ey,220))
   # Eyeliner and tapered lash fans share the motion of the upper lid.
   mask=s>=0;ordered=np.argsort(c[mask])
   top=np.stack([xx[0],yy[0],zz[0]],-1)[mask][ordered]
   density=np.clip(1.-((top[:,0]-side*31.)/16.)**2,0,1)**.45
   rim=top.copy();rim[:,2]-=.24
   ext=rim+np.stack([side*.6*density,(.57 if idx in CLOSE else 1.12)*density,-1.15*density],-1)*(1 if female else .68)
   lashes=np.stack([rim,ext],0)
   patch(h,lashes,paint(lashes[:,:,0],lashes[:,:,1],240),flip=True)
   if female:
    for a1,a2 in zip(rim[:-1],rim[1:]):
     for f in (.25,.72):
      b=a1*(1-f)+a2*f
      amount=np.clip(1.-((b[0]-31.*side)/15.9)**2,0,1)**.32
      tip=b+np.array([side*(1.+f)+.08*(b[0]-side*31),1.92+f,-2.24-.5*f])*amount
      tri=np.array([[b-[.142,0,0],tip,b+[.142,0,0]]])
      h.raw(.001*tri,paint(tri[:,:,0],tri[:,:,1],240))
  else:
   # Vermilion loops following the Cupid's bow and a recessed wet seam.
   half={**others.LIP_RADIUS,0:24.77,5:22.82,6:25.36}.get(idx,23.8)
   end={0:2.45,5:1.56,6:3.12}.get(idx,1.56)
   s2=np.sqrt(np.maximum(0,1.-c*c))
   seam=-63.+end*c*c-.42*exp(-(c/.19)**2)+.46*exp(-((abs(c)-.35)/.23)**2)
   height=np.where(s>=0,5.56+1.76*exp(-((abs(c)-.235)/.16)**2),7.05)
   if idx in GUIDES:
    res,eyes,labium=GUIDES[idx]
    start,end,path,up,down=labium
    rim_x=(start+end+c*(end-start))*.5
    rim_y=sample(path,c)
    outside=np.where(s>0,sample(up,c),sample(down,c))
    seam=-63.+(.5 if idx==5 else .526)*(path[4]-rim_y)*1254/(res*others.MOUTH_PX.get(idx,5.82))
    height=np.abs(outside-rim_y)*1254/(res*others.LIP_PX.get(idx,6.35))
   if idx==5:height*=.79
   xx0=half*c;yy0=seam+.042*s
   out=np.stack([(half+1.32)*c,seam+height*s*abs(s)**.32],-1)
   if idx in GUIDES:
    out[:,1]=seam+height*np.sign(s)
   start=np.stack([xx0,yy0],-1)
   ts=np.array([0,.06,.18,.34,.54,.78,.96,1.04,1.17,1.37,1.7,2.12,2.55,3.])[:,None]
   t=np.minimum(ts,1);k=np.maximum(0,ts-1)*.5
   def loop(dim):
    return start[:,dim]*(1.-t)+out[:,dim]*(t-k)+quad[:,dim]*k
   xx=loop(0);yy=loop(1)
   curve=(-88.83 if idx==5 else -87.55)+.0112*xx**2
   depth=np.interp(ts[:,0],[0,.06,.18,.34,.54,.78,.96,1.04,1.17,1.37,1.7,2.12,2.55,3],[.4,1.83,2.32,2.96,3.15,2.74,2.15,1.8,1.14,.38,-.17,-.25,-.1,0])[:,None]
   border=normals[iy,ix]
   tangent=-np.sum(border[:,:2]*np.stack([xx-quad[:,0],yy-quad[:,1]],-1),-1)/np.minimum(border[:,2],-.42)
   st=k*k*(3.-2.*k)
   zz=(curve-depth*(.31+.69*s2)*np.where(s>0,.9,1.04)+.8*c**8)*(1.-st)+(quad[:,2]+tangent*(1.-(1.-k)**2))*st
   if idx in CLOSE:
    # Conform the lip's soft transition to the undisturbed skin beyond.
    # Use the full surface rather than extrapolating a single boundary normal.
    from surface import fall
    labial=curve-depth*(.25+.75*s2)*np.where(s>0,.876,1.01)+.92*c**8
    blend=fall(k,-.084,.87)
    zz=labial*(1.-blend)+tissue(xx,yy)*blend
    zz+=k**3*(quad[:,2]-zz[-1])
   # No discontinuity at the corners when articulating.
   weight=(1.-k)**1.06*np.clip(s2*1.37,0,1)
   codes=np.where(s>=0,110,165)+np.rint(weight*49)
   attr=paint(xx,yy,codes)
   if idx in GUIDES:
    attr=map_rim(xx,yy,rim_x/res,(rim_y+(outside-rim_y)*t)/res,k,codes)
   patch(h,np.stack([xx,yy,zz],-1),attr,rim=border)
   # Close the vestibule from the inner lip into the oral lining.
   # Part 226/227 encodes upper/lower; lateral depth carries the lip
   # weights into the mouth rather than exposing the background on a smile.
   start=np.stack([xx[0],yy[0],zz[0]],-1)
   t=np.array([0.,.12,.39,.76,1.])[:,None]
   finish=np.stack([(half+.44)*c,seam+np.where(s>=0,4.,-8.)*s2,-77.+.013*xx[0]**2],-1)
   liner=start[None]+(finish-start)[None]*t[:,:,None]
   colors=pack(np.broadcast_to(t,liner.shape[:-1]),np.broadcast_to(np.round(weight[0]*49)/49,liner.shape[:-1]),np.where(s>=0,226,227))
   patch(h,liner,colors)
 # Shallow curved oral lining with individually rounded upper teeth.
 sx,sy=np.meshgrid(np.linspace(-25.4,25.4,35),np.linspace(-75,-54,14))
 patch(h,np.stack([sx,sy,-78.7+.013*sx*sx],-1),paint(sx,sy,225),flip=True)
 for side in (-1,1):
  for j,(start,end) in enumerate([(0,7.43),(7.43,13.64),(13.64,19.68),(19.68,24.4)]):
   t,vv=np.meshgrid(np.linspace(0,1,7),np.linspace(0,1,6))
   xx=(start+(end-start)*t)*side
   yy=(-64.26 if idx==5 else -65.28)+[0,.37,.18,.88][j]+.082*side+vv*8.+(.59+.18*j)*abs(2*t-1)**3
   zz=-84.28+.0147*xx*xx+.19*abs(2*t-1)**3+.39*abs(2*vv-1)**2
   patch(h,np.stack([xx,yy,zz],-1),pack(t,vv,230),flip=side==1)
 # Sculpt the helix, concha, lobe and antihelix as one graded patch.
 for side in (-1,1):
  a,r=np.meshgrid(np.linspace(0,2*pi,49),np.linspace(.003,1.,17))
  y=-6.+25.5*r*np.sin(a)
  z=-3.+14.*r*np.cos(a)*(1.+.12*np.sin(a))+.17*y
  helix=4.7*exp(-((r-.79)/.135)**2)
  ridge=3.66*exp(-((r-.43)/.144)**2)*(.5+.5*np.cos(a-.53))
  lobe=6.22*exp(-((y+24.)/8.)**2-((z+8.)/8.5)**2)
  fold=73.6+helix+ridge+lobe-10.*r**12+.219*(z+4.)
  x=side*fold
  # Soft lobule tucked into the jaw, with the lower quadrant curling
  # under. The helix does not end in a sharp forward-facing corner.
  taper=np.maximum(.0,-np.sin(a))**2*r**2
  x-=side*(1.4+1.18*taper)
  z-=1.6*taper
  # The lobule narrows into the cheek instead of ending in a square.
  x-=side*np.maximum(.0,-np.sin(a))**3*r**2*4.1
  shadow=.254+.5*exp(-((r-.79)/.15)**2)+.22*exp(-((r-.45)/.11)**2)
  shadow+=.403*exp(-((y+24.)/7.)**2)
  if idx in others.CLOSE:x,y,z,shadow=others.ear(side,y,z,r,a,fold)
  patch(h,np.stack([x,y,z],-1),pack(shadow,r,245),flip=side<0)
 return h

def cervical(idx):
 if idx in others.CLOSE:return others.cervical(idx)
 # Distributed jaw-to-clavicle rotation in portrait.gdshader. The basis and
 # normal both turn around the same anatomical pivot as the head.
 h=Shape('neck')
 ys=[451,466,488,512,531,548,568,591,620]
 angle,y=np.meshgrid(np.linspace(-pi,pi,81),np.linspace(451,620,52))
 def line(keys):return Spline(ys,keys)(y)
 width=line([71,59,50,44,40.6,39,40.4,46,49])
 radius=line([57,54,51,47,44,43,44,47,49])
 center=line([2,1,0,-4,-4,-3,-3,-5,-5])
 front=np.maximum(np.cos(angle),0.)
 x=width*np.sin(angle)
 z=center-radius*np.cos(angle)
 x*=1.-.053*exp(-((y-530.)/34.)**2)
 # Sternocleidomastoid, thyroid cartilage and submental junction.
 muscle=exp(-((abs(x)-13.-.282*(y-524))/8.1)**2-((y-536)/65)**2)*front
 hyoid=exp(-(x/13)**2-((y-528)/14)**2)*front
 z-=2.26*muscle+1.68*hyoid+front**4*exp(-((y-558)/20)**2)*4.
 # Broad connection under the chin. Extend the upper rings under
 # the mandible and fade the extension along each side of the throat.
 z-=front**2.8*line([0.,0.,0.,.36,3.15,14.,16.,7.,.0])
 z+=.29*front*exp(-((y-516+.002*x*x)/1.7)**2)
 if idx==5:
  from cranial import throat
  x,z=throat(x,y,z)
 occlusion=line([.345,.425,.556,.685,.636,.544,.434,.39,.28])
 occlusion+=.13*front-.085*front**3+.042*muscle
 patch(h,np.stack([x,y,z],-1),pack(occlusion,front,250),flip=True)
 return h
