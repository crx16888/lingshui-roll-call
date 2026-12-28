"""Winter hair. All guide curves use portrait-local millimetres, front = -Z.

Both meshes sit on the face node. Adjacent bundles share the same moving
surface down to the nape. A continuous undercoat supports the
individual curved fibres. The two shoulder falls move on the same rig.
"""
from functools import lru_cache
from math import cos, pi, sin
import numpy as np
from scipy.interpolate import CubicSpline
from sculpt import Shape, unit, c8


def _sheet(mesh, p, shade, cross, style, normal=None, veil=None):
    """RGBA8: octahedral fibre tangent, cross-fibre coordinate, style & value.
    Style zero is reserved for the RGB hair of the supporting cast.
    """
    m,n=p.shape[:2]
    tangent=unit(np.gradient(p,axis=0))
    if normal is None:
        normal=unit(np.cross(np.gradient(p,axis=1),tangent))
    # Most fibres point down. Fold the upper hemisphere over the edge.
    q=tangent[...,::2]/np.maximum(abs(tangent).sum(2,keepdims=True),1e-8)
    q=np.where(tangent[...,1:2]>0,(1-abs(q[...,::-1]))*np.where(q>=0,1,-1),q)
    col=np.empty((m,n,4))
    col[:,:,:2]=q*127.5+127.5
    col[:,:,2]=np.clip(cross,0,1)*255
    # The top twelve codes represent locally sparse growth. They carry
    # the amount of light reflected through the fine strokes at the temples.
    val=np.clip((shade-.32)*37,0,51)
    if veil is not None:
        val=np.where(veil>.041,51+np.clip(veil,0,1)*12,val)
    col[:,:,3]=style*64+val
    i=np.arange((m-1)*(n-1));i+=i//(n-1)
    tri=np.stack([[i,i+1,i+n],[i+1,i+n+1,i+n]],axis=-1).transpose(1,2,0).reshape(-1,3)
    mesh.raw((p.reshape(-1,3)[tri]*.001),np.rint(col).reshape(-1,4)[tri],unit(normal).reshape(-1,3)[tri])


# Each row starts along the part, travels over a temple or the crown,
# then turns down beside the ear. The last curve continues down the back.
U=np.array([0.,.09,.20,.32,.47,.66,.84,1.])
GUIDES=np.array([
 [[0,79,-76],[15,78,-81],[32,74,-80],[49,61,-73],[61,40,-63],[67,18,-56],[69,-4,-52],[71,-27,-51],[73,-47,-53]],
 [[0,99,-68],[15,102,-76],[35,95,-77],[54,82,-70],[66,62,-59],[74,35,-51],[77, 8,-45],[79,-23,-43],[79,-47,-44]],
 [[0,119,-50],[20,121,-61],[43,110,-62],[61,95,-57],[73,71,-47],[80,45,-40],[83,15,-37],[85,-17,-33],[85,-47,-31]],
 [[0,132,-27],[23,133,-36],[45,124,-41],[65,103,-38],[79,80,-27],[85,52,-22],[88,21,-18],[89,-12,-15],[90,-47,-11]],
 [[0,137,1],[22,137,-4],[46,128,-2],[67,110,-1],[80,86,6],[87,58,8],[90,22,11],[92,-13,16],[94,-47,23]],
 [[0,138,29],[20,137,33],[42,128,40],[61,113,45],[77,92,50],[85,62,54],[89,29,58],[89,-9,64],[89,-47,73]],
 [[0,128,55],[15,127,63],[29,118,76],[44,101,87],[54,83,93],[60,54,98],[62,25,103],[62,-11,105],[61,-47,110]],
 [[0,119,70],[0,115,79],[0,102,93],[0,86,104],[0,66,111],[0,39,116],[0,12,119],[0,-17,122],[0,-47,125]]],float)


@lru_cache(maxsize=1)
def _scalp():
    """Seat the optical edge of the scan on the articulated forehead.
    The long hair is restyled from the roots, not copied from the bun.
    """
    from pathlib import Path
    from scipy.interpolate import LinearNDInterpolator
    from features import head
    with np.load(Path(__file__).with_name('roots.npz')) as data:
        line=data['line'].astype(float)*.01
        dome=data['dome'].astype(float)*.01
    # Sample the actual registered skin. The first patch spans the forehead
    # continuously; the eye and mouth apertures are outside this rectangle.
    skin=head(5).batch[0][0].reshape(-1,3)*1000.
    skin=np.unique(skin[(skin[:,1]>20)&(skin[:,1]<113)&(skin[:,2]<-15)],axis=0)
    depth=LinearNDInterpolator(skin[:,:2],skin[:,2])
    x=np.linspace(-56.,56.,len(line))
    y=line[:,0]-2.  # same brow-to-crown registration as cranial.skull
    z=depth(x,y)
    # Depth in the colour transition includes fine hairs. Keep that
    # residual as a sub-millimetre lift and pin roots to the actual skin.
    z+=.54*np.tanh((-line[:,1]-z)*.36)
    return CubicSpline(x,np.stack([x,y,z],-1)),depth,dome


def _let_down(p,s):
    """Shen. Ventilate from the measured line; retain her natural arch and
    unequal temples even where a curtain of hair covers the original roots.
    """
    from scipy.ndimage import map_coordinates
    line,skin,dome=_scalp()
    # The seven-view depth map retains the convexity of the front hair and
    # temples. Discard rear samples above the bun, then let the lengths drop.
    q=p-[0.,22.,9.]
    norm=np.linalg.norm(q,axis=-1)
    x,y,z=q.transpose(2,0,1)
    a=np.rad2deg(np.arctan2(x,-z))
    e=np.rad2deg(np.arcsin(y/norm))
    r=map_coordinates(dome,[e/4.,(a+105.)/5.],order=3,mode='nearest')
    t=np.arange(9)[None,:]
    u=U[:,None]
    # Preserve clearance over the moving head and round the open part
    # smoothly into the crown. The fall at the back has no scan constraint.
    ker=np.clip((107.-abs(a))/22.,0.,1.)*np.clip((e+3.)/24.,0.,1.)
    ker*=np.clip((.61-u)/.16,0.,1.)*np.clip(u/.09,0.,1.)
    loft=9.+3.1*np.sin(t*.92+u*.32)+2.4*np.sin(u*5.8)
    p+=q*(.74*ker*np.clip(r+loft-norm,-7.,5.)/norm)[:,:,None]

    # A soft asymmetric front layer with a narrow part. The first few
    # knots take their height and front depth from this woman's actual edge.
    left=s<0
    if left:
        xx=[14.,-9.,-30.,-46.,-56.,-59.,-59.,-59.,-61.]
        yy=[0.,-8.6,-19.8,-29.,32.,13.,-5.,-27.,-47.]
        zz=[0.,9.3,11.,12.,-72.,-66.,-61.,-59.,-59.]
    else:
        xx=[14.,29.,40.,51.,58.,60.,61.,62.,65.]
        yy=[0.,-1.9,-8.2,-8.2,40.,18.,-5.,-28.,-47.]
        zz=[0.,8.5,10.3,12.3,-62.,-55.,-51.,-49.,-49.]
    front=np.array([xx,yy,zz]).T.copy()
    start=line(front[:4,0])
    front[:4,1]+=start[:,1]-np.array([5.1,4.,1.5,.0])
    front[:4,2]=-front[:4,2]+skin(front[:4,0],front[:4,1])
    front[0,2]=.72*front[0,2]+.28*start[0,2]-3.9
    delta=front-p[0]
    p+=delta[None,:,:]*np.exp(-(u/.143)**2)[:,:,None]
    # Keep both edges of the part on the same curve. Turn the outer
    # sweep above the cheek before it falls towards the collar.
    p[:,0,0]+=1.28*np.sin(u[:,0]*29.)
    p[:,:,0]+=s*1.34*np.sin(u*27.+t*1.18+s*.87)*np.sin(u*pi)
    p[:,:,1]+=(1.-u)*2.81*np.exp(-((t-1.62)/1.42)**2)*np.sin(pi*t/4)
    p[:,:,2]-=np.exp(-(u/.16)**2)*np.array([1.4,2.6,3.4,3.7,2.7,3.7,3.3,2.8,2.8])
    p[:,:,2]+=s*1.6*np.clip(t-4.,0.,1.)*np.exp(-(u/.24)**2)
    return p


def _guides(who,s):
    p=GUIDES.copy()
    t=np.arange(9)
    u=U[:,None]
    # Curve the root parting gradually towards the whorl. The asymmetric
    # front sweep ends at the two temples, leaving the crown in place.
    p[:,:,0]*=s
    part={0:2.65,5:14.,6:17.8}[who]
    p[:,:,0]+=(1.77*np.sin(u*35)+1.24*np.sin(u*46))*np.exp(-t*.84)
    p[:,:,0]+=part*(1.-u**1.4)*np.exp(-(t/2.38)**2)
    p[:,:,1]+=((3.6 if who==5 else 2.)*np.exp(-((t-1.8)/1.45)**2)
               +s*1.5*np.sin(t*.82))*(1-u)
    # Break up the rim where the long hairs of the crown meet the short
    # roots at the temples. The forward bundles part just above the brow.
    rim=np.exp(-(u/.192)**2)
    p[:,:,1]-=rim*np.array([3.1,2.,1.,.2,1.8,.5,0.,0.,0.])
    p[:,:,2]-=rim*np.array([2.,1.1,.5,.2,1.6,2.5,2.5,2.5,2.5])
    p[:,:,0]-=s*rim*np.array([0.,.0,.5,.4,1.2,2.,2.,2.5,2.5])
    if who==6:
        across=s<0
        influence=np.exp(-(u/.23)**2)
        p[:,:,1]+=(np.array([.0,-8,-13,-10,-6,-4,0,1,0]) if across else
                    np.array([0.,4,6,6,3,2,0,0,0]))*influence
        p[:,:,2]+=(np.array([0,-2,-4,-4,-6,-2,0,0,0]) if across else
                    np.array([3.,6,10,8,8,8,7,6,5]))*influence
    if who==5:
        p=_let_down(p,s)
    if who==6:
        # Keep the short side softly draped over the corner of the brow.
        p[:,:,1]-=np.array([5.,3.,3.,2.,0.,0.,0.,0.,0.])*rim
        p[:,:,2]-=np.array([3.,3.,2.,2.,2.,1.,0.,0.,0.])*rim
        p[:,:,0]+=(s*5*np.sin(u*pi)*np.clip((t-3)*.23,0,1))
        if s<0:
            # Continue the heavy side near the eyebrow, allowing the loose
            # front wisps to fall over the temple instead of the eyelid.
            p[:,:,0]+=np.array([0.,0.,1.,3.1,6.9,5.1,2.7,1.,0.])*rim
            p[:,:,1]-=np.array([0.,1.,.4,3.5,2.,1.,0.,0.,0.])*rim
            p[:,:,2]-=np.array([0.,.7,1.,2.,4.1,5.,4.,2.,1.])*rim
    if who==6 and s>0:
        # Tuck one side behind the ear. The lower stems then sit just
        # behind the earring rather than intersecting its metal hoop.
        h=np.clip(1.-u/.49,0,1)**1.23
        p[:,:,2]+=np.array([0.,0.,1.,3.,11.,33.,63.,68.,71.])*h
        p[:,:,0]-=s*h*np.array([0.,0.,0.,0.,0.,0.,2.,2.,.0])
        p[:,:,2]=np.maximum.accumulate(p[:,:,2]+np.arange(8)[:,None]*-.9,axis=0)+np.arange(8)[:,None]*.9
    if who==6:
        p[:,:,1]+=np.sin(t*.6+u*3)*np.clip(t*.42,0,2.0)
    if who==0:
        p[:,:,1]-=np.array([.8,1.8,2.,.86,1.,0.,0.,0.,0.])*rim
        p[:,:,2]-=np.array([1.,.6,.4,1.,2.,1.,0.,0.,0.])*rim
        p[:,:,0]-=s*np.array([0,0,0,0,1.6,2.8,2.5,1.8,.8])*rim
        # Pull the two long side curtains slightly inwards as they leave
        # the cheek. Keep the existing space for the scarf below the jaw.
        p[:,:,0]-=s*np.array([0.,0.,0.,0.,.5,1.,2.,1.4,.0])*np.exp(-(u/.17)**2)
        p[:,:,2]-=np.array([.0,.7,1.,.0,2.,2.5,2.3,1.8,1.])*rim
    return p


def _cut(who,s,front):
    """The nape splits around the coat. Upper control points are shared."""
    idx=np.arange(4) if front else np.arange(3,len(U))
    top=_guides(who,s)[idx]
    u=U[idx]
    r=(u-u[0])/(u[-1]-u[0])
    y=np.array([-67,-86,-101,-117,-127]) if who==6 else np.array(
        [-72,-99,-131,-166,-206,-251,-296,-342,-389,-438,-479])
    q=np.empty((len(r),len(y),3))
    for k,v in enumerate(r):
        start=top[k,-1]
        if who==6:
            # Graduated undercut rising toward one ear and the nape.
            x=abs(start[0])
            z=start[2]
            q[k,:,0]=s*x*np.array([1.017,1.012,.968,.914,.883])
            q[k,:,2]=z+np.array([.8,1.,-1,-4,-7])*np.sign(z)
            if front and s>0:q[k,:,2]+=np.array([.0,.0,-2,-5,-9])
            q[k,:,1]=y+np.linspace(.0,1.,len(y))*(3*sin(v*pi*2)+((14 if s>0 else 1)*(1-v) if front else 8*v))
        elif front:
            # Offset each side according to scarf thickness and shoulder
            # slope. The lower span follows the coat, then hangs free.
            if who==0:
                x=np.array([74,77,79,76,77,76,75,73,78,80,82])+v*np.array([18,25,31,36,41,42,40,41,34,30,30])
                z=np.array([-60,-78,-98,-105,-118,-129,-138,-147,-142,-139,-138])+v*np.array([37,36,28,27,29,31,25,29,27,24,24])
            else:
                # The depth changes fastest over the clavicle. A slight
                # outward kick at the very ends keeps the two sides distinct.
                x=np.array([63,62,59,58,55,55,56,55,52,54,59])+v*np.array([31,36,46,55,60,62,65,65,62,58,56])
                x+=s*np.array([1.,2.,2.8,3.,3.2,3.8,3.9,4.3,3.1,2.1,2.7])
                z=np.array([-60,-63,-68,-79,-94,-106,-119,-123,-119,-118,-115])+v*np.array([34,34,29,23,25,29,23,21,22,28,24])
            q[k,:,0]=s*x
            q[k,:,2]=z
            q[k,:,1]=y
        else:
            # Rear fan, keeping the centre seam closed. The cross section
            # flattens over the upper back following the coat envelope.
            a=1.-v
            angle=a*1.46
            sweep=np.sin(angle)
            x=sweep*np.array([98,108,119,131,136,136,135,133,129,125,122])
            z=np.cos(angle)*np.array([110,104,81,62,58,49,50,54,54,48,43])+np.array([22,42,75,100,104,113,115,114,112,117,122])
            # Blend into physical upper cross-section at the base of skull.
            x[:3]=x[:3]*[.17,.46,.86]+abs(start[0])*np.array([.83,.54,.14])
            z[:3]=z[:3]*[.28,.67,.93]+start[2]*np.array([.72,.33,.07])
            if who==5:
                x+=np.sin(a*3.7-y*.015+s*.53)*np.clip((-y-46)*.048,0,4.3)*a
                z+=np.cos(a*6-y*.014+s*.33)*np.clip((-y-65)*.041,0,4)*a
                z-=np.array([3,18,34,34,24,17,12,14,15,14,12])*(1.05-.14*v)
                x-=np.array([1.,3.,6.,4.,2.,0.,0.,0.,0.,0.,0.])*a
            if who==0:z-=np.array([1,2,1,9,11,11,10,11,11,11,11])
            q[k,:,0]=s*x
            q[k,:,1]=y
            q[k,:,2]=z
    return u,np.concatenate([top,q],axis=1)


class Swatch:
    """A ruled patch with a field of smooth normals to seat the outer fibres."""
    def __init__(self,who,s,front):
        self.who,self.sign,self.front=who,s,front
        u,guide=_cut(who,s,front)
        # Interpolate the whole scalp before selecting either branch. This
        # keeps the normals at the division continuous all the way to the ear.
        us=np.linspace(u[0],u[-1],129)
        p=CubicSpline(u,guide,axis=0)(us)
        p[:,:9]=CubicSpline(U,_guides(who,s),axis=0)(us)
        # The part opens gradually beneath the ear. Both panels share
        # the upper guide through the temple. Below that, round the bend
        # over a wide interval instead of pivoting at the jawline.
        r=np.linspace(0,1,129)[:,None]
        stations=np.arange(guide.shape[1],dtype=float)
        knots=np.sort(np.r_[stations,7.54,8.61])
        p=CubicSpline(stations,p,axis=1)(knots)
        h=knots[None,:]
        # Smooth in guide space. Compensate for the finer knot spacing
        # below the ear, preserving the drape and the scarf clearance.
        sigma=.91 if who==6 else 1.28
        weights=np.exp(-.5*((h-h.T)/sigma)**2)*np.gradient(knots)
        weights/=weights.sum(axis=1,keepdims=True)
        smooth=weights@p
        span=np.clip((h-5.)/2.2,.0,1.)*np.clip((14.-h)/2.3,.0,1.)
        if who==6:span=np.clip((h-5.)/2.4,.0,1.)*np.clip((13.-h)/2.,.0,1.)
        p[:,:,2]+=(smooth[:,:,2]-p[:,:,2])*span
        p[:,:,0]+=(smooth[:,:,0]-p[:,:,0])*span*.78
        # Each group turns a little earlier or later. The centre-back
        # seam and the lower ends of the two front falls stay in place.
        phase=r*(8.7 if front else 9.1)+s*.78
        turn=(.72*np.sin(phase)+.28*np.sin(2.41*phase+1.2))
        turn*=(11.1 if who!=6 else 7.2)*np.sin(r*pi)**.63
        p[:,:,1]+=turn*span*np.exp(-((h-9.3)/2.5)**2)
        t=np.linspace(0,guide.shape[1]-1,257)
        self.pos=CubicSpline(knots,p,axis=1)(t)
        if who==5:
            reveal=(1.36+.26*np.sin(us*67.)+.13*np.sin(us*117.))*(1.-us)**1.67
            self.pos[:,:,0]+=(s*reveal+.43*np.cos(us*97.+.41))[:,None]*np.exp(-(t/.61)**2)
        # Small variations shared by all tiers. Tip motion is spatially
        # correlated, instead of tapering every group to parallel needles.
        k=np.clip((t[None,:]-guide.shape[1]+6.)/5.,0,1)
        if who==6:
            k=np.clip((t[None,:]-guide.shape[1]+5.)/4.,0,1)
        wiggle=(1.07 if who==6 else 3.8)*k**1.36
        flutter=wiggle*np.sin(18*r+6*k+s*.93)
        self.pos[:,:,0]+=flutter*s
        self.pos[:,:,2]+=wiggle*np.sin(22*r+7*k)
        # A corrugated foundation gives the surface several overlapping
        # scales of flow, with all offsets disappearing at the centre seam.
        t01=t[None,:]/(guide.shape[1]-1)
        edge=np.minimum(np.sin(r*pi)*4.,1.)
        wave=edge*np.minimum(t01*8.,1.)*(1-.68*k)
        n0=unit(np.cross(np.gradient(self.pos,axis=0),np.gradient(self.pos,axis=1)))*s
        bulge=wave*(1.59*np.sin(19*r+3*t01+s*.8)+.74*np.sin(38*r+9*t01))
        self.pos+=n0*bulge[:,:,None]
        n=unit(np.cross(np.gradient(self.pos,axis=0),np.gradient(self.pos,axis=1)))*s
        ease=np.exp(-((t[None,:]-9.1)/3.6)**4)
        self.up=unit(n+(n0-n)*(.51*ease)[:,:,None])
        # Keep the width perpendicular to the flow when adjacent bends
        # differ in height. Measuring the diagonal gives thick flat bars.
        across=np.gradient(self.pos,axis=0)
        axis=unit(np.gradient(self.pos,axis=1))
        across-=axis*np.sum(across*axis,axis=2,keepdims=True)*ease[:,:,None]
        self.scale=unit(across)
        self.distance=np.maximum(22.,np.linalg.norm(across*128,axis=2))
        self.code={0:1,5:2,6:3}[who]

    def get(self,field,u,t):
        x=np.clip(u*128,0,127.9999);y=np.clip(t*256,0,255.9999)
        i=x.astype(int);j=y.astype(int)
        a=x-i;b=y-j
        if field.ndim==3:a=a[...,None];b=b[...,None]
        return ((field[i,j]*(1-a)+field[i+1,j]*a)*(1-b)+
                (field[i,j+1]*(1-a)+field[i+1,j+1]*a)*b)

    def hem(self,u):
        # The largest changes in length are shared between neighbours.
        # Smaller waves split each tier into staggered, tapered points.
        s=self.sign
        locks=np.sin(u*13+1.43*s)*.011+np.sin(u*25+1.23*s)*.007
        if self.who==6:return .965+.012*np.sin(4.6*u+s)+locks
        if self.front:
            if self.who==0:
                return (.873 if s<0 else .81)-.036*u+.021*np.sin(5.9*u+s*.65)+locks
            return (.921 if s<0 else .902)-.044*u+.029*np.sin(5.2*u+s*.6)+locks
        return .863+.092*np.sin(u*1.57)+.011*np.sin(11*u+s*.97)+locks

    def body(self,g):
        # Dark interstitial layer. Its softened edge is staggered above
        # the longest wisps, so no solid plane appears across the ends.
        u=np.linspace(0,1,18 if self.front else 34)[None,:]
        t=np.linspace(0,1,31 if self.who!=6 else 29)[:,None]
        end=self.hem(u)-.036-.004*np.cos(55*u)
        t=t*np.minimum(end,.97)
        if self.front:
            brow=np.exp(-((t-.1)/.14)**2)
            u=u+.005*brow*np.maximum(.0,1.-u/.2)
        p=self.get(self.pos,u,t)
        n=self.get(self.up,u,t)
        p-=n*(1.36+1.81*np.sin(t*3))[:,:,None]
        if self.front:p[:,:,2]-=.62*brow*np.maximum(.0,1.-u/.097)
        tone=.722+.046*np.sin(76*u+t)+.024*np.cos(144*u-3*t)
        veil=None
        if self.front:
            veil=.185*brow*np.maximum(.0,1.-u/.089)
        _sheet(g,p,tone,.05+.87*u+0*t,self.code,n,veil)

    def fibres(self,g,rng):
        many=20 if self.front else 34
        long=self.who!=6
        # Broad convex clumps, wispy striations and a few free hairs have
        # independent tip lengths. Offsets are evaluated in the moving frame.
        for tier,number in enumerate((many,2*many,17 if self.front else 25)):
            steps=(33,21,19)[tier] if long else (29,20,18)[tier]
            count=(4,3,2)[tier]
            w=np.linspace(-1.,1.,count)[None,:]
            for i in range(number):
                u0=(i+rng.uniform(.19,.81))/number
                if tier==0 and i==0:u0=.08/number
                if tier==0 and i==number-1:u0=1-.08/number
                phase=rng.uniform(.0,2*pi)
                begin=rng.uniform(.0,.27) if tier==2 else .0
                end=min(.998,self.hem(u0)+rng.uniform(-.026,.017)+.004*tier)
                t=np.linspace(begin,end,steps)
                v=(t-begin)/(end-begin)
                # Spend more of the existing vertices on the roots and
                # crown where the curvature is greatest.
                t-=(.041 if long else .023)*np.sin(v*pi)
                # Keep the same budget. Move two of the lower, straighter
                # samples toward the cheek and shoulder at the main turn.
                if long:
                    region=(t-.468)/.13
                    t-=.045*region*np.exp(-region*region)
                v=(t-begin)/(end-begin)
                fade=np.sin(pi*v)
                drift=(.38 if tier==0 else 1.16)*np.sin(t*7+phase)*fade/many
                drift+=.014*np.sin(t*11+u0*13)*fade
                u=np.clip(u0+drift,.0,1.)
                # A handful of locks travel a little across the part and
                # are pulled straight by their own weight beyond the ear.
                if tier==1 and i%5==1:
                    u=np.clip(u+.043*np.sin(2*pi*v+.82)*fade,.0,1.)
                # Protect the part from a sharp straight seam. Alternate
                # the direction of a few roots and vary their point of lift.
                p=self.get(self.pos,u,t)
                bend_zone=np.exp(-((p[:,1]+68.)/66.)**2)
                p[:,1]+=bend_zone*(2.7+.8*tier)*sin(phase)
                early=np.exp(-(t/.052)**2)
                along=(u+(0. if self.front else 1.))*38.2
                disturbance=1.3*np.sin(2.8*along)+.91*np.cos(3.9*along)+1.4*cos(phase)
                p[:,0]+=early*disturbance*(.58 if self.who==5 else 1.)
                p[:,1]+=early*(.77*np.sin(along*3.32+phase)+.56*cos(phase*2))
                if self.front:
                    # The first groups are sparse against the skin. Their
                    # neighbours sit higher and gradually bury the fine roots.
                    use=np.exp(-((t-.092)/.131)**2)*np.exp(-(u/.089)**2)
                    p[:,1]+=use*(.36+1.05*np.sin(t*43+phase)+.57*cos(phase))
                    p[:,2]+=use*(.42+.32*cos(phase))
                n=unit(self.get(self.up,u,t))
                lateral=unit(self.get(self.scale,u,t))
                # End groups fall into clusters in place of a comb-cut hem.
                free=np.clip((v-.69)/.31,0,1)
                drift_mm=(4.2+1.4*tier)*np.sin(13*u0+4.7*free+.60*phase)*free**1.54
                # Preserve a few broad sweeps separated into smaller
                # tufts and reduce over-uniform coverage at the outline.
                sweep=(5.9 if self.front else 8.6)*np.sin(18*u0+2.7*t+self.sign*.4)
                bend=free*free*(3.-2.*free)
                drift_mm+=sweep*bend
                if self.who==6:drift_mm*=.43
                p+=lateral*drift_mm[:,None]+n*((1.87 if self.who==6 else 3.85)*np.sin(22*u0+phase*.56)*free**1.41)[:,None]
                taper=np.clip((1.-v)/(.142 if tier==0 else .104),.015,1.)**.69
                weight=np.clip(t*32,0,1)
                if tier==0:
                    distance=self.get(self.distance,u,t)
                    width=np.clip(distance/many*.921,2.43,7.7)*rng.uniform(.93,1.12)
                    height=rng.uniform(1.72,3.2)*(1+.23*np.sin(13*t+phase))
                    lift=height*.41-.66
                    base=rng.uniform(.87,1.15)
                elif tier==1:
                    width=rng.uniform(.54,1.92)
                    height=rng.uniform(.34,1.11)*(1+.2*np.sin(14*t+phase))
                    lift=2.27+1.24*np.sin(t*11+phase)
                    base=rng.uniform(.78,1.31)
                else:
                    width=rng.uniform(.28,.68)
                    height=.1+0*t
                    lift=1.55+fade*(1.8+2.49*np.sin(t*9+phase))
                    base=rng.uniform(.85,1.48)
                # Feather the part into adjoining roots. Use a gently rounded
                # transverse profile rather than cylindrical rope highlights.
                if self.front and tier==0:width*=1.-.26*use
                scale=np.maximum(.031,taper*width)
                puff=(height[:,None]*(1-w*w)*.89+lift[:,None])*(.36+.64*taper[:,None])
                offset=weight[:,None]*puff-1.33*(1.-weight[:,None])
                if tier!=0:offset-=np.exp(-v[:,None]*29)*2
                vtx=p[:,None,:]+lateral[:,None,:]*(scale[:,None]*w)[:,:,None]
                vtx+=n[:,None,:]*offset[:,:,None]
                roll=(.215+.094*np.sin(13*t+phase))*(1.-.38*bend_zone)
                normals=unit(n[:,None,:]+lateral[:,None,:]*(w*roll[:,None])[:,:,None])
                tone=(base*(1.048-.175*w*w+.052*w*np.cos(t[:,None]*5+phase))
                      *(.74+.26*weight[:,None])*(.946+.072*np.cos(t[:,None]*10+phase)))
                tone+=(.942-tone)*(.53*bend_zone[:,None])
                # Cross-fibre phase is measured in the bundle's frame. It
                # remains attached through a head turn or a brush of wind.
                cross=rng.uniform(.09,.91)+w*np.mean(scale)*.0046
                veil=None
                if self.front:
                    veil=use[:,None]*(.146+.073*np.sin(phase+t[:,None]*34))*(1.-.69*w)
                # Thin secondary tufts can use an interpolated curved normal.
                # Two edges are enough there. Keep the thicker ones rounded.
                if tier==1 and width<1.12:
                    _sheet(g,vtx[:,::2],tone[:,::2],cross[:,::2],self.code,normals[:,::2],veil[:,::2] if self.front else None)
                else:
                    _sheet(g,vtx,tone,cross,self.code,normals,veil)


def _thread(g,path,width,style,shade,seed,samples=20,tip=True,soft=.0):
    """Fine hairs need a closed section. Flat strips vanish at the cheek."""
    u=np.linspace(0,1,samples)
    knots=np.r_[0.,np.cumsum(np.sqrt(np.linalg.norm(np.diff(path,axis=0),axis=1)))]
    p=CubicSpline(knots/knots[-1],path)(u)
    directions=unit(np.gradient(p,axis=0))
    # Parallel transport avoids twists where the lock tips inward.
    axis=unit(np.cross(directions[0],[.22,.37,1.]))
    side=[]
    for d in directions:
        axis=unit(axis-d*np.dot(axis,d))
        side.append(axis)
    side=np.asarray(side)
    n=unit(np.cross(directions,side))
    w=np.linspace(0.,2*pi,4)[None,:]
    radial=side[:,None,:]*np.cos(w)[:,:,None]+n[:,None,:]*np.sin(w)[:,:,None]
    taper=(.63+.37*np.sin(pi*u))*np.clip((1-u)/(.32 if tip else .19),.03,1.)
    puff=1.12*width*taper[:,None,None]
    veil=None if soft==.0 else soft*(1.-np.clip(u[:,None]-.2,0.,1.))
    if style==2 and soft>.0:
        veil=soft*(.82+.16*np.cos(2*pi*u[:,None]))
    _sheet(g,p[:,None,:]+radial*puff,shade*(.92+.14*np.sin(w)),seed+.008*width*np.cos(w),style,radial,veil)


def _fringe(g,who,s,rng):
    """A short irregular fringe, temple hairs, and a few longer wisps."""
    guide=_guides(who,s)[0]
    style={0:1,5:2,6:3}[who]
    for i in range(32):
        # Starting each hair in the same spot makes an artificial dark
        # stripe. Distribute the roots along the hairline as well.
        first=int(rng.integers(0,3))
        last=int(rng.integers(first+3,8))
        path=guide[first:last].copy()
        m=len(path)
        a=np.linspace(0,1,m)
        path[:,0]+=s*np.sin(a*pi)*rng.uniform(-4.1,3.1)
        path[:,1]-=rng.uniform(1.,7.9)*np.sin(a*pi*.89)
        path[:,2]-=np.sin(a*pi*.85)*rng.uniform(2.,5.)
        # Scatter roots moderately along the part, and let an occasional
        # fine stroke drift lower over the forehead before joining the rest.
        if first==0 and m>=4 and i%3==0:
            path[1:3,1]-=np.array([3.2,4.6])*(.81+.15*sin(i))
            path[1:3,2]-=np.array([2.5,2.6])
        path[0,2]+=2
        path[0,0]+=rng.uniform(-2.,1.)*s
        path[-1,1]-=rng.uniform(2,7)
        path[1:]+=rng.uniform(-.68,.68,(m-1,3))
        _thread(g,path,(rng.uniform(.19,.43) if who==5 else rng.uniform(.122,.34)),style,rng.uniform(.77,1.28),rng.uniform(.05,.95),11,soft=.31 if who==5 else .19)
    tucked=who==6 and s>0
    for i in range(2 if who==5 else 9):
        # The fine temple tendrils grow out of the front layer, clear of
        # the cheek. Stagger the bend to avoid an outline of parallel lines.
        slip=i/9 if who!=5 else .56+.32*i
        x=(59 if who==5 else 64)+slip*9
        y=-69-31*slip-7*sin(i)
        if who==6:y+=26
        curl=(1.42 if who==5 else 2.2)*cos(i*.88)
        path=np.array([guide[2],guide[3],guide[4],
            [s*(x-2),20,-61+slip*11],[s*x,-10,-59+slip*11],
            [s*(x+curl),-30,-64+slip*10],
            [s*(x+curl+.7),-53,-64+slip*11],
            [s*(x+7+curl),y,-60+slip*10]])
        path[0,2]+=4
        path[1:4,2]-=rng.uniform(2.,4.)
        if who==5:
            path[3:,2]-=np.array([3.,5.,4.,5.,8.])
            path[3:,0]-=s*np.array([4.3,5.9,5.6,4.1,3.4])
            path[3:,2]-=np.array([6.,5.,5.,4.,3.])
        if who==6:
            path[-1,2]+=12.;path[-1,0]-=s*7.
        if tucked:
            path[2:]=np.array([[57.+slip*4,42,-60+slip*5],
                              [62.+slip*6,25,-52+slip*7],[66.+slip*7,11,-46+slip*9],
                              [68.+slip*7,-5,-43+slip*12],[68.+slip*6,-19,-41+slip*15],
                              [65.+slip*8,-44+slip*17,-43+slip*16]])
        path[1:]+=rng.uniform(-.57,.57,(len(path)-1,3))
        _thread(g,path,rng.uniform(.17,.46),style,rng.uniform(.76,1.44),rng.uniform(.06,.94),20,soft=.15)


def _regrowth(g,s,rng):
    """Root arcs from the measured skin/hair junction to the visible bangs.
    Tiny strokes emerge irregularly at the temple, broad groups sweep down
    beside the cheek. They share the same bound mesh as the long falls.
    """
    line,skin,_=_scalp()
    arc=CubicSpline(np.arange(9),_guides(5,s)[0])
    for i in range(45):
        u=(i+rng.uniform(.06,.94))/45.
        anchor=line(14.+u*(s*54.-14.))
        anchor[1]-=rng.uniform(-1.4,3.6)
        anchor[2]=skin(*anchor[:2])+.82
        v=np.interp(u,[0.,.32,.75,1.],[.0,1.,2.3,3.6])
        if s>0:v*=.815
        v+=rng.uniform(.0,.53)
        arch=arc(v+np.array([.13,.52,.97,1.45,2.12]))
        path=np.vstack([anchor,arch])
        path[1]=.48*anchor+.52*arch[0]
        path[1,2]=skin(*path[1,:2])-rng.uniform(.24,2.)
        path[2:4,1]-=rng.uniform(.5,4.85)
        path[2:4,2]-=rng.uniform(.5,2.)
        path[3:,1]+=np.array([.4,2.,3.5])
        path[-1,2]+=4.3
        _thread(g,path,rng.uniform(.095,.24),2,rng.uniform(.71,1.11),
                rng.uniform(.05,.95),10,soft=rng.uniform(.19,.61))
    # Fine flyaway clusters cross just one brow corner. Leave the eyes
    # clear at wide and narrow focal lengths and at the extremes of gaze.
    if s<0:
        strand=np.array([[7.,82.,-70.],[-6.,70.,-86.],[-22.,51.,-92.],
            [-34.,38.,-88.],[-45.,25.,-81.],[-51.,15.,-75.],[-56.,-9.,-69.],
            [-67.,-33.,-65.],[-70.,-50.,-60.]])
    else:
        strand=np.array([[16.,82.,-70.],[28.,70.,-81.],[40.,59.,-78.],
            [48.,45.,-73.],[52.,28.,-70.],[53.,12.,-67.],[55.,-9.,-64.],
            [59.,-30.,-65.],[65.,-57.,-63.]])
    for i in range(7 if s<0 else 5):
        count=9-i%4
        path=strand[:count].copy()
        v=np.linspace(0.,1.,count)
        edge=np.sin(v*pi*.78)
        path[:,0]+=s*edge*(2.9+4.71*cos(i*1.74)+np.sin(8*v+i*.76)*2.29)
        path[:,1]+=v*(8.*cos(i*.84)+4.*sin(i*.6))
        path[:,2]+=edge*3.5*sin(i*1.27)
        path[-1,0]+=s*1.9*sin(i)
        _thread(g,path,rng.uniform(.31,.49),2,rng.uniform(.81,1.15),
                rng.uniform(.05,.95),18,soft=rng.uniform(.29,.53))


def _roots(g,who,s,rng):
    """Short hairs connect the skin to the swept edge of the part.
    Approximate only the forehead section of the skull, in millimetres.
    """
    style={0:1,5:2,6:3}[who]
    if who==5:return _regrowth(g,s,rng)
    arc=CubicSpline(np.arange(9),_guides(who,s)[0])
    for i in range(45):
        q=.03+(i+rng.uniform(.05,.95))*.097
        length=rng.uniform(.52,1.42)
        path=arc(q+length*np.array([0.,.18,.44,.84,1.21]))
        path[:3,1]-=np.array([1.,.75,.32])*rng.uniform(1.1,6.1)
        path[:3,0]-=s*np.array([1.,.72,.44])*rng.uniform(.1,3.2)
        path[2:,1]+=np.array([1.2,2.4,4.1])
        x,y=path[:3,:2].T
        profile=[7.,26.,43.,64.,82.,99.]
        width=np.interp(y,profile,[72.,71.,72.,74.,72.,63.])
        f=np.interp(y,profile,[82.,85.,86.,82.,72.,58.])
        b=np.interp(y,profile,[100.,101.,99.,94.,85.,71.])
        skin=.5*(b-f)-.5*(f+b)*np.maximum(.0,1.-(x/width)**2)**.395
        path[:3,2]=np.minimum(skin+np.array([.86,-1.,-1.3]),
                              path[:3,2]+np.array([100.,3.,.32]))
        path[-2,2]-=rng.uniform(.9,3.1)
        path[-1,2]+=2.1
        _thread(g,path,rng.uniform(.115,.32),style,rng.uniform(.71,1.11),rng.uniform(.05,.95),7,soft=rng.uniform(.16,.59))


def _part(g,who,rng):
    """Shadow in the part, with stray hairs lifting out and crossing it."""
    style={0:1,5:2,6:3}[who]
    u=np.linspace(.0,1.,40)
    axis=CubicSpline(U,_guides(who,-1)[:,0],axis=0)(u)
    # The part follows the curve of the skull, not a screen-space line.
    out=unit(np.cross(np.gradient(axis,axis=0),[1.,0,0]))
    l=np.linspace(-1.,1.,7)[None,:]
    p=axis[:,None,:]+np.array([1.,0.,0.])*(l*6)[:,:,None]
    p-=out[:,None,:]*(1.46+.92*l*l)[:,:,None]
    p[:,:,0]+=(.83*np.sin(u*29)+.52*np.sin(u*53))[:,None]
    p[:3,:,1]+=np.array([1.7,.7,.0])[:,None]
    p[:3,:,2]-=np.array([.95,.36,.0])[:,None]
    veil=None
    if who==5:
        veil=.45*np.exp(-(l*3.1)**2)*(1.-u[:,None])**1.21
    _sheet(g,p,.72+.31*np.exp(-l*l*7),.14+l*.03,style,out[:,None,:]+0*p,veil)
    for i in range(35):
        side=1 if i%2 else -1
        v=rng.uniform(.015,.895)
        points=CubicSpline(U,_guides(who,side),axis=0)(v)[:rng.integers(3,6)]
        n=unit(CubicSpline(u,out)(v))
        points[0,0]-=side*rng.uniform(.61,5.2)
        points[0]-=n*(1.91 if who==5 else 1.33)
        q=np.linspace(0,1,len(points))
        points+=n[None,:]*(rng.uniform(2.3,6.1)*np.sin(pi*q))[:,None]
        points[1:]+=rng.uniform(-2.,2.,(len(points)-1,3))
        points[-1]-=n*1.9
        _thread(g,points,rng.uniform(.164,.36),style,rng.uniform(.78,1.56),rng.uniform(.05,.94),12)


def _fold(g,swatches,rng):
    """Thin crossing wisps between the two shoulder falls. Follow the
    actual seam instead of driving opaque tubes through the nape."""
    # Keep the 25 x 12 random draws of the original nape for matching
    # partings and hairlines. Only six wisps remain visible at this scale.
    seeds=rng.random((25,12))
    for swatch in swatches:
        for i in range(3):
            variation=seeds[i*4+(13 if not swatch.front else 0)]
            rear=not swatch.front
            u0=.011+.024*i
            v=np.linspace(0.,1.,14)
            t=np.linspace(.277+variation[0]*.032,.641+.021*i,len(v))
            u=np.full_like(v,u0 if rear else 1.-u0)
            p=swatch.get(swatch.pos,u,t)
            n=swatch.get(swatch.up,u,t)
            a=swatch.get(swatch.scale,u,t)
            arch=np.sin(v*pi)**1.76
            p+=a*((-1. if rear else 1.)*arch*(5.5+2.5*i))[:,None]
            p+=n*(arch*(3.8+1.35*i)-2.55)[:,None]
            p[:,1]+=arch*(variation[1]*14.-7.)
            _thread(g,p,.183+.086*i,swatch.code,.84+.31*variation[2],.13+.77*variation[3],13)


def _nape(g,s):
    """A few inner lengths follow the rise of the shoulder seam.
    Work in the same moving frame as the outer curtain.
    """
    rng=np.random.default_rng(327+s)
    y=np.array([-39.,-70.,-101.,-138.,-168.,-206.,-245.])
    x=np.array([85.,90.,92.,105.,123.,133.,132.])
    z=np.array([21.,21.,32.,51.,79.,98.,113.])
    t=np.linspace(0.,1.,len(y))
    for i in range(11):
        wing=np.sin(t*pi)
        xx=x-wing*rng.uniform(5.,22.)
        zz=z+wing*(rng.uniform(-6.,10.)+3.*np.sin(5.*t+i))
        path=np.stack([s*xx,y,zz],-1)
        _thread(g,path,rng.uniform(.18,.46),2,rng.uniform(.63,.9),rng.uniform(.05,.95),15)


def _flyaways(g,swatch,rng):
    """Release a few strands from the outside of the cut at the shoulder."""
    for i in range(8):
        t0=rng.uniform(.18,.36)
        t1=rng.uniform(.48,.88)
        t=np.linspace(t0,t1,10)
        u0=rng.uniform(.012,.15) if i<4 else rng.uniform(.55,.96)
        if not swatch.front:u0*=.83
        u=np.full_like(t,u0)
        p=swatch.get(swatch.pos,u,t)
        n=swatch.get(swatch.up,u,t)
        a=swatch.get(swatch.scale,u,t)
        v=np.linspace(0.,1.,len(t))
        roll=np.sin(pi*v)
        bend=roll*(1.+.24*np.sin(10*v+i))
        p+=n*(roll*rng.uniform(6.1,14.8)-3.4)[:,None]
        p+=a*(bend*((-1. if i<4 else 1.)*rng.uniform(3.2,10.)))[:,None]
        _thread(g,p,rng.uniform(.169,.33),swatch.code,rng.uniform(.84,1.41),
                rng.uniform(.05,.95),12)


def _loose(g,who,s,rng):
    """Tapered hairs lifting slightly away from the silhouette. They are
    rooted below the surface, then settle back in among the long strands."""
    style={0:1,5:2,6:3}[who]
    for i in range(8):
        outer=i>=4
        u=rng.uniform(.24,.58) if outer else rng.uniform(.063,.18)
        if who==6 and s==1:u+=.089
        start=2 if outer else 1
        path=CubicSpline(U,_guides(who,s),axis=0)(u)[start:].copy()
        v=np.linspace(.0,1.,len(path))
        wing=np.sin(v*pi)
        off=rng.uniform(4.3,10.9)*(1.+.21*np.cos(v*pi*2.+i))
        path[:,0]+=s*(off*wing-1.63)
        path[:,1]+=wing*2.6*cos(i*1.49)
        path[:,2]-=(3.71+2.22*sin(i))*wing
        path[-1,0]-=s*1.4
        _thread(g,path,rng.uniform(.121,.248),style,rng.uniform(.92,1.41),rng.uniform(.07,.93),13)


def _strays(g,who,s,rng):
    """Short strands cross the front of the part. On the bob, leave a
    few curled tips past the cut line, especially under the exposed ear."""
    style={0:1,5:2,6:3}[who]
    first=_guides(who,s)
    for i in range(5):
        v=rng.uniform(.006,.056)
        points=CubicSpline(U,first,axis=0)(v)[:4]
        points[0,0]-=s*rng.uniform(1.6,3.9)
        points[0,1]-=rng.uniform(.25,2.28)
        points[0,2]-=rng.uniform(.21,2.23)
        points[1:3,2]-=rng.uniform(2.1,4.6)
        points[1:3,1]+=rng.uniform(-2.3,1.8)
        _thread(g,points,rng.uniform(.133,.276),style,1.,rng.uniform(.16,.85),8,soft=.21)
    if who==6:
        for front in (True,False):
            u,guide=_cut(who,s,front)
            interpolated=CubicSpline(u,guide,axis=0)
            for i in range(17):
                v=u[0]+(u[-1]-u[0])*(i+rng.uniform(.08,.92))/17.
                points=interpolated(v)[-7:]
                bend=np.linspace(-.17,1.,len(points))
                points[:,0]+=s*(rng.uniform(5.,10.)*np.sin(bend*pi*.87)-2.76)
                points[:,2]+=rng.uniform(-5.,5.)*np.sin(bend*pi*.8)
                points[:,1]+=rng.uniform(-2.1,12.5)*bend**2
                _thread(g,points,rng.uniform(.172,.394),style,rng.uniform(.89,1.32),rng.uniform(.06,.94),10)


def _supporting(idx):
    """Retain the simpler cuts of the four background characters."""
    g=Shape('hair')
    col={1:'221d20',2:'1a171c',3:'1e1a1b',4:'1e181a'}[idx]
    g.ball((0,.073,.025),(.081,.066,.091),col,n=38,rings=22)
    g.ball((0,.039,.048),(.083,.097,.068),col,n=36,rings=20)
    for s in [-1,1]:
        g.ball((.071*s,.043,.004),(.011,.049,.056),col,n=20,rings=13,rot=(0,0,-s*6.))
    if idx==1:
        rng=np.random.default_rng(423)
        v=np.linspace(0,1,12)
        ang=np.linspace(0,2*pi,9)[None,:]
        for x in np.linspace(-76,76,32):
            z=-88+40*abs(x/76.)**2
            ht=59+10*cos((x+76)*pi/152)+rng.uniform(-5,6)-abs(x/76.)**4*32-18*np.exp(-((x+37)/24)**2)
            p=CubicSpline(np.linspace(0,1,4),[(x*.6+31,125,19),(x*.82+31,111,z*.6),
                                               (x*.94+12.4,87,z),(x,ht,z-4)])(v)
            tang=unit(np.gradient(p,axis=0))
            normal=unit(np.cross(tang,[1.,0.,0.]))
            side=unit(np.cross(normal,tang))
            w=np.interp(v,[0,1/3,2/3,1],[8,12,12,.3])
            d=np.interp(v,[0,1/3,2/3,1],[4,7,7,.2])
            verts=p[:,None,:]+side[:,None,:]*(w[:,None]*np.cos(ang))[:,:,None]+normal[:,None,:]*(d[:,None]*np.sin(ang))[:,:,None]
            _sheet(g,verts,1.,.5,0)
            xyz,n,colors=g.batch[-1]
            g.batch[-1]=(xyz,n,np.broadcast_to(c8(col)*rng.uniform(.9,1.66),colors.shape))
    if idx==4:g.ball((0,.042,.121),(.057,.052,.05),col,n=24,rings=15)
    return [g]


def hair(idx):
    if idx not in (0,5,6):return _supporting(idx)
    rng=np.random.default_rng(48291+idx)
    front=Shape('hair')
    back=front if idx==6 else Shape('locks')
    for s in (-1,1):
        edges=[]
        for section,g in [(True,front),(False,back)]:
            swatch=Swatch(idx,s,section)
            edges.append(swatch)
            swatch.body(g)
            swatch.fibres(g,rng)
            if idx==5:_flyaways(g,swatch,np.random.default_rng(487+s*2+section))
        if idx==5:_nape(back,s)
        _fringe(front,idx,s,rng)
        if idx!=6:_fold(front,edges,rng)
    _part(front,idx,rng)
    for s in (-1,1):_roots(front,idx,s,rng)
    for s in (-1,1):_loose(front,idx,s,rng)
    for s in (-1,1):_strays(front,idx,s,rng)
    return [front] if idx==6 else [front,back]
