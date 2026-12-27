"""Winter hair. All guide curves use portrait-local millimetres, front = -Z.

Both meshes sit on the face node. Adjacent bundles share the same moving
surface down to the nape. The shorter, camera-facing layers are laid over
a continuous undercoat, not a set of overlapping ellipsoids.
"""
from math import cos, pi, sin
import numpy as np
from scipy.interpolate import CubicSpline, PchipInterpolator
from sculpt import Shape, unit, c8


def _sheet(mesh, p, shade, cross, style, normal=None):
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
    col[:,:,3]=style*64+np.clip((shade-.32)*37,0,63)
    i=np.arange((m-1)*(n-1));i+=i//(n-1)
    tri=np.stack([[i,i+1,i+n],[i+1,i+n+1,i+n]],axis=-1).transpose(1,2,0).reshape(-1,3)
    mesh.raw((p.reshape(-1,3)[tri]*.001),np.rint(col).reshape(-1,4)[tri],normal.reshape(-1,3)[tri])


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


def _guides(who,s):
    p=GUIDES.copy()
    t=np.arange(9)
    u=U[:,None]
    # Deeper side parts for the waves and the bob. The hair goes across
    # the brow rather than rotating the whole wig around the head.
    p[:,:,0]*=s
    part={0:2.3,5:15.,6:21.}[who]
    p[:,:,0]+=(1.33*np.sin(u*33)+.64*np.sin(u*46))*np.exp(-t*.84)
    p[:,:,0]+=part*(1-u**2)*np.exp(-(t/2.58)**2)
    p[:,:,1]+=((3.6 if who==5 else 2.)*np.exp(-((t-1.8)/1.45)**2)
               +s*1.5*np.sin(t*.82))*(1-u)
    # Fill the root crease with a lifted, staggered sweep over the temples.
    if who in (5,6):
        across=s<0
        influence=np.exp(-(u/.23)**2)
        p[:,:,1]+=(np.array([.0,-8,-13,-10,-6,-4,0,1,0]) if across else
                    np.array([0.,4,6,6,3,2,0,0,0]))*influence
        p[:,:,2]+=(np.array([0,-2,-4,-4,-6,-2,0,0,0]) if across else
                    np.array([3.,6,10,8,8,8,7,6,5]))*influence
    if who==5:
        p[:,:,0]+=s*np.sin(t*.74-.2)*(-4.3)*np.sin(u*pi)*np.minimum(t*.5,1.)
        p[:,:,2]-=np.sin(t*.81+u*2)*np.sin(u*pi)*3.75

        p[:,:,1]+=np.sin(t*.56)*3.3*(1-u)
    if who==6:
        p[:,:,0]+=(s*5*np.sin(u*pi)*np.clip((t-3)*.23,0,1))
    if (who==5 and s<0) or (who==6 and s>0):
        # Tuck one side behind the ear. The lower stems then sit just
        # behind the earring rather than intersecting its metal hoop.
        h=np.clip(1.-u/.49,0,1)**1.23
        p[:,:,2]+=np.array([0.,0.,1.,3.,11.,33.,63.,68.,71.])*h
        p[:,:,0]-=s*h*np.array([0.,0.,0.,0.,0.,0.,2.,2.,.0])
        p[:,:,2]=np.maximum.accumulate(p[:,:,2]+np.arange(8)[:,None]*-.9,axis=0)+np.arange(8)[:,None]*.9
    if who==6:
        p[:,:,1]+=np.sin(t*.6+u*3)*np.clip(t*.42,0,2.0)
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
            q[k,:,0]=s*x*np.array([1.03,1.036,1.014,.957,.912])
            q[k,:,2]=z+np.array([.8,1.,-1,-4,-7])*np.sign(z)
            if front and s>0:q[k,:,2]+=np.array([.0,.0,-2,-5,-9])
            q[k,:,1]=y+np.linspace(.0,1.,len(y))*(5*sin(v*pi*2)+((26 if s>0 else 3)*(1-v) if front else 12*v))
        elif front and (who==0 or s>0):
            # Hair touches the scarf or shirt instead of hanging vertically
            # in front of the collar. The waves wind on one shoulder only.
            if who==0:
                x=np.array([76,79,82,80,78,77,78,80,82,84,86])+v*np.array([18,25,31,36,41,42,40,41,34,30,30])
                z=np.array([-63,-86,-115,-124,-140,-151,-155,-157,-154,-153,-155])+v*np.array([36,34,29,27,31,27,24,26,26,25,25])
            else:
                x=np.array([81,84,75,71,79,91,77,63,72,89,83])+v*np.array([21,28,35,44,52,49,49,41,43,41,35])
                z=np.array([-51,-63,-73,-91,-101,-124,-133,-137,-128,-133,-124])+v*np.array([32,29,24,23,26,29,17,14,19,24,19])
            q[k,:,0]=s*x
            q[k,:,2]=z
            q[k,:,1]=y
        else:
            # Rear fan, keeping the centre seam closed. The cross section
            # flattens over the upper back following the coat envelope.
            if front:
                a=1.-.14*v
                x0=abs(start[0])
                x=np.array([x0+6,x0+15,x0+28,x0+40,128,135,129,117,124,116,114])
                z=np.array([22,48,77,99,110,120,127,130,135,136,137])+np.array([4,8,13,15,17,19,18,18,15,14,14])*v
            else:
                a=1.-v
                angle=a*1.46
                sweep=np.sin(angle)
                x=sweep*np.array([98,108,119,131,136,136,135,133,129,125,122])
                z=np.cos(angle)*np.array([110,104,81,62,58,49,50,54,54,48,43])+np.array([22,42,75,100,104,113,115,114,112,117,122])
                # Blend into physical upper cross-section at the base of skull.
                x[:3]=x[:3]*[.17,.46,.86]+abs(start[0])*np.array([.83,.54,.14])
                z[:3]=z[:3]*[.28,.67,.93]+start[2]*np.array([.72,.33,.07])
            if who==5:
                x+=np.sin(a*3.7-y*.037+s*1.53)*np.clip((-y-46)*.16,0,12)*a
                z+=np.cos(a*6-y*.037+s*.33)*np.clip((-y-65)*.13,0,7)*a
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
        t=np.linspace(0,guide.shape[1]-1,257)
        self.pos=CubicSpline(np.arange(guide.shape[1]),p,axis=1)(t)
        # Small variations shared by all tiers. Tip motion is spatially
        # correlated, instead of tapering every group to parallel needles.
        r=np.linspace(0,1,129)[:,None]
        k=np.clip((t[None,:]-guide.shape[1]+6.)/5.,0,1)
        wiggle=(2.35 if who==6 else 4.5)*k**1.48
        flutter=wiggle*np.sin(18*r+6*k+s*.93)
        self.pos[:,:,0]+=flutter*s
        self.pos[:,:,2]+=wiggle*np.sin(22*r+7*k)
        self.up=unit(np.cross(np.gradient(self.pos,axis=0),np.gradient(self.pos,axis=1)))*s
        self.scale=unit(np.gradient(self.pos,axis=0))
        self.distance=np.maximum(22.,np.linalg.norm(np.gradient(self.pos,axis=0)*128,axis=2))
        self.code={0:1,5:2,6:3}[who]

    def get(self,field,u,t):
        x=np.clip(u*128,0,127.9999);y=np.clip(t*256,0,255.9999)
        i=x.astype(int);j=y.astype(int)
        a=x-i;b=y-j
        if field.ndim==3:a=a[...,None];b=b[...,None]
        return ((field[i,j]*(1-a)+field[i+1,j]*a)*(1-b)+
                (field[i,j+1]*(1-a)+field[i+1,j+1]*a)*b)

    def hem(self,u):
        r=np.sin(u*4.6+.42*self.sign)
        if self.who==6:return .976+.013*r
        if self.front:
            if self.who==0:return (.884 if self.sign<0 else .784)-.084*u+.025*r
            return .898+.032*r
        return .883+.084*u+.018*r+.012*np.sin(12*u)

    def body(self,g):
        # Dark interstitial layer. Its softened edge is staggered above
        # the longest wisps, so no solid plane appears across the ends.
        u=np.linspace(0,1,34 if self.front else 63)[None,:]
        t=np.linspace(0,1,43 if self.who!=6 else 34)[:,None]
        end=self.hem(u)-.036-.011*np.cos(76*u)
        t=t*np.minimum(end,.97)
        p=self.get(self.pos,u,t)
        n=self.get(self.up,u,t)
        p-=n*(1.1+1.57*np.sin(t*3))[:,:,None]
        tone=.722+.046*np.sin(76*u+t)+.024*np.cos(144*u-3*t)
        _sheet(g,p,tone,.05+.87*u+0*t,self.code,n)

    def fibres(self,g,rng):
        many=18 if self.front else 36
        long=self.who!=6
        # Broad convex clumps, wispy striations and a few free hairs have
        # independent tip lengths. Offsets are evaluated in the moving frame.
        for tier,number in enumerate((many,2*many,12 if self.front else 22)):
            steps=(34,27,22)[tier] if long else (28,20,17)[tier]
            count=(5,3,2)[tier]
            w=np.linspace(-1.,1.,count)[None,:]
            for i in range(number):
                u0=(i+rng.uniform(.19,.81))/number
                if tier==0 and i==0:u0=.08/number
                if tier==0 and i==number-1:u0=1-.08/number
                phase=rng.uniform(.0,2*pi)
                begin=rng.uniform(.0,.27) if tier==2 else .0
                end=min(1.,self.hem(u0)+rng.uniform(-.038,.033))
                t=np.linspace(begin,end,steps)
                v=(t-begin)/(end-begin)
                fade=np.sin(pi*v)
                drift=(.37 if tier==0 else 1.16)*np.sin(t*9+phase)*fade/many
                u=np.clip(u0+drift,.0,1.)
                p=self.get(self.pos,u,t)
                n=unit(self.get(self.up,u,t))
                lateral=unit(self.get(self.scale,u,t))
                taper=np.clip((1.-v)/(.18 if tier==0 else .15),.01,1.)**.78
                weight=np.clip(t*32,0,1)
                if tier==0:
                    distance=self.get(self.distance,u,t)
                    width=np.clip(distance/many*.921,2.43,7.7)*rng.uniform(.93,1.12)
                    height=rng.uniform(2.55,4.35)*(1+.23*np.sin(13*t+phase))
                    lift=height*.41-.66
                    base=rng.uniform(.86,1.23)
                elif tier==1:
                    width=rng.uniform(.54,1.92)
                    height=rng.uniform(.35,1.3)*(1+.2*np.sin(14*t+phase))
                    lift=2.38+1.86*np.sin(t*11+phase)
                    base=rng.uniform(.81,1.39)
                else:
                    width=rng.uniform(.28,.68)
                    height=.1+0*t
                    lift=1.86+fade*(3.+2.75*np.sin(t*12+phase))
                    base=rng.uniform(1.04,1.64)
                # Feather the part into adjoining roots. Use a gently rounded
                # transverse profile rather than cylindrical rope highlights.
                scale=np.maximum(.031,taper*width)
                puff=(height[:,None]*(1-w*w)*.89+lift[:,None])*(.36+.64*taper[:,None])
                offset=weight[:,None]*puff-1.33*(1.-weight[:,None])
                if tier!=0:offset-=np.exp(-v[:,None]*29)*2
                vtx=p[:,None,:]+lateral[:,None,:]*(scale[:,None]*w)[:,:,None]
                vtx+=n[:,None,:]*offset[:,:,None]
                normals=unit(n[:,None,:]+lateral[:,None,:]*w[:,:,None]*.47)
                tone=(base*(1.08-.24*w*w+.065*w*np.cos(t[:,None]*5+phase))
                      *(.74+.26*weight[:,None])*(.946+.072*np.cos(t[:,None]*10+phase)))
                # Cross-fibre phase is measured in the bundle's frame. It
                # remains attached through a head turn or a brush of wind.
                cross=rng.uniform(.08,.92)+w*np.mean(scale)*.0072
                _sheet(g,vtx,tone,cross,self.code,normals)



def _thread(g,path,width,style,shade,seed,samples=20,tip=True):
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
    w=np.linspace(0.,2*pi,6)[None,:]
    radial=side[:,None,:]*np.cos(w)[:,:,None]+n[:,None,:]*np.sin(w)[:,:,None]
    taper=(.63+.37*np.sin(pi*u))*np.clip((1-u)/(.32 if tip else .19),.03,1.)
    puff=width*taper[:,None,None]
    _sheet(g,p[:,None,:]+radial*puff,shade*(.92+.14*np.sin(w)),seed+.008*width*np.cos(w),style,radial)


def _fringe(g,who,s,rng):
    """A short irregular fringe, temple hairs, and a few longer wisps."""
    guide=_guides(who,s)[0]
    style={0:1,5:2,6:3}[who]
    for i in range(30):
        path=guide[:rng.integers(4,8)].copy()
        m=len(path)
        a=np.linspace(0,1,m)
        path[:,0]+=s*np.sin(a*pi)*rng.uniform(-4.,3.)
        path[:,1]-=rng.uniform(.5,8.)*np.sin(a*pi*.81)
        path[:,2]-=np.sin(a*pi*.85)*rng.uniform(1.,4.)
        path[0,2]+=2
        path[0,0]+=rng.uniform(-2.,1.)*s
        path[-1,1]-=rng.uniform(1,7)
        path[1:]+=rng.uniform(-1.,1.,(m-1,3))
        _thread(g,path,rng.uniform(.22,.56),style,rng.uniform(.85,1.27),rng.uniform(.05,.95),13)
    tucked=(who==5 and s<0) or (who==6 and s>0)
    for i in range(6 if tucked else 10):
        # The fine temple tendrils grow out of the front layer, clear of
        # the cheek. Stagger the bend to avoid an outline of parallel lines.
        slip=i/9
        x=64+slip*9
        y=-69-31*slip-7*sin(i)
        if who==6:y+=26
        curl=(5 if who==5 else 2.7)*cos(i*.88)
        path=np.array([guide[2],guide[3],guide[4],
            [s*(x-2),20,-61+slip*11],[s*x,-10,-59+slip*11],
            [s*(x+curl),-30,-64+slip*10],
            [s*(x+curl+.7),-53,-64+slip*11],
            [s*(x+7+curl),y,-60+slip*10]])
        path[0,2]+=4
        path[1:4,2]-=rng.uniform(2.,4.)
        if who==5:
            path[4:7,0]-=s*4*np.sin(np.linspace(0,pi,3))
            path[5:,2]-=4.
        if who==6:
            path[-1,2]+=12.;path[-1,0]-=s*7.
        if tucked:
            path[3:]=np.array([[s*64,22,-57],[s*(69+slip*5),4,-49],
                           [s*(72+slip*4),-16,-44],[s*(74+slip*3),-39,-38],[s*(69+slip*4),-65+slip*21,-45]])
        path[1:]+=rng.uniform(-.94,.94,(len(path)-1,3))
        _thread(g,path,rng.uniform(.32,.82),style,rng.uniform(.76,1.44),rng.uniform(.06,.94),20)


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
    p[:,:,0]+=(.6*np.sin(u*29)+.38*np.sin(u*53))[:,None]
    _sheet(g,p,.72+.31*np.exp(-l*l*7),.14+l*.03,style,out[:,None,:]+0*p)
    for i in range(61):
        side=1 if i%2 else -1
        v=rng.uniform(.015,.895)
        points=CubicSpline(U,_guides(who,side),axis=0)(v)[:rng.integers(3,6)]
        n=unit(CubicSpline(u,out)(v))
        points[0,0]-=side*rng.uniform(.25,3.7)
        points[0]-=n*2.8
        q=np.linspace(0,1,len(points))
        points+=n[None,:]*(rng.uniform(3.,8.)*np.sin(pi*q))[:,None]
        points[1:]+=rng.uniform(-2.,2.,(len(points)-1,3))
        points[-1]-=n*1.9
        _thread(g,points,rng.uniform(.18,.42),style,rng.uniform(.78,1.56),rng.uniform(.05,.94),12)


def _fold(g,who,s,rng):
    """Layered V at the ear. The interior hairs split *around* the coat,
    rejoining the longer panels rather than forming a straight shelf."""
    if who==6:return
    style=1 if who==0 else 2
    tucked=(who==5 and s<0)
    for j in range(34):
        r=j/33
        rear=j>=14 or tucked
        v=r if tucked else ((j-14)/19 if rear else j/13)
        x=82+v*4
        z=6+v*45 if rear else -40+v*29
        roots=[(s*80,47,z-9),(s*84,13,z-2),(s*x,-21,z)]
        if tucked:
            z+=12
            roots=[(s*78,47,z-20),(s*81,13,z-1),(s*81,-21,z+8)]
        if rear:
            path=roots+[(s*(86+3*v),-50,z+11),
                 (s*(90+8*v),-76,44+v*34),(s*(95+14*v),-99,69+34*v),
                 (s*(107+10*v),-131,99+v*25),(s*(119-4*v),-173,115+v*31),
                 (s*(128-16*v),-226+rng.uniform(-30,36),129+v*27)]
        else:
            path=roots+[(s*(83+v*9),-50,z-7),
                 (s*(85+12*v),-73,-66+33*v),(s*(88+15*v),-100,-82+34*v),
                 (s*(91+18*v),-135,-108+27*v),(s*(102+15*v),-161,-120+30*v),
                 (s*(104+10*v),-196+rng.uniform(-23,16),-125+27*v)]
            if who==5:
                path=[(x,y,z+21*max(0,min(1,(-y-50)/57))) for x,y,z in path]
        path=np.asarray(path,dtype=float)
        path[1:,0]+=rng.uniform(-3.,3.)+np.sin(np.arange(8)+2*pi*r)*2.1
        path[2:,2]+=rng.uniform(-4,4,7)
        _thread(g,path,rng.uniform(1.8,4.2),style,rng.uniform(.72,.96),rng.uniform(.12,.88),17)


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
        for section,g in [(True,front),(False,back)]:
            swatch=Swatch(idx,s,section)
            swatch.body(g)
            swatch.fibres(g,rng)
        _fringe(front,idx,s,rng)
        _fold(front,idx,s,rng)
    _part(front,idx,rng)
    return [front] if idx==6 else [front,back]
