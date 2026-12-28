"""Supporting cast necks, ears, accessories and hair."""
import numpy as np
from scipy.interpolate import PchipInterpolator
from sculpt import Shape, unit

SUPPORT = (1, 2, 3, 4)


def refine(idx, x, y, z):
    """Local anatomical adjustments to the shared head. Keep the independent
    lid, globe, lip and oral patches intact, including their boundary normals."""
    def bell(x0, y0, w, h):
        return np.exp(-((np.abs(x)-x0)/w)**2-((y-y0)/h)**2)
    brow, bridge, ala, cheek, chin = {
        1: (.72, -1.3, -.6, .45, .55),
        2: (1.78, -3.25, 1.94, 1.66, 1.13),
        3: (.52, -.97, -.1, -.56, .82),
        4: (-.16, -1.29, 1.15, 1.85, -.7),
    }[idx]
    shape = brow*bell(30, 23, 22, 10) + bridge*bell(0, -14, 9.5, 22)
    shape += ala*bell(13, -32, 5.1, 5.8) + cheek*bell(40, -25, 22, 23)
    shape -= (1.4 if idx == 4 else 3.3)*bell(0, -27., 7.9, 8.4)
    shape += .47*bell(7., -27., 7.3, 6.)
    shape += chin*bell(8, -90, 14, 9)
    shape -= .58*bell(0, -90, 3.3, 6) if idx in (2, 3) else 0.
    shape += .37*np.sin(x*.074+idx)*bell(23, -25, 40, 53)
    line = 17.5 - .54*(y+38.) - .005*(y+49.)**2
    shape -= (.79 if idx == 4 else .31)*bell(line, -48, 2.5, 14)
    shape += (.96 if idx == 4 else .4)*bell(line+6., -46, 6., 15)
    shape += (.62 if idx == 4 else .15)*bell(37, -4, 16, 5)
    return z - shape*np.clip((-z-39.)/28., 0., 1.)


def cervical(idx):
    """Flexible neck with a broad transition beneath the mandible.
    Top rings rotate with the head, the base stays beneath the collar."""
    from features import patch, pack
    mesh = Shape("neck")
    levels = [452, 480, 502, 520, 538, 548, 559, 570, 585, 603, 626]
    t, y = np.meshgrid(np.linspace(-np.pi, np.pi, 65), np.linspace(452, 626, 51))
    def line(values):
        return PchipInterpolator(levels, values)(y)
    breadth = {1: 1., 2: 1.055, 3: 1.025, 4: .922}[idx]
    rx = line([64, 56, 51, 47, 45, 44.6, 45, 46, 48, 50, 52])*breadth
    rz = line([59, 53, 49, 47, 46, 46, 47, 49, 51, 52, 53])*(.94+.06*breadth)
    cz = line([3, 0, -2, -3, -3, -4, -5, -6, -7, -8, -10])
    front = np.maximum(np.cos(t), 0.)
    x = rx*np.sin(t)
    z = cz-rz*np.cos(t)
    muscle = np.exp(-((np.abs(x)-16.-.29*(y-524))/8.)**2-((y-544)/55)**2)*front
    cartilage = np.exp(-(x/12.)**2-((y-533)/13.)**2)*front
    z -= 2.04*muscle + (1.1 if idx == 4 else 2.74)*cartilage
    z -= front**3*line([0, 0, 0, 0, .7, 3.4, 10.9, 15.8, 12., 8., 6.])
    z += .33*front*np.exp(-((y-520+.0021*x*x)/1.98)**2)
    ao = line([.42, .49, .66, .764, .768, .66, .50, .43, .37, .35, .29])
    ao += .12*front-.097*front**3+.042*muscle
    ao -= .06*np.exp(-((np.abs(x)-25.-.29*(y-524))/6.)**2-((y-544)/42)**2)*front
    patch(mesh, np.stack([x, y, z], -1), pack(ao, front, 250), flip=True)
    return mesh


def jaw_lift(y, cs, lift):
    """Rounded submental plane, with the hinge rising behind the cheek."""
    side = 1.-np.clip(cs, 0, 1)
    lift *= (.43+.52*side)*(.24+.76*np.clip((y+106.)/19., 0., 1.))
    return lift + 3.74*np.exp(-((y+105.)/17.)**2)


def ear(side, y, z, r, a, fold):
    """Set the lobe against the jaw, open the helix above the canal."""
    lobe = np.exp(-((y+24.)/9.)**2)
    hollow = np.exp(-((y+8.)/9.)**2-((z+8.)/6.)**2)
    tragus = np.exp(-((y+9.)/4.)**2-((z+13.)/3.)**2)
    fold -= 7.5*lobe+2.1*hollow-3.7*tragus
    fold += .8+1.08*np.sin(a)*r+.14*(z+3.)
    ao = .43+.35*np.exp(-((r-.79)/.14)**2)+.32*lobe
    ao += .24*np.exp(-((r-.46)/.09)**2)-.29*hollow+.28*tragus
    ao -= .18*np.exp(-((r-.62)/.098)**2)*(1.-lobe)
    return side*fold, y+.68, z+2.1*lobe, np.clip(ao, .09, .86)


def accessory(idx):
    """Rounded wire frames, cuffed wool hats and the curved service visor."""
    from winter_clothes import _curve, _sphere, _loft
    mesh = Shape('trim')
    if idx in (1, 4):
        metal = '4c3833:1' if idx == 1 else 'ae895d:1'
        ring = np.linspace(0., np.pi*2, 47)
        for s in (-1, 1):
            points = np.stack([s*(32.+25.*np.cos(ring)),
                               5.+18.3*np.sin(ring)+1.2*np.cos(ring),
                               -96.+6.*np.cos(ring)], -1)
            _curve(mesh, points, .89, metal, 8)
            _curve(mesh, [(s*x,y,z) for x,y,z in [
                (56,9,-90),(60,9,-89),(63,9,-81),(72,11,-38),
                (74,16,-15),(73,17,-2),(72,12,9),(71,2,14)]], 1.18, metal)
            _sphere(mesh, (s*59,9,-89.8), (2.8,1.7,1.3), metal)
            _curve(mesh, [(s*7,5,-102),(s*10,4,-98),(s*8,0,-92)], .62, metal)
            _sphere(mesh, (s*8,-1,-92), (1.04,3.7,1.6), 'ab8067')
        _curve(mesh, [(-7,9,-102),(-4,11,-102.7),(0,11.4,-103),
                      (4,11,-102.7),(7,9,-102)], .93, metal)
    if idx == 1:
        return mesh
    c = {2:'cb8739', 3:'37636b', 4:'296856'}[idx]
    def wool(x, y, z, a, ao):
        k = a+.01*np.sin(y*.063+a*4)
        r = 1.+.016*np.cos(k*7.)+.007*np.cos(k*11.)
        x *= r
        z *= r
        y += .047*x-.076*z
        ao *= .99+.036*np.sin(k*25.)+.024*np.sin(k*31.)
    def rib(x, y, z, a, ao):
        wool(x,y,z,a,ao)
        ao *= .92+.069*np.cos(a*62.)
    _loft(mesh, [(42,81,99,0,8,.61),(57,85,104,0,9,.71),
                 (74,88,105,0,10,.89),(84,88,103,0,11,1.),
                 (99,85,96,0,13,1.),(113,79,86,1,16,1.),
                 (125,71,74,3,19,1.),(137,60,62,6,21,1.),
                 (145,46,47,8,22,1.),(151,30,32,8,23,.98),
                 (154,15,16,8,24,.96),(155,2,2,8,25,.86)],
          c+':4', 84, .99, wool)
    _loft(mesh, [(34,79,98,0,8,.62),(35,84,102,0,8,.78),
                 (37,88,106,0,8,.97),(41,89,107,0,8,1.),
                 (63,91,109,0,9,1.),(66,90,108,0,9,1.),
                 (68,88,105,0,9,.86),(69,84,103,0,9,.63)],
          c+':4', 124, .99, wool if idx==4 else rib)
    if idx == 4:
        def visor(x,y,z,a,ao):
            y += 3.4-.00186*x*x+.061*(z+84)
        _loft(mesh, [(46,78,48,0,-99,.52),(47,81,51,0,-99,.76),
                     (50,82,52,0,-99,.91),(51,81,51,0,-99,.99)],
              c, 56, .87, visor)
    if idx == 2:
        _sphere(mesh, (9,149,22), (20,21,20), c+':4', 20, rings=11)
    badge = 'edd29a:1' if idx==4 else '624438:6'
    _sphere(mesh, (0,60,-101), (10.2,9.4,2.3), badge, 22, rings=9)
    _curve(mesh, [(-6,58,-103.6),(-3,62,-103.8),(0,58,-103.9),
                  (3,62,-103.8),(6,58,-103.6)], .95,
           '295347' if idx==4 else 'e6cfa4', 8)
    return mesh


def hair(idx):
    """Continuous short crop. Fibres turn from the whorl to the nape."""
    from locks import _sheet, _thread
    mesh = Shape('hair')
    rng = np.random.default_rng(7747+idx)
    angle, t = np.meshgrid(np.linspace(-np.pi, np.pi, 157), np.linspace(0.,1.,32))
    levels = [-68,-42,-17,4,29,50,69,84,100,119,131,137,142]
    profiles = PchipInterpolator(levels, np.array([
        [51,65,73,74,75,78,79,77,72,60,46,32,.25],
        [46,71,90,98,101,103,101,93,83,65,47,33,.25],
        [23,20,13,11,8,7,7,7,7,7,7,7,7]]).T)
    hairline = PchipInterpolator([0,.38,.62,.85,.96,1.03,1.13,1.26,1.34,
                                  1.47,1.6,1.73,1.86,2.08,2.5,np.pi],
                                 [78,76,67,52,40,28,3,0,19,24,21,11,
                                  -8,-32,-47,-55])
    def crop(u, v, puff):
        end = hairline(abs(u)) + 1.02*np.sin(31*u)+.71*np.cos(18*u)
        if idx == 1:
            end -= np.exp(-((u+.66)/.24)**2)*12.
        if idx == 2:
            end += 9.*np.exp(-((abs(u)-1.16)/.28)**2)
        y = 142.-(142.-end)*v
        y = np.clip(y,-67,142)
        a = u+(.96 if idx==1 else .12)*(1.-v)*np.exp(-.72*u*u)
        w, d, z0 = np.moveaxis(profiles(y), -1, 0)
        delta = np.sin(np.pi*v)*(.89*np.cos(19.*u)+.51*np.cos(33.*u))
        roll = np.clip((v-.898)/.102,0.,1.)**2
        lift = puff+delta-6.*roll
        ty = np.exp(-((abs(a)-1.45)/.246)**4)
        lift -= ty*7.*np.clip((34.-y)/22.,0.,1.)
        if idx==2:
            lift -= np.clip((68.-y)/20.,0.,1.)*2.
        return np.stack([(w+lift)*np.sin(a),y,z0-(d+lift)*np.cos(a)],-1)
    p = crop(angle,t,0.)
    tone = .93+.081*np.cos(angle*27)+.094*np.sin(angle*17.)
    _sheet(mesh,p,tone,(angle/np.pi+1.)*.5,1)
    for center in np.linspace(-1.94,1.94,54):
        if idx!=1 and abs(center)<.93:
            continue
        u,v=np.meshgrid(np.linspace(-1.,1.,6),np.linspace(.12 if idx==1 else .55,1.,18))
        end = rng.uniform(1.012,1.046) if abs(center)>1. or idx!=1 else rng.uniform(1.012,1.06)
        v *= end
        taper = np.clip((end-v)/.41,.013,1.)**.65
        a = center + .061*u*taper + .031*np.sin(v*6.+center*4.)
        offset = (.7+2.7*np.sin(v*np.pi))*(1.-u*u)-.42
        offset += 4.*np.clip((v-.91)/.1,0,1)
        _sheet(mesh,crop(a,v,offset),rng.uniform(.78,1.43)-.19*u*u,
               .5+center*.146+u*.022,1)
        for j in range(2):
            v = np.linspace(.73,rng.uniform(end-.037,end+.036),7)
            u = center + rng.uniform(-.045,.045) + .041*np.sin(v*6.+center*4.)
            p = crop(u,v,np.linspace(1.,6.6,len(v)))
            _thread(mesh,p,rng.uniform(.24,.49),1,rng.uniform(.86,1.49),rng.random(),10)
    if idx==1:
        _parting(mesh, rng)
    if idx==4:
        a,v = np.meshgrid(np.linspace(-np.pi,np.pi,61),np.linspace(.01,np.pi-.01,21))
        b = a+v*.74
        r = (48+2.*np.sin(a*12))*np.sin(v)
        bun = np.stack([r*np.sin(b),25.+r*np.cos(b),120.+43.*np.cos(v)],-1)
        _sheet(mesh,bun,.97+.17*np.sin(a*12),(a/np.pi+1.)*.5,1)
    return [mesh]


def _parting(mesh, rng):
    """Off-centre part with two directions of growth and tapered temple locks."""
    from locks import _sheet, _thread
    from scipy.interpolate import CubicSpline
    for side in (-1,1):
        if side<0:
            front = np.array([(26.,81,-71),(11,85,-81),(-15,82,-87),
                              (-33,72,-85),(-50,57,-72),(-58,33,-62)])
            crown = np.array([(32,119,-18),(14,139,-21),(-22,141,-16),
                              (-53,120,-11),(-74,92,-4),(-77,59,5)])
        else:
            front = np.array([(25,81,-72),(36,82,-75),(49,71,-72),
                              (58,56,-65),(62,43,-60),(64,29,-53)])
            crown = np.array([(29,115,-15),(42,122,-18),(62,111,-11),
                              (72,88,-6),(77,74,0),(78,56,10)])
        for i in range(26):
            k=i/25.
            path=front*(1-k)+crown*k
            path[:,0] += side*np.sin(np.linspace(0,np.pi,6))*(3+7.*np.sin(k*np.pi))
            path[:,1] += np.sin(np.linspace(0,np.pi,6))*(5+10.*np.sin(k*np.pi))
            path[:,2] -= (13.*np.sin(k*np.pi)+2.)
            path += rng.normal(0.,1.69,(6,3))
            path[-1,1] += rng.uniform(-9.,7.)
            curve = CubicSpline(np.linspace(0,1,6),path)
            t,v = np.meshgrid(np.linspace(0,2*np.pi,9),np.linspace(0.,1.,17))
            p = curve(v)
            direction = np.stack([side*.52+side*.33*v,.52-.49*v,np.full_like(v,-1.+k*.89)],-1)
            across = unit(np.cross(direction,curve(v,1)))
            out = unit(np.cross(curve(v,1),across))
            fade=np.clip((1-v)*3.9,.013,1.)**.76
            fade*=np.clip(v*6.8,.15,1.)**.61
            core = 2.7*np.sin(t)[:,:,None]*out+5.2*np.cos(t)[:,:,None]*across
            _sheet(mesh,p+fade[:,:,None]*core,rng.uniform(.88,1.24),.056+.87*k+.035*np.cos(t),1)
            for f in (-1,1):
                fine = path + rng.normal(0.,1.35,(6,3))+np.array([f*2.,1.,-2.8])
                fine[-1,1] -= rng.uniform(-6.,5.)
                _thread(mesh,fine,rng.uniform(.175,.45),1,rng.uniform(.8,1.52),rng.random(),16)
