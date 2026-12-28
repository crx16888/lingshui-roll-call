"""Original winter tailoring for Lin Xia, Shen Xian and Xu Tang.

Profile dimensions in mm. Garments face -Z. The long coat skirts pivot at
the high hip, independently of the rigid torso. A shorter seated cut leaves
space for the chair and for the thigh bones to rotate into a seated pose.
Material tags in CUSTOM0.a: 1 hardware, 4 woven cloth, 6 leather, 8 neck.
The fitted naval outfit has separate 11 wool, 12 dark trim, 13 aged brass,
14 polished boot leather and 15 skin. All three outfits use the same rig.
"""
from math import cos, sin, pi
import numpy as np
from sculpt import Shape, c8, tint, unit
from winter_clothes import _curve, _loft, _front, _panel, _ginkgo, _sphere, _edge, _v, shade

# Shell, facings, knit lining, belt, fastener, tights, boot, skin, neck.
PALETTE = {
    0: ('e6dcc8:4','f2e9d8:4','b52339:4','d4c4a9:4','c19455:1',
        '403b40:4','362931:6','edb69c','d6a08c'),
    5: ('282b37:11','353948:11','181925:11','191822:12','bf9f72:13',
        '171722:11','171720:14','e7b197','cf9583'),
    6: ('b87646:4','cb8b59:4','e9dac0:4','764733:6','c89a52:1',
        '51433e:4','56332b:6','eab39c','d09b89')
}
HORN = '48332b:6'
DARK = '27212a:6'
GLASS = '24445a:1'


def _grid(g,q,col,tone=1.,reverse=False):
    """Open strip of cloth, avoiding a stretched cap across the leg opening."""
    q=np.asarray(q,dtype=float)
    n,m=q.shape[:2]
    ids=np.arange(n*m,dtype=np.int32).reshape(n,m)[:-1,:-1].ravel()
    t=np.vstack((np.stack([ids,ids+1,ids+m],1),np.stack([ids+1,ids+m+1,ids+m],1)))
    normals=unit(np.cross(np.gradient(q,axis=1),np.gradient(q,axis=0))).reshape(-1,3)
    if reverse:
        normals=-normals
        t=t[:,::-1]
    c=np.broadcast_to(c8(col),(n,m,4)).astype(float).copy()
    c[:,:,:3]*=np.asarray(tone)[...,None]
    g.raw((q.reshape(-1,3)*.001)[t],c.reshape(-1,4)[t],normals[t])


def _bevel(g,p,size,col,b=1.5,rot=None):
    # Use bevelled corners with a flat front rim on the camera body.
    a,h,d=np.asarray(size)*.5
    g.lathe([(-d*.001,a*.001,h*.001),(d*.001,a*.001,h*.001)],col,_v(p),
            axis='z',smooth=False,bevel=b*.001,rot=rot)


def _disk(g,p,r,d,col,n=10,axis='z'):
    """Domed front, flatter edge and banded rim."""
    g.lathe(
            [(-d*.0005,r*.00081,r*.00081),(-d*.00025,r*.001,r*.001),
             (d*.00045,r*.001,r*.001)],col,_v(p),n=n,axis=axis)


def _button(g,p,r,metal,centre=HORN):
    x,y,z=p
    _disk(g,(x,y,z),r+1.2,3.8,tint(metal,.69))
    _disk(g,(x,y,z-2.),r-1.,3.5,centre,9)
    _curve(g,[(x-1.8,y,z-4.),(x+1.8,y,z-4.)],.84,metal,4)


def _buckle(g,f,x,y,width,h,z,material):
    # Curved corners of a die-cast rectangular belt buckle.
    a=width*.5
    b=h*.5
    points=[(-a+4,-b),(0,-b),(a-4,-b),(a,-b+4),(a,b-4),(a-4,b),(0,b),
            (-a+4,b),(-a,b-4),(-a,-b+4),(-a+4,-b)]
    _curve(g,[f(x+u,y+v,z) for u,v in points],2.4,material,6)
    _curve(g,[f(x-a,y,z),f(x+2,y,z+2),f(x+a+3,y,z+2)],[2.0,1.9,1.44],material,5)


def _bodice(g,k,short):
    wool,lapel,knit,belt,metal=PALETTE[k][:5]
    extra={0:0,5:4,6:-2}[k]
    # Tangent changes below the bust, a raised waist and a narrow, sloped shoulder.
    profile=[(-105,167,121,0,7,.7),(-76,172,124,0,7,.87),(-26,173,124,0,7,.91),
             (13,168,120,0,7,.93),(46,163,116,0,5,.91),(82,151,110,0,4,.92),
             (111,137,103,0,4,.99),(127,128,99,0,3,.88),(147,123,96,0,3,.79),
             (163,124,97,0,3,.88),(178,126,98,0,3,.95),(194,131,102,0,3),
             (225,137,106,0,1),(246,140,110,0,0),(267,143,116,0,-4),
             (298,148,121,0,-6),(322,151,120,0,-6),(350,151,115,0,-4),
             (385,151,108,0,0),(418,155,101,0,2),(438,157,93,0,3),
             (450,154,86,0,3),(460,149,79,0,2),(468,134,73,0,2),(477,107,68,0,0,.94),
             (489,76,61,0,0,.84),(499,56,52,0,0,.78)]
    if short:
        profile=[(-47,172,130,0,7,.79),(-41,176,135,0,7,.95),(-16,174,130,0,6,1.)]+profile[3:]
    if not short:profile=profile[4:]
    profile=[(y,w+extra,d+extra*.39,*tail) for y,w,d,*tail in profile]
    def shape(x,y,z,a,ao):
        c=np.cos(a)
        s=np.sin(a)
        front=np.maximum(s,0.)
        princess=np.exp(-((np.abs(x)-66.)/43.)**2)
        bust=np.exp(-((y-314.)/60.)**2)
        z-=front*(8*princess-3.2)*bust
        creases=np.sin(10*a+.016*y)+.42*np.sin(17*a-.028*y)
        v=creases*(.95+2.1*np.exp(-((y-192)/51.)**2)+1.2*np.exp(-((y-103.)/23.)**2))
        v+=1.4*np.sin(6*a+y*.08)*np.exp(-((y-245.)/99.)**2)
        z-=s*v
        x+=c*v
        ao*=.995+v*.014-.14*(1.-s*s)**4*np.exp(-((y-345.)/101.)**2)
        ao*=1.-.18*np.exp(-((y-426.)/66.)**2)*front
        ao*=1.-.17*np.exp(-((y-154.)/22.)**2)
        if k!=0:
            z+=22.*np.clip((y-435.)/50.,0.,1.)*front**1.4
        ao*=1.-.11*np.exp(-((np.abs(x)-78.)/42.)**2)*np.exp(-((y-362.)/77.)**2)*front
        if k==0:
            ao*=1.-.14*np.exp(-((x+43.)/37.)**2)*np.clip((y-173.)/122.,0,1)*front
        if k==6:
            ao*=1.-.27*np.exp(-((x-58.)/74.)**2-((y-60.)/62.)**2)*front
    mesh=_loft(g,profile,wool,28,.89,shape)
    f=_front(mesh)
    b=_front(mesh,-1)
    # Pressed vertical seams in front and back.
    for j in [-1,1]:
        _edge(g,f,[(j*x,y,1.6) for x,y in [(91,89),(81,139),(71,181),(78,221),
                   (86,268),(87,300),(94,340),(100,366)]],tint(wool,.86),.93)
        _edge(g,b,[(j*x,y,1.6) for x,y in [(79,91),(61,136),(66,205),
                   (71,288),(90,367),(103,414)]],tint(wool,.85),1.)
    _edge(g,b,[(0,y,1.7) for y in [96,160,196,250,321,398,460]],tint(wool,.83),1.02)
    _opening(g,k,f)
    _belt(g,k,f,b,extra)
    if k==6:_camera(g,f,b)
    return f


def _opening(g,k,f):
    wool,lapel,knit,belt,metal=PALETTE[k][:5]
    # The inset pullover disappears into a double stand above the shoulder.
    if k!=0:
        # One continuous surface from the point of the V to the turned neck.
        # Flatten the front below the clavicles, taper to a round collar above.
        def ribs(x,y,z,a,ao):
            d=np.maximum(np.sin(a),0.)
            press=np.clip((y-454.)/34.,0.,1.)
            bias=(1.-press)*(1.-press)
            z-=bias*(d**.135-d)*np.interp(y,[237,303,405,460],[22.,42.,56.,71.])
            u=(.46+.49*press)*np.cos(a*16)
            if k==6:
                z+=(2.6+1.8*np.exp(-((y-437.)/15.)**2))*np.clip((483.-y)/12.,0.,1.)*d**.31
            x+=np.cos(a)*u
            z-=np.sin(a)*u
            y+=np.clip((y-455.)/64.,0.,1.)*(1.1*np.sin(a*5.)-3.7*np.sin(a+.36))
            ao*=.987+(.016+.05*press)*u
        knit_ring=_loft(g,[(232,11,24,0,-87,.84),(251,24,25,0,-94,.93),
                 (273,43,33,0,-94),(306,57,42,0,-95),(328,68,49,0,-87),
                 (350,77,54,0,-74),(381,81,55,0,-66),(410,86,57,0,-54),
                 (420,87,63,0,-44),(437,87,66,0,-34),(450,84,67,0,-24),
                 (461,80,68,0,-14),(472,75,65,0,-9),(481,69,63,0,-6,.91),
                 (485,65,61,0,-4,.76),(488,66,65,0,-4),(494,62,62,0,-4),
                 (505,56,56,0,-4),(514,55,55,0,-4),(519,55,56,0,-4,.86),
                 (522,54,55,0,-4),(524,51,52,0,-4),(523,44,47,0,-4,.87),
                 (515,39,41,0,-4,.57)],knit,32,.99,ribs)
        _curve(g,knit_ring[15,:17],1.17,tint(knit,1.15),4)
    for j in [-1,1]:
        # Lapel with a raised gorge and a true folded notch at the collar.
        rows=[]
        for y,xi,xo,lift,shade in [(211,3,8,8,.84),(263,14,54,10,.98),
                     (307,27,91,12,1.),(350,38,127,13,1.),
                     (374,45,108,14,.99),(385,48,98,15,.94),
                     (391,50,91,15,.82),(394,51,122,17,1.05),
                     (430,55,104,12,1.),(454,55,91,16,.96),
                     (471,53,80,22,.92),(483,51,69,23,.94)]:
            if k==0:
                xi*=.52
            elif k==6:
                lift+=2.54
            x1,x2=sorted((xi*j,xo*j))
            drop=4. if y==350 else (5. if y==394 else 0.)
            rows.append((y,x1,x2,lift,-drop*j,shade))
        edge=_panel(g,f,rows,lapel,3.,8.,n=6)
        _curve(g,edge[:,0 if j>0 else -1]-[0,0,.55],1.24,tint(lapel,.82),5)
        _curve(g,edge[:8,5 if j>0 else 1]-[0,0,.85],.89,tint(lapel,1.11),4)
        # The standing collar curves towards the nape.
        _curve(g,[f(68*j,458,5),(j*75,480,-30),(j*67,494,16),(j*49,498,50)],
               [8,11,12,6],lapel,7)
        if k!=0:
            # Shoulder tabs in a harder finish with a single bright stud.
            _panel(g,f,[(427,*sorted([100*j,142*j]),6,-6*j),
                        (450,*sorted([95*j,145*j]),7,-6*j)],tint(wool,1.12),3.,7.,n=4)
            _button(g,f(112*j,439,11.),5.2,metal,tint(metal,.83))
        for y,x in [(91,32),(199,34)]:
            if k==6 and y<100: continue
            _button(g,f(x*j,y,4),8.35 if k!=5 else 7.5,metal,metal if k==5 else HORN)
    _edge(g,f,[(5,y,2.) for y in [86,127,176,205,236,273]],tint(wool,.84),1.2)
    if k==0:
        _ginkgo(g,f(67,343,21),1.13)
        _silk(g,f)
    elif k==5:
        # Eight-point navigation star on a fine chain.
        _edge(g,f,[(-51,476,24),(-47,458,24),(-41,438,18),(-36,419,13),(-18,394,12),
                   (0,379,12),(19,394,12),(37,419,13),(42,438,18),(47,458,24),(51,476,24)],metal,1.1)
        x,y,z=f(0,373,15)
        _disk(g,(x,y,z),11,3.,metal,14)
        _disk(g,(x,y,z-2),9.4,2.6,'444956:1',14)
        for i in range(8):
            t=i*pi/4
            r=9 if i%2==0 else 6
            _curve(g,[(x,y,z-4),(x+cos(t)*r,y+sin(t)*r,z-4)],(1.72,.23),'f0d3a3:1',4)
    else:
        _edge(g,f,[(j,380,22) for j in [70,78,92]],'c89b6f:1',1.35)


def _silk(g,f):
    """Fluted two-turn scarf with narrow hemstitch and a soft bias at each lip."""
    knit=PALETTE[0][2]
    def wrap(x,y,z,a,ao):
        s=np.maximum(0.,np.sin(a))
        w=np.clip((y-426.)/100.,0.,1.)
        x*=.937
        z*=.981
        y-=9.*w+6.*w*s
        y+=np.cos(a+.21)*(10.-20*w)-s*(19.-10.*w)+2.9*np.cos(3*a+2*w)
        z-=np.sin(a)*3.1*np.sin(5*a+w*3.)+s*9.
        x+=5.*s
        ao*=.971+.022*np.cos(11*a-w*6)
    neck=_loft(g,[(422,85,88,0,0,.68),(433,105,110,0,0,.89),(445,111,118),
                   (454,112,116,0,0,.89),(462,111,121),(472,118,121),
                   (478,111,114,0,0,.72),(482,116,122,0,0,.94),
                   (495,114,123),(505,110,121,0,0,.88),(514,109,119),
                   (524,97,116),(533,91,98),(537,73,79,0,0,.95),
                   (532,59,64,0,0,.81),(521,49,52,0,0,.63),
                   (509,34,38,0,0,.53)],knit,32,.89,wrap)
    for band in [5,10]:
        _curve(g,np.vstack([neck[band],neck[band][0]]),1.11,tint(knit,1.13),4)
    def flap(x,y,h):
        u=np.clip((y-210)/229.,0.,1.)
        pos=f(x,y)
        pos[2]=np.interp(y,[178,219,277,317,370,415,437,466],
                        [-131.,-135.,-154.,-160.,-146.,-133.,-130.,-99.])
        pos[2]+=3.4*sin(.15*x-.023*y)+1.46*cos(.26*x+.056*y)+.00115*x*x-h
        pos[0]-=5.*cos(u*pi*1.6)
        return pos
    _panel(g,flap,[(232,-28,29,2,-6,.77),(241,-28,30,3,-6),
                   (275,-23,35,4),(320,-29,36,5),(370,-24,23,2),
                   (415,-29,18,0),(457,-17,14,-6)],tint(knit,.85),3.,9.,n=7)
    rows=[(179,-83,-16,6,-8,.92),(186,-84,-15,6,-8),(195,-86,-15,6,-8),
          (203,-86,-16,6,-8),(222,-89,-17,7,-8),(241,-89,-19,9),
          (291,-85,-7,7),(318,-81,-4,7),(341,-77,-4,5),(382,-77,-6,6),
          (407,-73,-4,8),(428,-66,4,6),(449,-69,-3,-9)]
    cloth=_panel(g,flap,rows,tint(knit,1.04),4.4,9.,n=10)
    for i in range(1,10):
        v=cloth[0,i]
        _curve(g,[v,v+[.45*i,-11+1.6*sin(i),-3*cos(i)]],[1.9,1.11],knit,4)
    for band in [1,3]:
        _curve(g,cloth[band]-[0,0,1.],1.05,tint('d86866:4',1.07),5)


def _belt(g,k,f,b,extra):
    wool,lapel,knit,belt,metal=PALETTE[k][:5]
    # Selected colourways share the high waist but differ in band and fitting.
    w=extra
    r=_loft(g,[(124,131+w,103,0,3,.79),(127,133+w,106,0,3),
               (132,132+w,105,0,3),(144,131+w,104,0,3),(159,130+w,104,0,3),
               (164,132+w,104,0,3),(166,130+w,101,0,3,.91)],
            belt,28,.89)
    belt_front=_front(r)
    for band in [2,4]:
        _curve(g,r[band,:15],.91,tint(belt,1.28),4)
    xoff={0:3,5:0,6:-27}[k]
    end=-1 if k==6 else 1
    # Double thickness at the overlaid tip, rounded leather keeper and rivet.
    xl,xr=sorted([xoff-18*end,xoff+64*end])
    _panel(g,belt_front,[(130,xl+5,xr-5,3),(134,xl,xr,4),(156,xl,xr,4),
                        (160,xl+5,xr-5,3)],tint(belt,1.07),1.,5.,4)
    _buckle(g,belt_front,xoff,145,54,34,9,metal)
    centre=xoff+37*end
    _panel(g,belt_front,[(124,centre-4,centre+4,4),(131,centre-5,centre+5,7),
                    (158,centre-5,centre+5,7),(165,centre-4,centre+4,4)],
           tint(belt,1.25),.65,4.,2)
    _disk(g,belt_front(xoff-14*end,145,5.),2.1,2.,tint(metal,.6),6)
    for j in [-1,1]:
        x=j*82
        _panel(g,belt_front,[(123,x-6,x+6,4),(136,x-7,x+7,5),
                             (163,x-7,x+7,5),(169,x-6,x+6,3)],tint(wool,.92),1.,5.,3)
    if k!=6:
        for x in [48,58]:
            _disk(g,belt_front(x,144,6.),2.5,2.,metal,7)
    if k==5:
        # Linked chain from the outer belt loop to a retained front ring.
        chain=[]
        for i in range(13):
            t=i/12.
            x=17+88*t
            y=133+8*t-41*sin(t*pi)
            p=f(x,y,13)
            chain.append(p)
            if i%2==0:
                _sphere(g,p,(2.2,2.2,2.2),metal,n=6,rings=4)
        _curve(g,chain,1.16,tint(metal,.84),5)
    elif k==0:
        _panel(g,f,[(74,-91,-67,9,-6),(96,-81,-53,9,-5),
                    (126,-62,-36,10,-4),(142,-51,-26,13,-2)],belt,2.,5.,n=3)


def _camera(g,f,b):
    """Xu's mirrorless rangefinder, leather half case and an asymmetric strap."""
    leather='6e432e:6'
    metal='c6b799:1'
    body='292528:6'
    rows=[]
    for y,x,lift in [(71,51,17),(111,28,17),(143,4,20),(179,-12,13),(210,-21,12),
                     (254,-43,10),(292,-51,21),(326,-57,23),(366,-72,24),
                     (390,-83,24),(432,-94,24),(462,-96,10)]:
        rows.append((y,x-12,x+12,lift,0))
    strap=_panel(g,f,rows,leather,2.,6.,n=4)
    _curve(g,strap[:,1]-[0,0,.7],.96,'cb9d6c:4',4)
    _buckle(g,f,-51,294,27,20,26,'bf945b:1')
    _curve(g,[(-96,461,-67),(-90,477,-35),(-85,477,15),(-79,471,51)],
           [10.,11.,11.,10.],leather)
    _panel(g,b,[(109,110,137,10),(143,97,121,12),(206,61,84,9),
                (253,26,49,9),(290,-1,22,9),(342,-31,-9,9),
                (366,-44,-22,9),(415,-69,-46,8),(438,-83,-59,7),(466,-94,-69,7)],
           leather,2.,5.,n=4,side=-1)
    _curve(g,[b(123,123,11),(140,107,34),(146,106,-17),(136,98,-83),
              (119,95,-151)],[9,9,9,8.,6.],leather)
    c=Shape('camera')
    _bevel(c,(0,0,0),(132,83,53),body,6.)
    _bevel(c,(0,-9,0),(135,60,54),leather,5.)
    _bevel(c,(0,-37,-1),(135,6,54),tint(leather,.67),2.)
    _bevel(c,(0,29,0),(133,18,54),metal,3.)
    _bevel(c,(0,37,-4),(45,21,38),tint(metal,.83),3.)
    _bevel(c,(0,45,-11),(33,10,23),body,2.)
    _bevel(c,(-51,-4,-26),(22,54,16),body,5.)
    for x,y,r in [(-43,41,11),(44,42,13),(-58,41,4)]:
        _disk(c,(x,y,3),r,7,body,12,'y')
        _disk(c,(x,y+3,3),r-3,3,metal,10,'y')
    for z,r,d,col in [(-26,34,8,metal),(-35,31,13,body),(-44,32,8,'5a5351:6'),
                      (-51,30,7,body),(-56,29,4,metal),(-59,27,5,'141721:6'),
                      (-62,21,2,GLASS),(-63.3,16,2,'11121e:1'),(-64.3,11,1.,'24273c:1')]:
        _disk(c,(6,-3,z),r,d,col,16)
    # Lens glint, release, AF window and strap anchors.
    _sphere(c,(-1,5,-65),(4.5,2.9,.4),'80aeb6:1',n=7,rings=4)
    _sphere(c,(8,-7,-65),(1.8,1.6,.5),'c1d1e0:1',n=6,rings=4)
    _disk(c,(43,4,-28),3.1,3.5,'a74a33:1',7)
    _bevel(c,(-45,27,-28),(16,7,3),'44444a:1',.7)
    _bevel(c,(44,25,-28),(24,5,2),body,.8)
    for j in [-1,1]:
        _disk(c,(66*j,22,-8),6,6,metal,8,'x')
        _curve(c,[(67*j,23,-8),(69*j,35,-7),(56*j,39,-7)],1.51,metal)
    g.insert(c,(.055,.056,-.143),(-4,-9,-11))


def _skirt(g,k):
    """Internal layers visible in the walking slit. Opaque tights underneath."""
    col=['46353b:4','702536:4','5e3932:4'][[0,5,6].index(k)]
    lo={0:-205,5:-240,6:-263}[k]
    if k==6:
        _plaid(g,lo)
        return
    def folds(x,y,z,a,ao):
        k0=np.clip((28.-y)/232.,0.,1.)
        x+=np.cos(a)*(2.2*k0*np.cos(14*a))
        z-=np.sin(a)*(1.65*k0*np.cos(14*a))
        ao*=.87+.12*k0+.044*np.cos(14*a)
    q=_loft(g,[(lo,171,123,0,1,.74),(lo+6,172,125,0,1,.95),
               (lo+30,171,124),(lo+72,168,120),(-105,164,115),
               (-59,160,111),(0,154,105),(52,142,99)],col,32,.88,folds)
    if k==5:
        f=_front(q)
        _panel(g,f,[(lo+1,12,126,6,1),(lo+19,5,124,6),
                    (-163,-13,121,7),(-67,-28,99,8),(0,-36,98,5)],tint(col,1.18),3.,7.,n=6)
        _edge(g,f,[(12,lo+1,7),(5,lo+19,7),(-13,-163,8),(-28,-67,9),(-36,0,6)],'421a26:4',1.7)


def _plaid(g,lo):
    """A woven check continuous around each pleat, right down to the fold."""
    weft=np.r_[np.arange(3)[:,None]*62.+np.array([[0.,3.,28.,36.]])].ravel()+lo
    y=np.r_[weft,-69.,8.,56.][:,None]
    pattern=np.arange(12)[:,None]+np.array([[0.,.072,.48,.61]])
    t=pattern.reshape(1,-1)*2*pi/12.+.02*np.sin(.022*y)
    k0=np.clip((28.-y)/232.,0.,1.)
    w=np.interp(y,[lo,-120.,-59.,0.,56.],[186,178,165,154,142])
    d=np.interp(y,[lo,-120.,-59.,0.,56.],[154,139,118,107,99])
    c,m=np.cos(t),np.sin(t)
    fold=np.cos(12*t+.3)
    r=k0*fold*3.2
    x=np.sign(c)*np.abs(c)**.88*(w+r)
    z=-np.sign(m)*np.abs(m)**.88*(d+r)
    q=np.stack([x,y+k0*(fold*1.45+np.sin(3*t)*1.7),z],2)
    n,m=q.shape[:2]
    normal=unit(np.cross(np.roll(q,-1,axis=1)-np.roll(q,1,axis=1),np.gradient(q,axis=0)))
    i=np.arange((n-1)*m)
    j=i//m*m+(i+1)%m
    tri=np.stack([np.stack([i,j,i+m],-1),np.stack([i+m,j,j+m],-1)],1).reshape(-1,3)
    col=np.stack([c8(t) for t in ['c48d5e:4','6a3a30:4','281e25:4','472a29:4']])
    rgb=(.5*col[i%m%4]+.5*col[(i//m)%4])
    light=(.88+.15*k0+.038*fold).ravel()
    rgb=np.repeat(rgb,2,axis=0)[:,None,:]*np.ones((1,3,1))
    rgb[:,:,:3]*=light[tri,None]
    g.raw(q.reshape(-1,3)[tri]*.001,rgb,normal.reshape(-1,3)[tri])


def _hem(g,k):
    wool=PALETTE[k][0]
    lining={0:'af8b72:4',5:'841f36:4',6:'6b3a28:4'}[k]
    low={0:-334,5:-535,6:-211}[k]
    span={0:216,5:265,6:211}[k]
    slit={0:.078,5:.567,6:.39}[k]
    n={0:32,5:36,6:26}[k]
    # Long, asymmetric vent. Sections are aligned with gravity, apart from a
    # slightly higher leading corner and two broad folds over the back panel.
    levels=np.array([low,low+5,low+13,low*.845,low*.687,low*.52,low*.36,
                     low*.22,low*.114,-10.,12.,42.,62.,79.,89.,99.])
    weight=np.clip((33-levels)/(-low+33),0.,1.)
    contour=np.array([[0.,171,129],[.07,178,140],[.15,183,149],
                      [.27,188,154],[.55,196+(span-218)*.32,163],
                      [.78,203+(span-218)*.58,170],[1.,span,175 if k!=5 else 214]])
    u=np.linspace(0.,1.,n+1)[None,:]
    fall=np.clip((-levels[:,None]+24.)/(-low+24),0.,1.)
    slit_scale=fall**1.15 if k!=0 else np.clip((fall-.54)/.46,0.,1.)**2.2
    phase=slit*slit_scale-.027*(1.-fall)
    t=(pi*.5 + phase)+(2*pi-phase*2)*u+fall*(.059 if k==6 else -.039)
    c,s=np.cos(t),np.sin(t)
    r=np.interp(weight,contour[:,0],contour[:,1])[:,None]
    d=np.interp(weight,contour[:,0],contour[:,2])[:,None]
    if k==6:
        d+=13.*weight[:,None]
    top=levels[:,None]>=33
    r=np.where(top,np.interp(levels[:,None],[33,42,62,79,89,99],[171,170,164,157,142,137]),r)
    d=np.where(top,np.interp(levels[:,None],[33,42,62,79,89,99],[129,125,121,116,107,100]),d)
    crease=(np.sin(7*t+.33*fall)+.51*np.cos(13*t-.42*fall))
    off=crease*(1.+fall*5.)
    # Front folds roll over, exposing a sliver of contrasting lining.
    curl=np.exp(-((u-.0)/.047)**2)+np.exp(-((u-1.)/.053)**2)
    side=(u-.5)*2.
    x=np.sign(c)*np.abs(c)**.90*(r+off)+side*curl*fall*3.
    z=-np.sign(s)*np.abs(s)**.90*(d+off)+4.+13.*fall**2+curl*fall*4.
    y=levels[:,None]-74.+fall*(5.*np.sin(t*3.)+4.*np.cos(t*5.)+
             np.maximum(0,s)**5*(22.+side*10.)+np.minimum(0.,s)*18.)
    if k==0:
        # Bow out the leading quarters over the knees, keeping the centre
        # front slim and the overlapping bottom corners light.
        z-=fall**1.52*np.maximum(s,0.)**.52*(19.+18.*np.abs(c))
        x+=fall**1.68*c*10.
    if k==5:
        y+=fall*(curl*39.+np.maximum(0.,s)**1.5*28.)
        z+=14.*curl*fall**3+15.*np.maximum(0.,-s)**2*fall**2
    xyz=np.stack([x,y,z],axis=-1)
    ao=(.985+.063*crease)*(1.-.115*curl)
    ao[0]*=.76
    ao[-2:]*=.92
    _grid(g,xyz,wool,ao)
    xi=x-c*4.
    zi=z+s*4.
    yi=y+1.2
    inside=np.stack([xi,yi,zi],axis=-1)
    _grid(g,inside,lining,.86+.051*crease,True)
    for i in [0,-1]:
        _grid(g,np.stack([xyz[:,i],inside[:,i]],1),lining,.94,reverse=i==-1)
        _grid(g,np.stack([xyz[i],inside[i]],0),lining,.84,reverse=i==0)
        _curve(g,xyz[:,i],1.7,tint(wool,1.08),4)
        if k==5:
            strip=xyz[:,i].copy()
            strip[:,0]+=(1 if i==0 else -1)*6.*fall[:,0]
            strip[:,2]+=2.
            _grid(g,np.stack([xyz[:,i],strip],1),tint(lining,1.21),.97,reverse=i==0)
    _curve(g,xyz[1],1.4,tint(wool,.82),4)
    for col in [3,n-3]:
        # Angled welt, side seam and high-hip bar tack.
        i=len(xyz)-4
        nudge=-1 if col==3 else 1
        welt=[]
        for w in [0.,.5,1.]:
            row=i-int(w*4.)
            pt=xyz[row,col]*(.95-.65*w)+xyz[row,col-nudge]*(.05+.65*w)
            radial=np.array([np.sign(pt[0])*.69,0.,-.72])
            welt.append(pt+radial*4.)
        _curve(g,welt,[8.5,9.5,8.5],tint(wool,.77),7)
        _curve(g,np.array(welt)-[0.,0.,3.5],[6.8,7.4,6.8],tint(wool,1.02),6)
        _disk(g,welt[-1]-[0.,0.,6.],4.,4.,PALETTE[k][4],6)
    if k==5:
        # Edged half-belt and split tails on Shen's long coat.
        _curve(g,xyz[:,n//2]+[0.,0.,1.],1.75,tint(wool,.6),4)


def _hands(g,s,k):
    # Palm and four separate metacarpal rays. Gradually turn the finger pads
    # toward the palm, leaving a small open space at the thumb-index web.
    skin=PALETTE[k][-2]
    _loft(g,[(-331,8,26,-4*s,0,.88),(-321,11.,33,-3*s,-1,.96),
             (-306,12.8,34.5,-1.5*s,-2),(-286,14.5,34,0,-2),
             (-266,15.8,29,0,0),(-245,15,24,0,1,.95),(-213,17,27,0,1,.73)],
          skin,12,.88)
    nail={0:'e5ad9b',5:'b87573',6:'dea084'}[k]
    _loft(g,[(-348,3,4,-24*s,-44),(-345,7,7,-23*s,-45),(-335,8.5,8.5,-22*s,-45),
             (-321,8,9,-21*s,-45,.98),(-310,9,10,-19*s,-43),(-292,11,12,-13*s,-36),
             (-278,11.5,11,-9*s,-27),(-264,8,8,-5*s,-19)],skin,8)
    _sphere(g,(-20*s,-337,-53),(5,7,1.35),nail,n=6,rings=4)
    for i in range(4):
        z0=(i-1.5)*17.4-1.
        y0=(-310,-314,-311,-306)[i]
        length=(86,93,86,71)[i]
        r=(8.8,9.15,8.6,7.6)[i]
        curl=(20.,25.,29.,32.)[i]+1.8*sin(i+s*1.5)
        def pos(t):
            return (-s*(1.+curl*t**1.61-2.3*sin(t*pi)),y0-length*t+(5.+1.94*i)*t*t,
                    z0+(i-1.43)*2.75*t-(2.+1.6*i)*t*t)
        line=[]
        for t,rad,light in [(1,.33,.91),(.958,.74,.98),(.815,.78,1.),
                            (.71,.87,1.01),(.47,.98,1.02),(.28,.94,.98),
                            (.12,1.1,1.),(.0,.94,.91)]:
            x,y,z=pos(t)
            line.append((y,r*rad*1.075,r*rad,x,z,light))
        _loft(g,line,skin,7,.95)
        x,y,z=pos(.878)
        _sphere(g,(x+6.55*s,y,z),(1.5,7.,4.1),nail,6,(0,0,-s*28),4)


def _arms(arm,fore,s,k):
    col,lapel,knit,belt,metal=PALETTE[k][:5]
    delta={0:0.,5:-.48,6:-.4}[k]
    def dress(x,y,z,a,ao):
        # Diagonal compression around a bent elbow, clean sleeve head above it.
        env=.21+.78*np.exp(-((y+242.)/63.)**2)+.41*np.exp(-((y+56.)/38.)**2)
        env*=np.clip((51.-y)*.0165,0.,1.)
        wave=env*(1.78*np.cos(y*.125+2.77*np.sin(a*2+s))+1.28*np.sin(7*a+y*.04))
        # Fabric compresses just above a bent elbow and fans out toward
        # the outside seam. Suppress the ripple inside the pivot itself.
        bunch=np.exp(-((y+262.)/35.)**2)
        wave+=bunch*1.62*np.cos((y+276.)*.224+2.15*np.cos(a-s*.5))
        wave*=np.clip((-y-6.)/46.,0.,1.)*.64+.36
        if k==5:
            # Bias-cut sleeve. Tension runs diagonally across the elbow.
            env2=np.exp(-((y+256.)/59.)**2)+.44*np.exp(-((y+34.)/42.)**2)
            wave+=env2*1.87*np.sin(y*.171+3.61*np.cos(a+s*.35))
            ao*=1.-.183*np.exp(-((np.sin(a)+.39)/.18)**2)*np.maximum(s*np.cos(a),0.)
            ao*=1.-.087*env2+.017*wave
        x+=(wave+delta)*np.cos(a)
        z-=(wave+delta)*np.sin(a)
        y+=env*(2.6*np.sin(a*2+y*.039)-1.04*np.sin(a*4-y*.067))
        ao*=.989+wave*.018-.155*np.maximum(0.,-s*np.cos(a))**2
    _loft(arm,[(-331,19,21),(-319,34,38,0,2,.97),(-307,39,43,0,1,.99),
               (-294,42,47,0,1),(-284,41,46,0,1),(-277,41,46,0,1),
               (-267,41,47,0,1),(-254,40,46),
               (-239,41,47,0,2,.96),(-221,40,47,0,1),(-201,41,49),(-182,41,49),
               (-151,41,50),(-119,42,51),(-84,44,54),(-46,45,57,-s,0),
               (-32,46,58,-s*3,0),(-19,45,58,-s*4,0),(-4,42,55,-s*7,0),
               (7,38,51,-s*11,0),(16,31,44,-s*16,2),(22,24,37,-s*25,2),
               (27,15,26,-s*32,2),(31,9,12,-s*40,2)],col,20 if k==5 else 14,.94,dress)
    _loft(fore,[(-231,35,37,0,0,.83),(-226,37,40),(-209,37,40),(-193,38,42),
                (-173,37,42),(-146,37,43),(-128,38,43),(-106,39,44),
                (-85,40,46),(-65,41,44),(-45,39,45,0,1,.96),
                (-28,39,43,0,0,.98),(-15,38,42),(-1,36,40),(13,34,38),
                (28,28,32),(40,17,21)],col,20 if k==5 else 14,.94,dress)
    if k==5:
        from shen_tailor import hand
        _officer_cuff(fore,s)
        hand(fore,s,PALETTE[k][-2])
        return
    _loft(fore,[(-236,28,32,0,0,.67),(-231,33,35),(-221,33,35)],
          tint(knit,.65),12,.89)
    _loft(fore,[(-219,38+delta,42+delta,0,0,.81),(-215,39+delta,43+delta),
                (-195,40+delta,44+delta),(-192,39+delta,43+delta,0,0,.92)],
          belt if k!=6 else tint(col,.89),14,.88)
    _sphere(fore,(33*s,-204,-26),(4.5,7,7),metal,8,(0.,35*s,0.),5)
    _sphere(fore,(35*s,-204,-28),(3.,4.,4.),DARK,6,(0.,35*s,0.),4)
    if k==0 and s==1:
        _loft(fore,[(-247,17,27),(-244,18,27),(-236,18,27)],'624034:6',12)
        _disk(fore,(18,-241,0),10.7,6.,metal,12,'x')
        _disk(fore,(21,-241,0),8.7,2.,'f5e7cc:1',10,'x')
        _curve(fore,[(22,-244,-4),(22,-241,0),(22,-241,6)],.7,'5b423b',4)
    elif k==5:
        # Enamel bar above the cuff.
        _sphere(fore,(35*s,-175,-21),(4,4.5,7),metal,7,(0,34*s,0),4)
    _hands(fore,s,k)


def _boot(g,k,s):
    leather=PALETTE[k][6]
    metal=PALETTE[k][4]
    ink=tint(leather,.49)
    def bend(x,y,z,a,ao):
        # A tapered shoe last with raised heel seat and shallow toe spring.
        r=np.clip((z+103.)/110.,0.,1.)
        r=r*r*(3.-2.*r)
        x*=1.-.29*r
        x-=s*5.5*np.clip((-z-68.)/124.,0.,1.)
        y+=r*37.*np.clip((-y-348.)/66.,0.,1.)
        y+=np.clip((-z-159.)/36.,0.,1.)**2*8.
        ao*=1.-.054*r
    def layer(line,col,n=14):
        _loft(g,[(y,x,d,0,zc,h) for y,x,d,zc,h in line],col,n,.86,bend)
    # Shaped stacked heel, small heel cap, dark outsole and contrasting welt.
    _loft(g,[(-485,21,24,0,25,.75),(-481,23,26,0,25,.88),
             (-448,28,32,0,21),(-439,30,34,0,20)],ink,12,.65)
    layer([(-485,40,115,-67,.68),(-482,44,123,-69,.92),
           (-476,45,124,-69,1.),(-472,45,124,-69,.84)],'211f24:6')
    layer([(-475,45,124,-69,.91),(-472,46,125,-69,1.),(-469,45,124,-69,.98)],tint(leather,1.17))
    layer([(-471,44,123,-69,.93),(-461,43,122,-69,1.),(-450,43,119,-67,1.),
           (-440,43,108,-59,1.),(-434,42,78,-28,1.),(-420,42,63,-15,.98),
           (-404,43,56,-8,1.),(-386,44,52,-4,1.),(-365,42,46,-1,1.),
           (-347,38,43,0,.93),(-331,36,42,2,.95)],leather,16)
    # The inner and outer curves of a calf differ at the widest point.
    profiles=[(-354,36,43,0,0,.88),(-341,38,45,0,0,.94),(-327,36,41,0,1,1.),
              (-316,38,43,0,2,.98),(-305,36,42,0,2,.86),(-294,38,42,0,2),
              (-267,37,43,0,4),(-241,39,45,0,8),(-208,44,48,0,11),
              (-173,49,54,s*2,13),(-141,51,57,s*3,13),
              (-112,51,56,s*3,11),(-84,48,52,s*2,8),
              (-62,47,51,0,4,.97),(-50,47,52,0,3,.87)]
    def calf(x,y,z,a,ao):
        crinkle=np.exp(-((y+319.)/43.)**2)
        dip=np.cos(a*2.2+y*.172)*crinkle
        x+=np.cos(a)*dip*3.
        z-=np.sin(a)*dip*2.
        y+=crinkle*(4.*np.sin(a*2.+y*.065)+2.1*np.sin(a*3.-.54))
        ao*=1.+dip*.07
    _loft(g,profiles,leather,16,.97,calf)
    cuff=tint(leather,1.1)
    _loft(g,[(-73,48,53,0,5,.9),(-68,49,54,0,4),(-45,49,54,0,2),
             (-42,48,53,0,2),(-44,44,50,0,2,.7)],cuff,16,.94)
    _curve(g,[(s*28,-358,26),(s*33,-317,24),(s*32,-257,30),
              (s*41,-195,37),(s*49,-122,37),(s*41,-70,30)],1.23,tint(leather,1.5),4)
    if k==5:
        _loft(g,[(-365,42,47,0,-1,.91),(-353,43,47),(-348,41,45)],DARK,14,.84)
        _sphere(g,(s*34,-355,-26),(5.,6.,6.),metal,7,rings=4)
    else:
        _curve(g,[(s*42,-67,21),(s*46,-60,-16),(s*30,-56,-42),
                  (s*7,-58,-51)],[4.,5.,5.,4.],tint(leather,.73),6)
    _sphere(g,(s*35,-58,-37),(4.,5.8,5.8),metal,7,rings=4,rot=(0,31*s,0))


def _legs(leg,shin,k,s,short):
    base=PALETTE[k][5]
    def tension(x,y,z,a,ao):
        t=np.clip((y+204.)/198.,0.,1.)
        x+=s*(4.*np.exp(-((y+216.)/91.)**2)-7.*t)
        # Behind the fitted skirts, reserve clearance for the swinging leg.
        # Relax toward the full silhouette before the leg emerges at the hem.
        if not short:
            inside=np.clip((y+{0:327,5:234,6:355}[k])/(88. if k==6 else 56.),0.,1.)
            x*=1.-.11*inside
            z*=1.-.14*inside
            x-=s*(16. if k==6 else 10.)*inside
        # Softly bend in toward the knee, then outside along the shin.
        x-=s*9.*np.clip((-y-244.)/175.,0.,1.)
        knee=np.exp(-((y+427.)/38.)**2)
        z-=4.*np.maximum(0.,np.sin(a))**3*knee
        ao*=1.-.17*np.maximum(0.,-s*np.cos(a))**3
        ao*=1.-.15*t
    _loft(leg,[(-460,18,25,0,0,.96),(-444,34,38,0,-2,.99),
               (-434,40,41,0,-2),(-424,43,44,0,-3),(-402,45,50,0,-4),
               (-379,46,53,0,-2),(-358,49,54,0,0),(-331,53,57,0,0),
               (-298,57,63,0,1),(-266,61,67,0,0),(-231,65,71,0,2),
               (-193,68,78,0,4),(-160,70,81,0,6,.95),(-122,72,88,0,7,.87),
               (-95,73,90,0,7,.81),(-54,67,81,0,7,.76),(-5,57,69,0,7,.66),
               (35,42,58,0,6,.62)],base,14,.98,tension)
    _loft(shin,[(-93,39,45,0,7,.74),(-50,42,46,-s*2,2),(-31,42,47,-s*4,0),
                (-13,44,49,-s*7,-2),(5,45,53,-s*9,-4),
                (18,45,53,-s*10,-4),(33,43,50,-s*10,-3),(45,39,44,-s*9,-2)],base,14)
    _boot(shin,k,s)


def _join_sleeves(g,k):
    """Soften the elbow with a common shading envelope across both bones.

    Blend the normals through an oval midway between the resting axes.
    Keep a little of the real folds and cap shading for raised arms.
    """
    p,n,c=g.batch[0]
    arm=g.name.startswith('arm')
    sign=-1 if '-' in g.name else 1
    x,y,z=p.transpose(2,0,1)*1000.
    y=y+(295. if arm else 0.)
    weight=.88*np.clip((64.-np.abs(y))/36.,0.,1.)
    # Both capped parts retain their own shading near the pivot axis.
    weight*=np.clip((np.hypot(x,z)-22.)/15.,0.,1.)
    up=-1 if arm else 1
    radial=np.stack([x,np.zeros_like(z),z*.81],2)
    radial[:,:,1]=up*(.164*radial[:,:,2]-.043*sign*x)
    n=unit(n*(1.-weight[:,:,None])+unit(radial)*weight[:,:,None])
    # Even out the two meshes' slightly different occlusion bakes at the seam.
    wool=c8(PALETTE[k][0])[:3]
    w=weight[:,:,None]*.85
    c[:,:,:3]=c[:,:,:3]*(1.-w)+w*wool*.963
    g.batch=[(p,n,c)]


def _join_knees(g,k):
    """Preserve the outer patella, with a soft gradation into the boot."""
    p,n,c=g.batch[0]
    thigh=g.name.startswith('leg')
    sign=-1 if '-' in g.name else 1
    x,y,z=p.transpose(2,0,1)*1000.
    y=y+(440. if thigh else 0.)
    radius=np.hypot(x+sign*9.,z+3.)
    w=.78*np.clip((51.-np.abs(y))/31.,0.,1.)*np.clip((radius-28.)/12.,0.,1.)
    w*=np.clip((y+42.)/17.,0.,1.)
    w=w[:,:,None]
    radial=unit(np.stack([x+sign*9.,np.zeros_like(x),.85*(z+3.)],2))
    n=unit(n*(1.-w)+radial*w)
    c[:,:,:3]=c[:,:,:3]*(1.-w)+c8(PALETTE[k][5])[:3]*w*.98
    g.batch=[(p,n,c)]



# Shen's naval coat. Nothing moves the upper hips independently of the existing
# hem bone. The lower panel is closed, with its own lining and bound edges.
def _brass(g,p,r=10.,metal=None):
    """Raised brass rim, recessed face and small central boss."""
    metal=metal or PALETTE[5][4]
    x,y,z=p
    _disk(g,(x,y,z),r+1.9,4.,'131522:11',16)
    _disk(g,(x,y,z-2.1),r,4.,metal,16)
    _disk(g,(x,y,z-3.85),r*.829,1.68,tint(metal,.53),16)
    _sphere(g,(x,y,z-4.84),(r*.716,r*.716,r*.317),tint(metal,.94),14,rings=7)
    if r>8.:
        # A shallow pair of chevrons echoes the engraving on the clasp.
        for high in (.12,-.12):
            points=[]
            for u in [-.412,-.233,0.,.233,.412]:
                v=high-.133+.48*abs(u)
                depth=.317*r*np.sqrt(1.-(u*u+v*v)/(.716*.716))
                points.append((x+u*r,y+v*r,z-4.94-depth))
            _curve(g,points,[.19,.37,.47,.37,.19],tint(metal,.59),5)


def _naval_belt(g):
    wool,trim_ink,_,hide,alloy=PALETTE[5][:5]
    ring=_loft(g,[(116,118,94,0,3,.77),(117,121,96,0,3),(121,121,96,0,3,.95),
                  (126,120,96,0,3),(151,119,95,0,3),(157,119,95,0,3),
                  (161,120,96,0,3),(163,117,94,0,3,.78)],hide,48,.922)
    for i in [2,5]:
        _curve(g,np.vstack([ring[i],ring[i,0]]),.85,tint(hide,1.467),5)
    f=_front(ring)
    for side in [-1,1]:
        # Paired enamelled keepers, then a band of matching cloth at the side.
        p=69*side
        _panel(g,f,[(118,p-9,p+9,2),(121,p-10,p+10,4),
                     (155,p-10,p+10,4),(161,p-9,p+9,2)],hide,.55,4.,4)
        _panel(g,f,[(125,p-6,p+6,6),(128,p-7,p+7,6.5),
                     (151,p-7,p+7,6.5),(153,p-6,p+6,6)],alloy,.52,4.,4)
        _panel(g,f,[(128,p-4,p+4,7),(151,p-4,p+4,7)],tint(alloy,.71),.66,2.,3)
        p=107*side
        _panel(g,f,[(111,p-6,p+6,3),(119,p-6,p+6,8),
                     (160,p-6,p+6,8),(167,p-6,p+6,3)],wool,1.,11.,4)
    # Two rear loops stitched to the waist, with a subdued saddle edge.
    back=_front(ring,-1)
    for side in [-1,1]:
        p=side*78.
        band=_panel(g,back,[(113,p-8,p+8,1),(119,p-8,p+8,5.7),
                           (157,p-8,p+8,5.7),(165,p-8,p+8,1)],wool,1.,7.,5,side=-1)
        for i in (1,-2):_curve(g,band[i]+[0.,0.,.68],.72,trim_ink,5)
        _edge(g,back,[(x*side,124.,1.12) for x in (0,22,41,56,72,90,104,110)],
              '453c39:12',.55)
    # Framed satin brass plate with an engraved crest and two inset pins.
    _bevel(g,(0,139,-94),(79,49,11),'201c24:12',4.)
    _bevel(g,(0,139,-99),(76,46,5),tint(alloy,.88),3.5)
    _bevel(g,(0,139,-101.8),(73,43,2.2),tint(alloy,1.1),3.1)
    _bevel(g,(0,139,-103.1),(69,39,1.25),tint(alloy,.55),2.6)
    _bevel(g,(0,139,-103.9),(66,36,1.1),tint(alloy,.85),2.2)
    for side in (-1.,1.):
        arc=np.linspace(.0,.59*pi,15)
        for dz,r,t in [(-104.54,1.91,.53),(-105.41,1.29,1.23)]:
            _curve(g,[(side*18.6*sin(a),141.-13.3*cos(a),dz) for a in arc],
                   np.linspace(r,r*.7,15),tint(alloy,t),6)
        for u in [1,2,3]:
            y=143.-u*3.88
            x=5.+u*1.6
            _curve(g,[(0.,y-2.,-104.65),(side*x*.56,y,-105.13),(side*x,y+2.,-105.4)],
                   [.86,1.16,.52],tint(alloy,1.23),6)
        for y in [128.,150.]:
            _disk(g,(27*side,y,-104.5),1.54,2.,tint(alloy,1.2),8)
    _bevel(g,(0,149,-105.),(4.83,4.83,1.53),tint(alloy,1.36),.44,(0.,0.,45.))


def _high_collar(g):
    """Stand above the sloping shoulder, wrapped around the lower neck."""
    wool,trim,_,_,alloy=PALETTE[5][:5]
    def fold(x,y,z,a,ao):
        p=np.clip((y-473.)/58.,0.,1.)
        y+=p*(2.06*np.sin(a*3.)-3.56*np.sin(a))
        z+=np.cos(a*9.)*.58
        ao*=.98+.013*np.cos(a*19.)
    collar=_loft(g,[(468,88,76,0,1,.76),(478,82,73),(484,73,69,0,0,.87),
                    (488,68,65,0,-2),(501,64,62,0,-3),
                    (513,62,60,0,-3),(523,62,60,0,-3),
                    (529,61,59,0,-3),(531,59,57,0,-3),
                    (529,54,53,0,-3,.86),(510,49,49,0,-3,.63)],
                 wool,40,.923,fold)
    for band in [3,6,8]:
        _curve(g,np.vstack([collar[band],collar[band,0]]),
               1.29 if band==3 else .88,trim,5)
    f=_front(collar[:8])
    _panel(g,f,[(480,-18,19,3),(489,-18,18,3),
                (520,-17,17,3),(526,-13,14,3)],wool,.9,4.,5)
    for y in (492,514):_brass(g,f(0,y,4.7),5.21,alloy)
    _edge(g,f,[(15,y,4.6) for y in [485,497,510,519]],trim,1.)


def _tunic(g):
    wool,trim,_,_,alloy=PALETTE[5][:5]
    # Soft shaping over the ribs. Both darts and pressed seams are modelled
    # continuously from the waist up. Suppress wool highlights under the arm.
    profile=[(37,150,113,0,6,.96),(59,142,108,0,6),(80,133,103,0,5),
             (97,127,99,0,5),(113,118,94,0,4,.94),(124,114,91,0,4,.79),
             (144,112,90,0,4,.82),(158,114,91,0,4,.91),
             (167,117,94,0,3),(182,119,96,0,2),(202,123,98,0,0),
             (221,126,101,0,0),(239,128,105,0,-1),(253,132,111,0,-4),
             (269,137,118,0,-6),(284,142,124,0,-8),(303,145,126,0,-8),
             (319,147,124,0,-7),(339,147,118,0,-5),(362,147,111,0,-1),
             (381,149,106,0,1),(402,154,101,0,1),(424,157,97,0,1),
             (438,158,92,0,2),(449,157,85,0,2),(458,152,78,0,2),
             (466,136,72,0,1),(473,115,70),(482,82,65,0,0,.86),
             (490,67,61,0,0,.72),(493,55,53,0,0,.62)]
    def fit(x,y,z,a,ao):
        c=np.cos(a);s=np.sin(a)
        front=np.maximum(.0,s)
        fullness=np.exp(-((y-306.)/55.)**2)
        z-=fullness*(11.2*np.exp(-((np.abs(x)-66.)/42.)**2)-4.)*front
        dart=np.exp(-((np.abs(x)-.47*np.interp(y,[170,300,439],[122,149,191]))/4.8)**2)
        cloth=np.cos(11*a+y*.019)+.37*np.cos(21*a+y*.038+.34)
        ripple=np.exp(-((y-189.)/34.)**2)*np.sin(y*.149+2.4*c-3.4*s)
        waist=np.exp(-((y-152.)/75.)**2)
        # Soft stress lines converge on the belt and arm openings. Keep the
        # centre facing taut and fade the tuck toward each side seam.
        edge=np.abs(x)
        angular=(y-186.-.21*x+2.8*np.sin(a*3.))
        fold=np.exp(-((angular/46.)**2))*np.cos(angular*.141)*np.clip((edge-22.)/51.,0.,1.)
        torsion=np.exp(-((y-244.+.48*edge)/31.)**2)*np.sin(y*.149+edge*.079)
        shoulder=np.exp(-((y-331.-.76*(edge-80))/38.)**2)
        pull=shoulder*np.sin((y-.86*edge)*.154)*np.clip((edge-76.)/39.,0.,1.)
        ease=1.94*fold+1.14*torsion+1.43*pull
        roll=cloth*(.766+1.298*waist)+ripple*1.66-1.36*dart+ease
        ao*=1.+.047*ease-.125*np.exp(-((y-167.)/6.)**2)
        z-=s*roll;x+=c*roll
        ao*=.998+.013*roll-.16*(1.-s*s)**3*np.exp(-((y-355.)/93.)**2)
        ao*=1.-.147*np.exp(-((y-144.)/25.)**2)-.059*dart
        ao*=1.-.129*np.exp(-((y-442.)/51.)**2)*front
        ao*=1.-.137*np.exp(-((np.abs(x)-47.)/31.)**2-((y-418.)/67.)**2)*front
    # Extra rings allow angled creases to carry continuous normals.
    profile=[list(row)+[1.]*(6-len(row)) for row in profile]
    fine=[]
    for lo,hi in zip(profile,profile[1:]):
        count=max(1,int(np.ceil((hi[0]-lo[0])/8.)))
        fine.extend(np.linspace(lo,hi,count,endpoint=False))
    mesh=_loft(g,fine+[profile[-1]],wool,72,.934,fit)
    f=_front(mesh);back=_front(mesh,-1)
    # Hidden button stand with one row of domed copper alloy buttons.
    for j in [-1,1]:
        _edge(g,f,[(j*x,y,1.17) for x,y in [(69,56),(62,91),(56,122),
                  (57,166),(60,210),(63,236),(66,256),(68,273),(71,296),
                  (73,322),(79,347),(86,381),(96,417),(105,442)]],tint(wool,.739),1.1)
        _edge(g,back,[(j*x,y,1.29) for x,y in [(79,44),(62,92),(54,122),
                     (54,157),(62,201),(67,255),(75,311),(92,372),(111,438)]],tint(wool,.735),1.1)
        _edge(g,back,[(j*x,y,1.24) for x,y in [(4,437),(38,436),(84,431),(112,425),(141,417)]],
              tint(wool,.76),1.19)
    _edge(g,back,[(0,y,1.86) for y in [43,92,141,188,224,259,306,351,389,433,468,488]],
          tint(wool,.711),1.29)
    heights=[45.,67.,92.,119.,136.,162.,184.,206.,224.,245.,258.,272.,286.,304.,322.,339.,362.,382.,401.,419.,433.,451.,469.,478.]
    placket=_panel(g,f,[(y,-19,17,3.8) for y in heights],wool,.54,6.47,7)
    _curve(g,placket[:,0],1.19,tint(trim,.669),6)
    _curve(g,placket[:,1]-[0.,0.,.83],.68,tint(trim,1.175),4)
    _curve(g,placket[:,-1]-[0.,0.,.64],.94,tint(wool,.63),5)
    _curve(g,placket[:,-2]-[0.,0.,.81],.6,tint(trim,1.1),5)
    # A low storm yoke descends to the centre of the back. Its bottom
    # edge is offset from the shell so a grazing view shows the overlap.
    cape=_panel(g,back,[(363,-9,9,4.1),(373,-67,67,5.7),(391,-122,122,5.6),
                        (402,-134,134,4.8),(417,-139,139,3.6),
                        (442,-139,139,2.5),(456,-124,124,2.6),(470,-89,89,2.4)],
                tint(wool,1.062),1.15,6.83,20,side=-1)
    _curve(g,np.vstack([cape[4::-1,0],cape[0,1:-1],cape[:5,-1]]),1.55,tint(wool,.63),6)
    for h in (-1,1):
        _edge(g,back,[(h*x,y,d) for x,y,d in [(0,368,6.4),(61,377,7.5),
               (89,385,7.8),(120,397,6.41),(132,404,5.38)]],tint(trim,1.07),.86)
    for y,r in [(195.,9.66),(279.,10.27),(366.,10.09),(443.,8.91)]:
        _brass(g,f(0.,y,6.12),r)
    for j in [-1,1]:
        # Slanted shoulder tab and functional stud. The tip follows the
        # slope at the natural arm seam, clear of the rotating sleeve head.
        # The front of each epaulette follows the dome of the sleeve.
        # The brass press stud sits on a cloth tongue, facing outwards.
        tab=_panel(g,f,[(411,*sorted([129*j,151*j]),5.,-4*j,.84),
                        (417,*sorted([119*j,152*j]),6.6,-6*j),
                        (429,*sorted([106*j,152*j]),8.9,-8*j),
                        (442,*sorted([96*j,147*j]),8.6,-8*j),
                        (455,*sorted([83*j,137*j]),7.4,-6*j),
                        (467,*sorted([78*j,111*j]),6.6,-3*j)],
                   tint(trim,.975),1.18,10.,9)
        for ix in [0,9]:_curve(g,tab[:,ix],1.51,tint(wool,.72),6)
        for ix in [1,8]:_curve(g,tab[:,ix]-[0,0,.62],.84,tint(trim,1.28),5)
        _curve(g,tab[0],1.64,tint(wool,.691),6)
        stud=Shape("stud")
        _brass(stud,(0.,0.,.0),10.1,alloy)
        g.insert(stud,pos=f(133*j,425,11.8)*.001,rot=(-11.,-53.*j,0.))
        # Narrow padded cross piece over the shoulder with bound edges.
        strap=np.array([(88*j,478,-12),(109*j,474,-13),
                        (132*j,469,-10),(149*j,461,-5),(161*j,451,-3)],float)
        band=np.array([strap+[j*0.,-1.63*(v**2),v*16.5] for v in [-1.,-.72,0.,.72,1.]])
        _grid(g,band,tint(trim,.94),reverse=j==1)
        for v in (-1.,1.):
            _curve(g,strap+[0.,-2.1,16.5*v],[2.15,2.34,2.33,2.12,1.82],tint(wool,.7),6)
            _curve(g,strap+[0.,-.6,13.*v],1.1,tint(trim,1.16),5)
        _curve(g,strap-[0.,3.7,0.],[6.7,6.8,6.43,5.3,4.4],wool,9)
    _high_collar(g)
    _naval_belt(g)


def _closed_hem(g):
    # The flexible section runs from just beneath the high waist to the
    # mid-thigh. All heights here are relative to the 74 mm hip pivot.
    wool,trim=PALETTE[5][:2]
    def fit(x,y,z,a,ao):
        c=np.cos(a);s=np.sin(a)
        fall=np.clip((13.-y)/330.,0.,1.)
        slack=(np.cos(7*a+.69*fall)+.64*np.sin(11*a+.38*fall))*(.71+2.18*fall)
        seams=np.exp(-((np.abs(c)-.863)/.042)**2)
        x+=c*(slack-seams*1.2)
        # Long pressed folds and shallow tension at the pocket opening.
        u=(np.abs(x)-106.+.38*y)
        pull=np.exp(-((y+64.)/71.)**2)*np.sin(u*.193)*np.exp(-((u-9.)/25.)**2)
        bias=np.cos(a*13.+fall)*np.exp(-((y+40.)/95.)**2)
        z-=s*(slack+pull*2.25+1.57*bias)
        ao*=1.+.067*pull+.037*bias
        y+=fall*(1.91*np.sin(4*a)+1.37*np.cos(6*a)+4.4*s)
        ao*=.996+.013*slack-.066*seams-.038*np.exp(-((y+35.)/42.)**2)
    profile=[(-328,185,157,0,5,.82),(-325,186,158,0,5),
             (-319,186,157,0,5),(-311,186,156,0,5),
             (-296,186,155,0,6),(-278,186,155,0,6),
             (-259,185,152,0,7),(-240,185,151,0,7),
             (-220,184,149,0,9),(-198,184,148,0,9),(-175,184,145,0,9),
             (-150,183,142,0,9),(-128,182,140,0,9),(-110,180,138,0,9),
             (-83,177,133,0,8),(-61,173,127,0,7),(-41,165,120,0,6),
             (-24,157,116,0,6),(-10,151,112,0,5),(5,143,107,0,5),
             (23,132,101,0,5),(35,121,94,0,3,.88),(44,113,86,0,3,.84)]
    # Avoid solid caps across the bottom. The lining turns back up inside
    # the shell and closes higher up to leave room for both legs.
    temp=Shape("cut")
    q=_loft(temp,profile,wool,48,.924,fit)
    g.batch.append(temp.batch[0])
    inner=q.copy()
    inner[:,:,[0,2]]*=.969
    inner[0,:,1]+=1.7
    shell=np.concatenate([q,q[:,:1]],axis=1)
    lining=np.concatenate([inner,inner[:,:1]],axis=1)
    _grid(g,lining,'10101d:11',.78,True)
    _grid(g,np.stack([shell[0],lining[0]]),'1c1a2d:11',.91,True)
    _curve(g,shell[2],1.02,tint(wool,.827),6)
    _curve(g,shell[3],.59,tint(trim,.851),5)
    f=_front(q);back=_front(q,-1)
    for h in [f,back]:
        _edge(g,h,[(0.,y,1.59) for y in q[:,12,1]],tint(wool,.61),1.24)
    line=_panel(g,f,[(y,-18.,17.,2.65) for y in q[2:,12,1]],wool,.96,4.,7)
    _curve(g,line[:,0]-[0.,0.,.41],1.03,tint(wool,.52),5)
    _curve(g,line[:,1]-[0.,0.,.83],.67,tint(trim,1.084),5)
    _curve(g,line[:,-1]-[0.,0.,.67],.78,tint(wool,.644),5)
    for j in [-1,1]:
        _curve(g,q[:,4 if j>0 else 20],1.31,tint(wool,.716),5)
        # Forward sloping single-welt pocket with rolled lips and bar tacks.
        rows=[]
        for y,x in [(-135,135),(-130,135),(-107,129),(-79,121),(-52,110),(-23,97),(-17,96)]:
            rows.append((y,j*x-9,j*x+9,5.,j*2.8))
        strip=_panel(g,f,rows,tint(wool,1.04),.87,6.,5)
        for side in [0,-1]:_curve(g,strip[:,side],1.85,tint(wool,.625),5)
        _curve(g,strip[:,4 if j>0 else 1]-[0,0,.96],.965,tint(trim,1.286),5)
        for band in [0,-1]:_curve(g,strip[band],1.25,tint(wool,.661),5)


def _officer_cuff(g,j):
    wool,_,_,hide,alloy=PALETTE[5][:5]
    _loft(g,[(-235,31,34,0,0,.68),(-229,37,39),(-223,38,41),(-207,38,42),
             (-201,38,42,0,0,.84)],wool,24,.95)
    ring=_loft(g,[(-231,37,41,0,0,.8),(-228,39,42),(-225,39,43),(-207,39,43),
                  (-203,39,42),(-202,37,41)],hide,24,.92)
    f=_front(ring)
    _panel(g,f,[(-227,8*j-15,8*j+15,3),(-206,8*j-15,8*j+15,3)],alloy,.68,3.,7)
    _panel(g,f,[(-224,8*j-12,8*j+12,4),(-209,8*j-12,8*j+12,4)],hide,.93,3.,7)
    _brass(g,f(-22*j,-216,3),3.55)


def _shoe_shape(x,y,z,a,ao):
    heel=np.clip((z+119.)/121.,0.,1.)
    heel=heel*heel*(3.-2.*heel)
    toe=np.clip((-z-99.)/110.,0.,1.)
    # Asymmetric almond last, with room over the ball of the foot and
    # an extended toe that rolls upwards without a squared-off cap.
    x*=1.-.27*heel*np.clip((-y-376.)/50.,0.,1.)-.426*toe*toe
    z-=13.7*toe**3
    instep=np.clip((-y-351.)/99.,.0,1.)
    y+=48.*heel*instep+9.4*toe**4-4.*toe**2*np.clip((y+471.)/26.,0.,1.)
    ao*=.999-.034*heel


def _boot_last(g,j,shaft,folds):
    """The sole rolls about the existing ankle pivot. Bridge paired points
    of the arched outsole across the instep rather than using a flat cap."""
    hide=PALETTE[5][6]
    sole='11111a:12'
    def last(x,y,z,a,ao):
        _shoe_shape(x,y,z,a,ao)
        x-=j*3.67*np.clip((-z-99.)/110.,0.,1.)
    _loft(g,[(-485,10,12,0,30),(-482,11,13,0,30),
             (-478,11,13,0,30)],sole,14,.657)
    _loft(g,[(-479,11,13,0,30,.91),(-465,11,13,0,30),
             (-452,13,15,0,28),(-443,17,20,0,25),
             (-437,21,24,0,22),(-431,24,28,0,19),
             (-424,24,28,0,19)],hide,18,.68)
    base=Shape("sole")
    q=_loft(base,[(-485,44,121,0,-69),(-482,46,124,0,-70),
                  (-476,47,125,0,-70),(-473,47,125,0,-70)],sole,36,.964,last)
    g.batch.append(base.batch[0])
    right=q[0,np.arange(-8,9)%36]
    left=q[0,np.arange(-10,-27,-1)%36]
    _grid(g,np.stack([left,right],axis=1),sole,.81)
    for i in (9,27):
        g.raw(q[0,[i-1,i,i+1]]*.001,sole)
    for i in [1,3]:
        _curve(g,np.vstack([q[i],q[i,0]]),1.19 if i==3 else .72,
               '282531:12' if i==3 else sole,6)
    foot=[(-474,46,123,0,-69),(-466,46,123,0,-69),(-458,46,121,0,-68),
          (-447,45,115,0,-63),(-441,44,105,0,-54),(-434,43,84,0,-33),
          (-428,42,74,0,-24),(-419,42,63,0,-13),(-410,41,55,0,-6),
          (-400,40,50,0,-4),(-390,39,48,0,-3),(-380,37,46,0,-2),
          (-372,36,44,0,-1),(-365,37,44,0,0),(-358,37,44,0,0)]
    def shape(x,y,z,a,ao):
        sl=slice(0,len(foot))
        last(x[sl],y[sl],z[sl],a,ao[sl])
        folds(x,y,z,a,ao)
    # A single continuous upper, avoiding any visible ankle joint as the
    # toe lifts and the shader blends the heel rotation into the calf.
    temp=Shape("boot")
    q=_loft(temp,foot+shaft,hide,28,.99,shape)
    g.batch.extend([temp.batch[0],temp.batch[2]])
    # Rear counter, burnished heel and knife-edge side stitching.
    for side in [-1,1]:
        # Interpolate the angular sample continuously over the quarter.
        u=np.array([-2.2,-2.1,-2.,-1.96,-1.8,-1.58,-1.26,-.95,-.47,.15,.97])
        u=u if side==1 else 14.-u
        i=np.floor(u).astype(int)
        mix=(u-i)[:,None]
        path=q[np.arange(11),i%28]*(1.-mix)+q[np.arange(11),(i+1)%28]*mix
        _curve(g,path+[side*.63,0.,0.],1.04,'292632:12',5)
    _curve(g,np.vstack((q[9,14:],q[9,0]))+[0.,0.,.55],.83,'201c24:12',5)
    return q[len(foot)-3:]


def _knee_light(piece):
    """Blend the two sides of the knee into one soft leather highlight."""
    p,n,c=piece.batch[0]
    x,y,z=p.transpose(2,0,1)*1000.
    j=-1 if "-" in piece.name else 1
    if piece.name.startswith("leg"):y=y+440.
    r=np.hypot(x+7*j,z+3)
    w=np.clip((43.-np.abs(y))/26.,0.,1.)*np.clip((r-31.)/11.,0.,1.)
    w*=np.isclose(c[:,:,3],14)
    radial=unit(np.stack([x+j*7.,-.034*(z+3.),(z+3.)*.849],2))
    w=w[:,:,None]
    n=unit(n*(1.-w)+radial*w)
    c[:,:,:3]=c[:,:,:3]*(1.-w)+c8(PALETTE[5][6])[:3]*w
    piece.batch=[(p,n,c)]


def _shaft(leg,shin,j):
    hide,alloy,_,leather=PALETTE[5][3:7]
    seam='24212c:12'
    def folds(x,y,z,a,ao):
        # A few diagonal ankle compression creases, then progressively
        # flatter leather along the calf. Avoid a rotationally symmetric boot.
        c=np.cos(a);s=np.sin(a)
        ankle=np.exp(-((y+338.)/42.)**2)
        knee=np.exp(-((y+30.)/34.)**2)
        offset=ankle*(1.53*np.cos(y*.247+3.51*s+2.73*j*c)+
                      1.21*np.sin(.158*y+3.86*c*j-2.*s))
        offset+=.673*np.sin(.069*y+4.*a)*np.exp(-((y+217.)/105.)**2)
        offset+=knee*1.21*np.sin(.243*y+4.81*c*j)
        x+=c*offset;z-=s*offset
        y+=ankle*(2.12*np.sin(a*2.+y*.064)+1.93*np.cos(4*a-j))
        ao*=.993+.047*offset
    def uppers(x,y,z,a,ao):
        c=np.cos(a);s=np.sin(a)
        gathered=np.exp(-((y+391.)/31.)**2)
        u=gathered*(1.36*np.cos(.213*y+2.72*j*c)+1.26*np.cos(.165*y+3.17*s))
        x+=u*c;z-=u*s
        y+=np.clip((y+393)/52.,0.,1.)*(4.27*np.sin(a)-2.16*np.cos(a*2.))
        ao*=.994+.045*u
    # The curved upper shaft is rigidly attached to the thigh; it blends
    # into the kneecap on the shin without a second hinge or an exposed seam.
    top=_loft(leg,[(-467,20,24,-7*j,-2),(-460,32,36,-8*j,-4),
                   (-445,45,48,-8*j,-3),(-438,46,50,-8*j,-3),
                   (-427,48,53,-7*j,-3),(-416,49,54,-7*j,-2),
                   (-406,49,55,-6*j,-2),(-399,49,55,-6*j,-1),
                   (-392,50,55,-6*j,-1),(-386,50,55,-5*j,-1),
                   (-381,51,56,-5*j,-2),(-375,51,56,-5*j,-2),
                   (-369,52,57,-5*j,-1),(-361,53,58,-5*j,-1),
                   (-351,54,59,-4*j,-1),(-344,55,60,-4*j,-1),
                   (-340,55,60,-4*j,-1),(-338,54,59,-4*j,-1),
                   (-339,51,56,-4*j,-1),(-342,49,54,-4*j,-1,.8)],leather,28,.976,uppers)
    for i in [15,17]:
        _curve(leg,np.vstack([top[i],top[i,0]]),1.06 if i==17 else .77,seam,5)
    p=[]
    ankle=[(y,36+1.13*np.sin(y*.081),42.5,0,1.) for y in range(-352,-283,5)]
    p+=ankle+[(-277,36,42,0,3),(-264,37,43,0,4),(-246,38,45,0,6),
        (-227,41,48,0,8),(-210,43,51,j,10),(-195,46,53,2*j,12),
        (-181,49,55,2*j,13),(-166,51,57,3*j,13),(-153,52,58,3*j,13),
        (-140,53,58,3*j,12),(-125,53,57,3*j,10),(-109,52,55,2*j,9),
        (-92,49,53,0,7),(-78,48,51,-1*j,6),(-64,46,50,-2*j,4),
        (-52,46,51,-3*j,2),(-44,46,51,-4*j,1),(-37,46,51,-5*j,0),
        (-30,46,51,-6*j,-1),(-24,47,52,-7*j,-2),(-17,47,52,-7*j,-3),
        (-10,47,52,-7*j,-3),(-3,47,52,-7*j,-3),(5,47,52,-7*j,-3),
        (11,46,51,-7*j,-3),(18,44,49,-7*j,-3),(25,40,44,-7*j,-3),
        (34,33,36,-7*j,-3),(40,24,27,-7*j,-3),(45,15,16,-7*j,-3)]
    bottom=_boot_last(shin,j,p,folds)
    # Offset arced side seams and a continuous zipper with narrow twin tapes.
    for bone,q in [(leg,top[3:18]),(shin,bottom[1:-6])]:
        side=0 if j==1 else 14
        path=q[:,(side+j)%28]+[j*1.15,0.,-.34]
        _curve(bone,path,1.85,hide,5)
        _curve(bone,path+[j*1.45,0.,-.31],.62,'453c38:12',5)
        _curve(bone,q[:,(side-j*4)%28],1.07,seam,5)
    pull=top[15,1 if j==1 else 13]+[j*2.,0.,-.5]
    x,y,z=pull
    _sphere(leg,pull,(4.1,6.32,5.02),alloy,10,rings=6)
    # Small pull ring, leather tongue and a brass end stop.
    arc=np.linspace(0.,2*pi,15)
    _curve(leg,[(x+j*4.31,y-6.6+6.71*cos(t),z+5.26*sin(t)) for t in arc],1.61,alloy,7)
    _curve(leg,[(x+4*j,y-12.,z),(x+4*j,y-19.,z),(x+2*j,y-34.,z-2.)],
           [2.97,4.33,3.61],hide,7)
    _bevel(leg,(x+2*j,y-35.,z-2.),(7.,6.,10.),alloy,1.38)


def _tall_legs(leg,shin,j):
    def thigh(x,y,z,a,ao):
        inward=np.maximum(-j*np.cos(a),0.)
        ao*=1.-.084*inward**3
        ao*=1.-.184*np.exp(-((y+251.)/37.)**2)-.12*np.exp(-((y+337.)/12.)**2)
        x+=j*2.*np.exp(-((y+272.)/43.)**2)
    _loft(leg,[(-370,43,46,-5*j,-1,.86),(-354,47,50,-4*j,-1),
               (-342,50,55,-4*j,-1),(-336,51,56,-4*j,-1),
               (-326,53,58,-3*j,0),(-307,56,61,-2*j,0),
               (-286,59,65,-2*j,1),(-263,62,68,-j,2),
               (-240,64,71,0,2),(-219,65,73,0,3),(-200,67,75,0,4),
               (-177,65,73,0,5),(-141,63,70,-3*j,6),(-115,60,67,-4*j,6)],
          'efc4aa:15',28,.999,thigh)
    # Tailored shorts are concealed behind the attached opaque lining.
    _loft(leg,[(-216,66,74,0,3),(-206,68,76,0,4),(-188,70,79,0,5),
               (-142,70,78,-4*j,6),(-119,70,78,-6*j,6),(-97,69,78,-7*j,6),
               (-55,65,76,-9*j,5),(-12,59,70,-10*j,4),(32,42,54,-12*j,4)],
          '181722:11',22,.925)
    _shaft(leg,shin,j)


def _naval():
    coat=Shape("coat")
    hem=Shape("hem")
    _tunic(coat)
    _closed_hem(hem)
    pieces=[coat,hem]
    for j in [-1,1]:
        arm,fore,leg,shin=[Shape(name+str(j)) for name in ("arm","hand","leg","shin")]
        _arms(arm,fore,j,5)
        _tall_legs(leg,shin,j)
        pieces.extend([arm,fore,leg,shin])
    from shen_tailor import fit
    fit(pieces)
    for obj in pieces:
        # Give folded-under panel edges a separate shading normal. Their
        # neighbouring faces can point in opposite directions at thin hems.
        if obj.name=='coat':
            v,n,c=obj.arrays()
            face=unit(np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0]))
            edge=np.einsum('ij,ij->i',face,n.mean(axis=1))<.075
            n[edge]=face[edge,None,:]
            obj.batch=[(v,n,c)]
        shade(obj)
        if obj.name.startswith(("arm","hand")):
            _join_sleeves(obj,5)
        elif obj.name.startswith(("leg","shin")):
            _knee_light(obj)
    return pieces


def tailored(idx):
    if idx==5:
        return _naval()
    short=idx==7
    k=0 if short else idx
    coat=Shape('coat')
    _bodice(coat,k,short)
    result=[coat]
    if not short:
        hem=Shape('hem')
        _hem(hem,k)
        _skirt(coat,k)
        result.append(hem)
    for s in [-1,1]:
        arm,fore,leg,shin=[Shape(v+str(s)) for v in ['arm','hand','leg','shin']]
        _arms(arm,fore,s,k)
        _legs(leg,shin,k,s,short)
        result.extend([arm,fore,leg,shin])
    for piece in result:
        shade(piece)
        if piece.name.startswith(("arm","hand")):
            _join_sleeves(piece,k)
        elif not short and piece.name.startswith(("leg","shin")):
            _join_knees(piece,k)
    return result
