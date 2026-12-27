"""Sew winter garments on the articulated student rig. Profiles use millimetres.
Positive Y points up, negative Z is the front of the garment. Bake the softer
occlusion in vertex colours so it follows each joint even on the Web build.
"""
from math import sin, cos, pi
import numpy as np
from sculpt import Shape, c8, tint, unit, frame
from scipy.spatial import cKDTree

# Treatment of the main fabric, knit, trousers, leather and the hands for each role.
WOOL = ['ebdec8', '285765', 'b16a3f', '424e68', 'e7dcd0']
KNIT = ['af2534', 'e4a84b', '32404b', '487986', '325e55']
PANTS = ['504550', '394553', '3d4448', '323944', '47454c']
SHOE = ['794c3b', 'd3cebd', '7a4e39', '343438', '493c38']
SKIN = ['f2bfa1', 'deb18d', 'dfac8b', 'e4b296', 'edbd9f']
NECK = ['dca189', 'c39074', 'c48b70', 'ca987f', 'cf9b82']
BRASS = 'cc9955:1'
STEEL = 'abaea5:1'
HORN = '593d35:1'


def _v(p):
    return np.array(p, dtype=float) * .001


def _curve(g, points, radii, colour, n=6):
    """Tapered continuous piping. Transport the cross-section around bends."""
    p = np.asarray(points, float)
    tangent = unit(np.gradient(p, axis=0))
    a = frame(tangent[0])[:, 0]
    axes = []
    for d in tangent:
        a = unit(a - np.dot(a,d)*d)
        axes.append((a, np.cross(d,a)))
    ang = np.arange(n)*2*pi/n
    radial = np.stack([np.cos(ang),np.sin(ang)],1) @ np.asarray(axes)
    r = np.broadcast_to(np.asarray(radii), (len(p),))
    _surface(g,p[:,None,:]+radial*r[:,None,None],colour,1.)


def _sphere(g,p,r,colour,n=8,rot=None,rings=5):
    g.ball(_v(p),_v(r) if not np.isscalar(r) else r*.001,colour,n=n,rings=rings,rot=rot)


def _surface(g,p,colour,tone):
    """Continuous shading across closed rows, creased end caps."""
    m,n,_ = p.shape
    nrm = unit(np.cross(np.roll(p,-1,axis=1)-np.roll(p,1,axis=1), np.gradient(p,axis=0)))
    i = np.arange((m-1)*n)
    j = i//n*n + (i+1)%n
    tri = np.stack([[i,j,i+n],[i+n,j,j+n]],axis=-1).transpose(1,2,0).reshape(-1,3)
    col = np.broadcast_to(c8(colour),(m,n,4)).astype(float).copy()
    col[:,:,:3] *= np.asarray(tone)[...,None]
    xyz = p.reshape(-1,3)*.001
    g.raw(xyz[tri],col.reshape(-1,4)[tri],nrm.reshape(-1,3)[tri])
    edge = np.arange(1,n-1)
    c = np.stack([edge*0,edge+1,edge],1)
    for k,ind in [(0,c),(-1,c[:,::-1]+(m-1)*n)]:
        g.raw(xyz[ind],tint(col[k].mean(axis=0),.84))


def _loft(g,profile,colour,n=20,power=.9,alter=None):
    """Height, radius X, radius Z, offset X, offset Z, shade at each ring."""
    p = np.asarray([list(row)+[0,0,1][len(row)-3:] for row in profile],dtype=float)
    y,w,d,x0,z0,ao = (k[:,None] for k in p.T)
    ang = np.arange(n)[None,:]*(2*pi/n)
    u,v = np.cos(ang),np.sin(ang)
    a = np.sign(u)*np.abs(u)**power
    b = np.sign(v)*np.abs(v)**power
    x = x0+w*a
    z = z0-d*b
    y = np.broadcast_to(y,x.shape).copy()
    ao = np.broadcast_to(ao,x.shape).copy()
    if alter:
        alter(x,y,z,ang,ao)
    xyz = np.stack([x,y,z],axis=2)
    _surface(g,xyz,colour,ao)
    return xyz


def _front(xyz, side=1):
    """Map garment coordinates to its actual front or back, including folds."""
    n = xyz.shape[1]
    idx = (np.arange(n//2+1)*side)%n
    yy = np.mean(xyz[:,:,1],axis=1)
    def place(x,y,lift=0):
        k = min(len(yy)-1,max(1,int(np.searchsorted(yy,y))))
        t = np.clip((y-yy[k-1])/(yy[k]-yy[k-1]),0.,1.)
        cross = xyz[k-1,idx]*(1.-t)+xyz[k,idx]*t
        z = np.interp(x,cross[::-1,0],cross[::-1,2])
        return np.array([x,y,z-side*lift])
    return place


def _panel(g,front,rows,colour,bulge=2.,depth=3.,n=6,side=1):
    """Draped cloth intersecting a second garment. Row edges may be sloped."""
    loop = np.r_[np.linspace(1,-1,n+1),np.linspace(-1,1,n+1)]*side
    back = np.r_[np.zeros(n+1),np.ones(n+1)]
    pts,tones = [],[]
    for row in rows:
        y,left,right,lift,*opt = row
        slope,shade = (opt+[0,1][len(opt):])[:2]
        layer = []
        for u,b in zip(loop,back):
            x = (left+right)*.5 + u*(right-left)*.5
            layer.append(front(x,y+slope*u,lift + bulge*(1.-u*u) - b*depth))
        pts.append(layer)
        tones.append((1.-back*.14)*shade*(1.-np.abs(loop)**5*.07))
    _surface(g,np.array(pts),colour,tones)
    return np.array(pts)[:,:n+1]


def _edge(g,f,path,colour,r=1.2):
    _curve(g,[f(*p) for p in path],r,colour,5)


def _snap(g,pos,r,colour=HORN,button=True):
    # Recessed warm horn or spun brass fastener with a darker contact rim.
    x,y,z=pos
    _sphere(g,(x,y,z),(r+1.7,r+1.7,1.85),tint(colour,.53),n=10)
    _sphere(g,(x,y,z-1.9),(r,r,2.45),colour,n=10)
    if button:
        for k in [-1,1]:
            _sphere(g,(x+2*k,y,z-4.1),(1.1,1.5,.7),'231b1c',n=5,rings=4)
        _curve(g,[(x-2,y,z-4.55),(x+2,y,z-4.55)],.68,'bc9271',4)


def _ginkgo(g,pos,scale=1.):
    """A tiny enamel fan-leaf pin with etched brass veins."""
    x,y,z=pos
    def at(u,v,d=0):
        return x+u*scale,y+v*scale,z+d
    _curve(g,[at(4,-13),at(1,-9),at(0,-5)],1.15,BRASS)
    for s,col in [(-1,'d49735'),(1,'efb648')]:
        rim=[at(0,-5)]
        for i in range(8):
            a=.04+i*.22
            r=11.5+3.1*sin(a*2.3)+1.3*(i%2)
            rim.append(at(s*r*sin(a),-5+r*cos(a),-.8*sin(a)))
        for i in range(1,len(rim)-1):
            face=_v([rim[0],rim[i],rim[i+1]])
            g.raw(face if s>0 else face[::-1],tint(col,1.04-i*.022))
        _curve(g,rim+[rim[0]],.69,BRASS,4)
        for i in [2,5,7]:
            _curve(g,[at(0,-5,-.8),np.array(rim[i])-[0,0,.45]],[.54,.13],'ffe493',4)


def _body(g,idx):
    coat=WOOL[idx]
    woman=idx in (0,4)
    # Shoulder caps are separate rotating pieces. The bodice retreats underneath.
    if idx==0:
        profile=[(-197,188,132,0,5,.79),(-194,198,140,0,4,.95),(-187,201,142,0,4),
                 (-151,200,143,0,4),(-86,190,143,0,4),(-5,179,139,0,3),
                 (68,163,129,0,5),(125,147,114,0,6),(170,143,113,0,5),
                 (203,146,117,0,3),(239,151,122,0,-1),(280,163,133,0,-3),
                 (321,169,136,0,-3),(361,171,132,0,1),(411,171,119,0,3),
                 (446,168,105,0,3),(462,155,91,0,2),(478,124,79,0,1,.91),
                 (491,91,68,0,0,.8),(495,58,55,0,0,.8)]
    else:
        w=[0,12,6,16,-7][idx]
        profile=[(-114,169+w,125,0,1,.68),(-108,182+w,134,0,2,.83),
                 (-87,186+w,134,0,3,.86),(-82,186+w,134,0,3,.74),
                 (-75,191+w,144,0,4,.95),(-57,192+w,145,0,4),(-20,185+w,141,0,3),
                 (30,179+w,135,0,3),(57,179+w,138,0,3),(88,174+w,134,0,5),
                 (120,173+w,132,0,4),(153,169+w,130,0,4),(193,174+w,133,0,3),
                 (233,178+w,137,0,2),(282,183+w,143,0,2),(335,183+w,142,0,1),
                 (390,184+w,135,0,3),(430,186+w,123,0,4),(457,173+w,104,0,3),
                 (478,138+w,86,0,1,.89),(498,97,72,0,0,.85),(509,64,58,0,0,.7)]
        if idx in (1,3):
            # Incorporate horizontal baffles into the surface instead of stacked tubes.
            y0=np.array([r[:5] for r in profile]).T
            for y in [0,100,200,300,400]:
                profile=[p for p in profile if abs(p[0]-y)>19]
                for dy,b,t in [(-15,2,.98),(-4,-3,.9),(0,-7,.81),(4,-3,.89),(15,2,.98)]:
                    a=[np.interp(y+dy,y0[0],curve) for curve in y0[1:5]]
                    profile.append((y+dy,a[0]+b,a[1]+b,a[2],a[3],t))
            profile.sort()
    def folds(x,y,z,a,ao):
        s=np.sin(a)
        env=np.exp(-((y-135.)/86.)**2)
        hem=np.clip((80.-y)/225.,0,1.)
        drape=np.sin(10*a-.002*y)+.28*np.cos(15*a+y*.005+.1)
        crease=env*(np.sin(7*a+y*.044)+.27*np.sin(16*a-y*.073))
        off=crease*2.4+drape*(1.2+4.1*hem)
        x+=off*np.cos(a)
        z-=off*s
        y+=3.5*np.cos(3*a+idx)+2.4*np.sin(a*5 + .018*y)
        ao*=.995+off*.008
        ao*=1.-.18*(1.-s*s)**3*np.exp(-((y-310.)/149.)**2)
        ao*=1.-.24*np.exp(-((y-434.)/69.)**2)*np.clip(s,0.,1.)**.8
        if idx==0:
            ao*=1.-.22*np.exp(-((x+45.)/63.)**2)*np.clip(s,0.,1.)*np.clip((y-70.)*.016,0,1)
        elif idx!=4:
            ao*=1.-.22*np.exp(-(x/19.)**2)*np.maximum(0,s)
    xyz=_loft(g,profile,coat,36,.86,folds)
    f=_front(xyz)
    def neck(x,y,z,a,ao):
        # The skin recedes under the jaw; the two faint creases follow the
        # throat rather than being aligned with the garment.
        q=np.clip(np.sin(a),0.,1.)
        d=np.exp(-((np.abs(x)-18.-.34*(y-530.))/10.)**2)*q
        z-=1.55*d
        ao*=.915+.026*d-.112*q**2*np.exp(-((y-558.)/33.)**2)
        ao*=1.-.103*np.exp(-((y-518.)/11.)**2)
    _loft(g,[(431,67,61,0,3,.71),(486,54,55,0,0,.79),
             (515,46 if woman else 53,47,0,-5,.83),
             (531,45 if woman else 51,46,0,-4,.97),
             (547,43 if woman else 49,46,0,-4,.94),
             (574,44 if woman else 51,46,0,-3,.89),
             (593,46 if woman else 52,48,0,-5,.87),
             (614,45 if woman else 51,47,0,-6,.74)],NECK[idx],28,.98,neck)
    if idx==0:
        # Offset button stand, notched lapels and turned pocket welts.
        _edge(g,f,[(56,y,1) for y in [-192,-143,-80,0,59,125,163,207,240]],'bca88d',1.85)
        _edge(g,f,[(51,y,1.6) for y in [-190,-143,-80,0,59,125,163,207,240]],'f9eacf',.88)
        for s in (-1,1):
            _panel(g,f,[(224,s*45-5,s*45+5,4),(280,*sorted([s*23,s*91]),10),
                         (342,*sorted([s*26,s*133]),14,0,1.02),
                         (366,*sorted([s*27,s*144]),18,0,1.04),
                         (390,*sorted([s*32,s*111]),17),
                         (401,*sorted([s*37,s*133]),12),
                         (434,*sorted([s*39,s*104]),10),
                         (473,*sorted([s*36,s*66]),6)],'f5e6ce',2.1,12.)
            _edge(g,f,[(s*45,222,6),(s*92,280,11),(s*132,342,15),
                       (s*144,366,19),(s*111,390,17),(s*132,401,14),(s*106,434,12)],
                  'd3bfa0',1.75)
            for y in [-68,37,145]:
                x=s*38
                _snap(g,f(x,y,3.5),10.)
            _pocket(g,f,s,coat,-19,89,125)
        _ginkgo(g,f(74,357,23.),1.17)
        # The back of the belted wool coat is visible on the seafront.
        b=_front(xyz,-1)
        _edge(g,b,[(0,y,1.8) for y in range(-184,440,24)],tint(coat,.88),1.05)
        _panel(g,b,[(111,-122,122,5),(121,-125,125,6),(145,-121,121,6),(151,-114,114,6)],
               tint(coat,.955),2.,7.,n=20,side=-1)
        for x in [-96,96]:
            pos=b(x,131,9.)
            _sphere(g,pos,(9.,9.,3.5),HORN,11)
            _sphere(g,pos+[0,0,2.4],(5.,5.,2.),BRASS,9)
    elif idx==4:
        _apron(g,f)
    else:
        _panel(g,f,[(y,-13,13,5) for y in range(-102,455,19)],tint(coat,.79),1.2,6.,n=2)
        _edge(g,f,[(0,y,7) for y in range(-104,452,11)],'393535',3.5)
        _edge(g,f,[(0,y,10) for y in range(-104,452,11)],STEEL,1.25)
        for y in [-78,373]:
            x,_,z=f(0,y,12)
            g.box(_v((x,y,z)),(.013,.021,.007),BRASS if idx==2 else STEEL,.002)
            _curve(g,[(x,y,z-4),(x-6,y-26,z-5),(x+3,y-33,z-5),(x+4,y,z-4)],1.8,'1e2527')
        for s in (-1,1):
            _pocket(g,f,s,coat,0,118,148)
        if idx==2:
            for s in [-1,1]:
                center=s*91
                _panel(g,f,[(196,center-41,center+41,5),(211,center-54,center+54,9),
                             (289,center-54,center+54,10),(315,center-53,center+53,7)],tint(coat,.93),2,10)
                _panel(g,f,[(267,center-7,center+7,16),(281,center-55,center+55,15),
                             (319,center-55,center+55,13)],tint(coat,1.02),2,7)
                _snap(g,f(center,283,19),6,BRASS,False)
        else:
            _edge(g,f,[(x,287+x*.08,5.) for x in [33,61,90,117,133]],tint(coat,.65),6.)
            _edge(g,f,[(x,289+x*.08,10.) for x in [33,61,90,117,133]],tint(coat,1.18),1.2)
            _ginkgo(g,f(91,329,7),.92)
        _pack(g,idx,f)
    _scarf(g,idx,f)
    return xyz


def _pocket(g,f,s,base,y0,x0,x1):
    line=[(s*(x0+(x1-x0)*u),y0+124*u) for u in np.linspace(0,1,8)]
    _panel(g,f,[(y,x-12,x+12,4,-s*3) for x,y in line],tint(base,.81),3,6,n=3)
    _panel(g,f,[(y+2,x-9,x+10,7,-s*3) for x,y in line],tint(base,1.01),3,6,n=3)
    _edge(g,f,[(x-s*7,y,8.4) for x,y in line],tint(base,.88),1.1)


def _scarf(g,idx,f):
    """Bias-folded wool. Two differently pitched turns around the collar."""
    col=KNIT[idx]
    if idx==4:
        _loft(g,[(432,112,98),(449,103,96),(468,90,77),(493,81,71),(518,76,65)],'3a514b',24)
        _loft(g,[(495,75,67),(501,82,72),(520,81,70),(523,70,66)],'52675e',24)
        return
    hero=idx==0
    def warp(x,y,z,a,ao):
        front=np.maximum(np.sin(a),0.)
        y+=np.cos(a)*13.+4*np.cos(3*a)-front*19.
        z-=11*front+4*np.cos(5*a)
        x+=6.*np.sin(a)
        ao*=.969+.027*np.sin(a*14+.092*y)
    def warp2(x,y,z,a,ao):
        front=np.maximum(np.sin(a),0.)
        y+=(-12.*np.cos(a)+4*np.sin(4*a)-front*23.)*(.72 if not hero else 1.)
        z-=14*front+3*np.sin(4*a)
        x-=5.*front
        y+=np.clip((y-480.)*.022,0.,1.)*(2.*np.sin(a*5.)-4.7*np.sin(3.*a+.05*y))
        y+=np.clip((y-495.)*.045,0.,1.)*front**2*5.4
        ao*=.955+.031*np.cos(11*a+y*.17)
    if hero or idx==1:
        _loft(g,[(419,112,109,0,0,.75),(424,119,124,0,0,.83),
                 (437,126,133),(446,127,135),(451,127,133,0,0,.92),
                 (453,127,132,0,0,.78),(455,127,136),(462,128,137),
                 (474,125,135,0,0,.93),(488,110,115,0,0,.75),
                 (502,89,89,0,0,.62)],col,44,.9,warp)
        wrap=_loft(g,[(464,113,110,0,2,.65),(478,128,132,0,1,.85),
                 (485,130,136),(492,130,135),(495,130,133,0,0,.84),
                 (498,130,135),(507,128,135),(518,124,132),
                 (526,116,119,0,0,.94),(530,110,111,0,0,.89),
                 (534,105,106,0,0,.97),(539,94,96,0,0,1.06),
                 (540,88,91,0,0,1.),(539,76,77,0,0,.94),
                 (536,69,71,0,0,.9),(532,63,65,0,0,.79),
                 (534,57,59,0,0,.83),(531,51,54,0,0,.79),
                 (527,46,49,0,0,.68),(521,40,42,0,0,.57),
                 (508,32,35,0,0,.49)],tint(col,1.085),44,.86,warp2)
        # A narrow high-twist band follows the knitted bias around the neck.
        for band in [3,6]:
            path=wrap[band]
            run=np.vstack([path,path[0]])
            _curve(g,run,1.23,tint(col,1.14),5)
        # A second shorter fold peeks out at the side of the long end.
        s=1 if hero else -1
        def drape(x,y,h):
            dx=x*s
            l=4.5*sin((dx+10.+.04*y)*.13)+1.6*cos(y*.038+dx*.19)
            b=-np.interp(y,[50.,148.,195.,290.,350.,405.,480.],
                         [135.,141.,147.,158.,159.,155.,141.])
            return [x,y,b-h+l+.0014*x*x]
        _panel(g,drape,[(198,-39,33,7,-4,.72),(203,-41,39,9,-4,.92),
                      (210,-42,41,9,-4,.83),(227,-40,44,11,-6),
                      (270,-49,42,9,-3),(343,-48,32,9),(408,-33,31,11),(426,-32,26,-2),(453,-32,23,-19)],tint(col,.82),4.,12.,n=12)
        main=[(68,-114,-15,14,-6,.81),(72,-116,-14,15,-6,.92),
              (88,-116,-13,14,-6),(100,-115,-12,15,-6),(110,-115,-12,15,-6),
              (127,-113,-11,14,-5),(150,-109,-8,15,-5),(178,-107,-7,14,-4),
              (214,-101,-5,13,-3),(257,-99,0,14,-2),(306,-97,-1,13,1),
              (342,-94,-2,12,3),(382,-92,-3,12,3),(409,-91,-7,14,6),
              (424,-86,-6,9,5),(444,-80,-6,-12,5),(457,-80,-7,-42,4)]
        if not hero:
            main=[(86+.80*y,-r-7,-l-7,h,-a,*b) for y,l,r,h,a,*b in main]
        sheet=_panel(g,drape,main,tint(col,1.025),3.,12.,n=16)
        # Short knotted fringe, pinstripes and raised knitted ribs.
        for i in range(1,16):
            p=sheet[0,i]
            off=18+3*sin(3*i+1)+4*cos(i*4)
            _curve(g,[p,p+[2,-6,0],p+[.2*i,-off,-3*cos(i)]],[2.4,2.69,1.28],tint(col,.85+.17*(i%2)),5)
        for k,r,shade in [(1,1.4,1.41),(3,1.65,1.51),(4,.86,1.43)]:
            _curve(g,sheet[k]-[0,0,.7],r,tint(col,shade),5)
        for i in (1,3,5,7,9,11,13,15):
            _curve(g,sheet[:,i]-[0,0,.7],.98,tint(col,1.16),4)
    else:
        _loft(g,[(415,116,118,0,0,.74),(434,120,128),(438,119,133),
                 (454,117,136),(461,115,133,0,0,.73),(468,113,135),
                 (481,104,115,0,0,.86),(496,98,100),(515,99,91),
                 (528,93,82),(532,80,73),(522,59,58)],col,32,.86,warp2)
        # Two hood cords, each terminating in a brushed metal aglet.
        for s in (-1,1):
            bottom=315+27*s
            path=[f(s*x,y,h) for x,y,h in [(89,452,4),(81,430,13),(75,391,19),(68,356,16),(60,bottom,16)]]
            _curve(g,path,3.2,tint(col,1.36),7)
            _curve(g,[path[-1],path[-1]+np.array([0,-17,-1])],3.6,'b1a58d:1',7)
            _sphere(g,path[1],(7,8,4),BRASS)


def _apron(g,f):
    apron=KNIT[4]
    for s in (-1,1):
        _panel(g,f,[(y,x*s-16,x*s+16,6) for y,x in [(324,101),(370,100),(426,92),(452,88),(471,75),(486,63)]],
               tint(apron,.84),2.,9.,n=3)
    def hanging(x,y,lift):
        if y>=-79:return f(x,y,lift)
        return [x,y,f(.92*x,-79,lift)[2]+(y+79)*.018+3*sin(x*.1)]
    shape=[(-208,-168,168,9,-1,.81),(-204,-167,167,10),(-102,-156,156,9),
           (-71,-157,157,11),(-20,-155,155,11),(38,-151,151,10),
           (76,-149,149,10),(119,-145,145,10),(150,-138,138,7),
           (214,-121,121,7),(287,-114,114,5),(341,-113,113,5),(347,-112,112,7)]
    _panel(g,hanging,shape,apron,4.,6.,n=28)
    _edge(g,f,[(x,340,11) for x in range(-111,112,10)],'b4bfa1',1.7)
    for s in (-1,1):
        _snap(g,f(s*96,331,11),7,BRASS,False)
    _panel(g,f,[(-45,-90,93,16),(-33,-110,111,18),(18,-111,111,17),(57,-107,107,18),
                (64,-107,107,19)],tint(apron,1.13),4.,11.,n=12)
    _edge(g,f,[(x,57,23) for x in range(-101,105,12)],'d7d2ab',1.4)
    _panel(g,f,[(249,18,93,17),(280,18,93,17)],'eddec7',.1,6.,n=5)
    for y,w in [(269,34),(259,20)]:
        _edge(g,f,[(41,y,18),(41+w,y,18)],apron,1.65)
    _snap(g,f(29,265,18),4,BRASS,False)


def _pack(g,idx,f):
    leather='8c5b3e' if idx==1 else '45505b' if idx==2 else '4c5259'
    body=tint(leather,.68)
    # Soft canvas bag with external zip and a stitched inset.
    rows=[(-38,104,39,0,179,.72),(-28,140,69,0,179,.83),(-10,151,74,0,180),
          (94,152,79,0,189),(201,146,74,0,191),(320,147,71,0,178),
          (352,143,67,0,172),(382,123,57,0,167),(404,85,45,0,162),
          (410,55,25,0,156)]
    back=_front(_loft(g,rows,body,24,.63),-1)
    _panel(g,back,[(15,-111,110,18),(34,-132,132,26),(133,-133,133,26),
                   (164,-121,121,25),(176,-89,87,20)],leather,5.,41.,n=12,side=-1)
    _edge(g,back,[(x,145,31) for x in range(-124,125,15)],'26272a',3.5)
    _edge(g,back,[(x,144,34) for x in range(-118,121,12)],BRASS,1.1)
    _curve(g,[(-40,394,175),(-35,452,156),(0,464,152),(35,452,156),(40,394,175)],8.,leather)
    for s in (-1,1):
        rows=[(127,174,13),(179,167,15),(228,157,15),(291,146,18),
              (329,139,18),(372,132,19),(419,126,19),(451,119,19),(471,111,18)]
        strap=[(y,s*cx-w,s*cx+w,10.) for y,cx,w in rows]
        lines=_panel(g,f,strap,leather,6.,14.,n=5)
        for k in [1,4]:
            _curve(g,lines[:,k]-[0,0,.3],1.12,tint(leather,1.37),5)
        _curve(g,[f(s*111,471,2),(s*115,479,-33),(s*118,476,47),(s*119,437,111),(s*111,365,161)],
               [17,20,20,17,15],leather,8)
        x,y,z=f(154*s,244,19)
        g.box(_v((x,y,z)),(.042,.039,.011),'282b31',.004,rot=(0,-s*35,-s*7))
        g.box(_v((x,y,z-4)),(.032,.021,.009),leather,.003,rot=(0,-s*35,-s*7))
        _curve(g,[f(174*s,128,5),(s*184,117,26),(s*163,80,102),(s*144,77,165)],
               [9,11,12,10],body,7)


def _hand(g,idx,s):
    # The hand hangs with the palm towards the thigh and the thumb in front.
    # The four finger rays taper separately and close towards the bent little finger.
    col=SKIN[idx]
    small=idx in (0,4)
    nail=['efb7a6','ddb39e','dfb399','deaf95','e2b195'][idx]
    palm=[(-336,10,24,-4*s,-1,.92),(-326,13,35,-3*s,-1,.98),
          (-312,14,37,-2*s,-2),(-291,16,38,0,-2),(-272,17,34,0,0),
          (-248,16,26,0,1),(-238,16,26,0,1,.84),(-213,20,30,0,2,.61)]
    if not small:palm=[(y,w*1.11,d*1.09,*r) for y,w,d,*r in palm]
    _loft(g,palm,col,16,.89)
    _sphere(g,(-7*s,-288,-21),(13,28,18),tint(col,.98),10,(-9,0,s*-9),7)
    # Thumb root, first knuckle and nail. Curve it towards the index.
    _loft(g,[(-346,3,4,-27*s,-43),(-343,7.4,7.3,-26*s,-44),(-336,9,9,-25*s,-45),
             (-322,8,9,-22*s,-46,.97),(-317,9,10,-21*s,-45),(-297,11,12,-16*s,-40),
             (-277,13,12,-10*s,-29),(-264,7,8,-6*s,-19)],col,10)
    _sphere(g,(-23*s,-334,-53),(5.5,7.6,1.4),nail,7,(-10,0,7*s))
    for i in range(4):
        base=-309+(0,-2,2,5)[i]
        z0=(i-1.5)*(18.7 if small else 20.3)-1.
        length=(87,96,89,74)[i]*(1 if small else 1.06)
        r=(9.7,10.1,9.5,8.2)[i]*(.95 if small else 1.075)
        curl=(21,25,31,34)[i]
        def center(t):
            return (-s*(1.+t**1.63*curl-3.8*sin(t*pi)),base-length*t+.007*curl*curl*t*t,z0+(i-1.45)*3.4*t-3.*t*t)
        line=[]
        for t,rad,light in [(1,.29,.94),(.98,.67,.98),(.94,.82,1.01),
                            (.84,.81,1.01),(.78,.75,.96),(.71,.86,1.),
                            (.51,.91,.96),(.47,1.,1.04),(.41,.98,1.),
                            (.27,.95,.99),(.10,1.09,.97),(.0,.91,.92)]:
            x,y,z=center(t)
            line.append((y,r*rad*1.15,r*rad,x,z,light))
        _loft(g,line,col,9,.94)
        x,y,z=center(.88)
        _sphere(g,(x+7*s,y,z),(1.5,7.5,4.8),nail,7,(0,0,-s*35))
        _sphere(g,(7*s,base+2,z0),(6.,11,7.6),tint(col,.99),7)
    # Thin wrist line disappears inside the cuff. A small copper wristwatch for Lin.
    if idx==0 and s==1:
        _loft(g,[(-250,18,28),(-247,19,29),(-237,19,29),(-234,18,28)],'68453c',16)
        _sphere(g,(19,-242,0),(4.7,13,13),BRASS,12,rings=8)
        _sphere(g,(22,-242,0),(2.3,10.5,10.5),'efddbf',10,rings=7)
        _curve(g,[(24,-248,-2),(24,-242,0),(24,-242,6)],.75,'5d4137',4)


def _sleeve(arm,fore,idx,s):
    col=WOOL[idx]
    w=[0,8,7,8,1][idx]
    def cloth(x,y,z,a,ao):
        p=y.copy()
        env=.33+.62*np.exp(-((p+221.)/86.)**2)
        env*=np.clip((58.-y)*.018,0.,1.)
        crease=env*(2.9*np.cos(p*.096+2.12*np.sin(a*2+s))+2.2*np.sin(6*a+p*.022))
        x+=np.cos(a)*crease
        z-=np.sin(a)*crease
        y+=env*(3.7*np.sin(a*2+p*.064)+1.8*np.cos(a*4-p*.04))
        ao*=1.+crease*.014
        ao*=1.-.22*np.maximum(0.,-s*np.cos(a))**2
    shoulder=[(-333,29,32,0,1,.86),(-320,46,50),(-304,54,60),(-283,57,62),
              (-265,56,61,0,2,.94),(-248,58,64,0,3),(-225,55,64),(-206,54,65),
              (-189,56,68,0,2),(-163,55,67,0,1),(-140,56,68,0,1),
              (-104,57,69,0,0),(-72,59,71,0,0),(-40,60,74,-s*2,0),
              (-13,61,74,-s*6,0),(5,58,70,-s*9,0),(21,52,63,-s*14,0),
              (32,41,53,-s*18,1),(40,28,39,-s*22,1),(42,19,23,-s*24,2)]
    lower=[(-223,44,46,0,0,.79),(-217,48,51),(-204,50,52),
           (-181,50,52),(-161,52,55),(-140,52,55),(-127,54,56),
           (-111,53,56),(-91,56,58),(-71,56,61,0,1),(-58,57,61,0,2),
           (-45,57,59,0,1,.93),(-34,55,58,0,1,.9),(-24,56,60,0,1),
           (-14,56,61,0,0),(-1,56,60,0,0),(12,54,57,0,1),(26,45,49),(43,33,31),(50,15,17)]
    puff=idx in (1,3)
    def size(seq):
        out=[]
        for y,w0,d0,*r in seq:
            out.append((y,w0+w,d0+w,*r))
        if puff:
            for mid in ([-202,-115,-39] if len(seq)==len(shoulder) else [-166,-92]):
                a=np.array([[y,x,z] for y,x,z,*_ in out]).T
                out=[q for q in out if abs(q[0]-mid)>13]
                for off,delta,light in [(-12,3,1),(-4,-2,.94),(0,-5,.83),(4,-1,.94),(12,2,1)]:
                    b,c=[np.interp(mid+off,a[0],p) for p in a[1:]]
                    out.append((mid+off,b+delta,c+delta,0,0,light))
                out.sort()
        return out
    _loft(arm,size(shoulder),col,16,.95,cloth)
    _loft(fore,size(lower),col,16,.94,cloth)
    cuff=tint(col,.76 if idx!=0 else .89)
    _loft(fore,[(-236,36,41,0,0,.82),(-232,41+w,44+w),(-220,42+w,46+w),(-196,41+w,46+w)],
          cuff,16,.9)
    if idx==0:
        _loft(fore,[(-206,50,54,0,0,.76),(-201,53,56),
                     (-180,54,57),(-176,52,55,0,0,.93)],tint(col,1.015),20,.91)
        _sphere(fore,(43*s,-191,-34),(6,9,9),HORN,10,rot=(0,41*s,0))
        _sphere(fore,(46*s,-191,-37),(4,5,5),BRASS,8)
    else:
        for y in [-229,-221,-213]:
            _loft(fore,[(y,42+w,46+w),(y+2,43+w,47+w)],tint(cuff,1.1),16,.9)
    if idx in (1,2,3) and s==1:
        # A stitched patch with a simple wave motif on the left upper arm.
        g=Shape('patch')
        g.box((.0,.0,0),(.064,.048,.01),tint(col,.63),.004)
        for i in range(2):
            _curve(g,[(-20,-4+8*i,-6),(-11,1+8*i,-6),(4,-5+8*i,-6),(20,8*i,-6)],1.6,'e9cf97')
        arm.insert(g,(.055+w*.001,-.122,-.034),(0,-56,0))
    _hand(fore,idx,s)


def _shoes(g,idx,s):
    leather=SHOE[idx]
    soft=idx in (1,3)
    white='d5cab5' if idx==1 else 'a69a8a' if idx==3 else '3b302c'
    boot=idx in (0,2,4)
    def last(x,y,z,a,ao):
        heel=np.clip((z+40.)/119.,0.,1.)
        x*=1.-.19*heel
        # Subtle toe lift and slightly asymmetric inner arch.
        x-=s*7.*np.maximum(0,np.sin(a))
        y+=10*np.maximum(0,np.sin(a))**6
        y+=4.4*(np.maximum(0,-s*np.cos(a))**4)*np.exp(-((z+22.)/40.)**2)
        ao*=1.-.05*heel
    def make(profile,col):
        rows=[(y,rx,rz,0,cz,t) for y,rx,rz,cz,t in profile]
        return _loft(g,rows,col,20,.73,last)
    make([(-485,48,119,-58,.63),(-483,54,127,-59,.89),(-476,56,130,-58,.91),
          (-471,56,130,-58,.73)],'292429')
    make([(-474,56,130,-58,.91),(-468,58,131,-58,1),(-461,58,131,-58,1.05),
          (-454,57,130,-58,.99),(-451,56,128,-58,.88)],white)
    leather_mesh=make([(-456,55,127,-58,.89),(-450,55,127,-58,1),(-432,54,124,-57,1),
          (-420,53,117,-51,1),(-411,52,98,-34,.97),(-398,51,79,-19,.98),
          (-374,50,63,-8,.94),(-354,50,54,0,.94),(-332,51,52,0,.85)],leather)
    if boot:
        _loft(g,[(-366,49,54,0,0,.84),(-334,48,52),(-326,48,52),
                 (-324,47,49,0,0,.78)],tint(leather,.87),16,.87)
        _curve(g,[(s*50,-406,-69),(s*51,-390,-37),(s*50,-367,-27),(s*48,-331,-22)],
               [1.5,2.,2.,2.],tint(leather,1.38),5)
        _curve(g,[(0,-344,52),(0,-302,57),(0,-305,47)],4,tint(leather,.63))
    if idx!=4:
        # Each lace pair follows the rise of the instep.
        lace=['cba989','f3eddb','c8ac7c','786951','b2a581'][idx]
        inset=_front(leather_mesh)
        for y in [-404,-393,-382,-371,-360]:
            for b in (-1,1):
                q=inset(29*b,y,3)
                _sphere(g,q,(5.2,4.4,5.2),BRASS if idx!=3 else STEEL,n=6,rings=4)
                _curve(g,[q,inset(18*b,y+3,6),inset(0,y+6,6+b),inset(-18*b,y+8,6),inset(-29*b,y+11,4)],2.25,lace,5)
        if soft:
            _curve(g,[(s*47,-436,-114),(s*55,-429,-65),(s*43,-416,-21),(s*40,-408,38)],
                   [2.5,4,6,3],tint(leather,.59 if idx==1 else 2.41))


def _jeans(leg,shin,idx,s):
    base=PANTS[idx]
    w=[0,8,6,7,5][idx]
    def crease(x,y,z,a,ao):
        # Angular tension from the knee and radial compression where denim meets footwear.
        c=np.cos(a)
        env=.19+.87*np.exp(-((y+309)/52)**2)+.61*np.exp(-((y+413)/39)**2)
        env+=.85*np.exp(-((y+51.)/48.)**2)
        f=(2.6*np.cos(a*4+1.2-.011*y)+2.8*np.sin(.119*y+2.5*c))*env
        y+=env*(6.*np.sin(a+1.5+s*1.34)+7.*c+2.5*np.sin(.04*y-a))
        x+=c*f
        if y.min() < -400:
            x-=s*11.*np.clip((y+110.)*.008,0.,1.)
        z-=np.sin(a)*f
        ao*=.974+.018*f-.15*np.maximum(-s*c,0.)**2
    def layer(piece,rows):
        _loft(piece,[(y,x+w,r+w,0,z,v) for y,x,r,z,v in rows],base,16,.93,crease)
    layer(leg,[(-462,54,61,0,.84),(-444,60,69,-3,.93),
               (-427,62,72,-3,1.),(-404,60,72,-2,.94),(-385,63,78,0,1.02),
               (-355,61,74,1,.99),(-334,63,76,2,1.),(-304,66,76,2,1.),
               (-241,69,84,2,.98),(-175,72,90,3,.88),(-121,74,87,3,.8),
               (-58,65,81,3,.72),(-10,56,71,1,.76),(55,39,48,1,.7)])
    layer(shin,[(-346,54,56,-2,.69),(-337,58,60,-1,.93),(-325,58,64,-1,1.),
                (-312,54,60,0,.93),(-294,56,61,1,.88),(-281,55,59,1,1.),
                (-263,51,58,1,1.),(-240,52,59,3,1.),(-203,55,62,9,1.),
                (-147,61,69,11,1.),(-106,62,72,8,1.),(-86,62,70,5,1.),
                (-65,62,71,3,.87),(-46,64,74,1,.96),(-26,63,70,-2,1.),
                (0,62,72,-2,1.),(22,59,67,0,.92),(38,53,58,1,.91),(58,30,32,2,.82)])
    _shoes(shin,idx,s)




def shade(g):
    """Finite-area ambient shadowing for the fabric on each moving bone.

    Integrate the nearby triangle solid angles, attenuating the smaller ones
    through a short range kernel. Weld for the calculation only. Smooth the
    result once across edges to suppress tiny triangle noise on the seams.
    """
    xyz,normals,c=g.arrays()
    c=np.asarray(c,dtype=float).copy()
    aa=xyz*1000.
    tri=np.cross(aa[:,1]-aa[:,0],aa[:,2]-aa[:,0])
    area=.5*np.linalg.norm(tri,axis=-1)
    centers=aa.mean(axis=1)
    positions,inv=np.unique(np.round(aa.reshape(-1,3),4),return_inverse=True,axis=0)
    inv=inv.reshape(-1)
    n=np.column_stack([np.bincount(inv,weights=w) for w in normals.reshape(-1,3).T])
    n/=np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1.e-10)
    # Combine almost coincident triangles to avoid creating a false black rim.
    good=area>.04
    radius=57. if g.name=='coat' else 38.
    centers=centers[good]
    area=area[good]
    nt=tri[good]/(2.*area[:,None])
    d,k=cKDTree(centers).query(positions,k=min(len(centers),80),distance_upper_bound=radius)
    np.clip(k,0,len(centers)-1,out=k)
    v=(centers[k]-positions[:,None,:])/np.maximum(d[:,:,None],.001)
    an=np.maximum(0.,np.einsum('ijk,ik->ij',v,n)-.035)
    cs=np.maximum(0.,-np.einsum('ijk,ijk->ij',v,nt[k]))
    a=area[k]/np.pi
    f=a*cs*an/np.maximum((d*d+a),.001)
    ao=np.minimum(.36,.57*np.sum(np.maximum(0.,1.-d/radius)*f,axis=1))
    edge=inv.reshape(-1,3)
    smooth=np.bincount(inv,weights=np.repeat(ao[edge].mean(axis=1),3))
    ao=ao*.72+.28*smooth/np.bincount(inv)
    c[:,:,:3]*=1.-ao[edge][:,:,None]
    g.batch=[(xyz,normals,c)]


def clothes(idx):
    if idx in (0,5,6,7):
        from fashion import tailored
        return tailored(idx)
    coat=Shape('coat')
    _body(coat,idx)
    pieces=[coat]
    for s in (-1,1):
        arm,fore,leg,shin=(Shape(part+str(s)) for part in ['arm','hand','leg','shin'])
        _sleeve(arm,fore,idx,s)
        _jeans(leg,shin,idx,s)
        pieces.extend([arm,fore,leg,shin])
    for piece in pieces:
        shade(piece)
    return pieces
