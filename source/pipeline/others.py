"""The four supporting portraits. Atlas measurements are hand landmarks
from portraits.png, with no resynthesis or additional portrait source.

The image is a 1024 by 1536 atlas. X and Y scale independently to the
1254-square units of features.py. Physical radii and profiles use mm.
"""
import numpy as np
from scipy.interpolate import PchipInterpolator
from sculpt import Shape, unit


def _x(p):
    return round(p * 1254 / 1024, 5)


def _y(p):
    return round(p * 1254 / 1536, 5)


def _close(centres, levels, x_scale):
    return ([_x(a) for a in centres], [_y(a) for a in levels], _x(x_scale))


def _line(x0, x1, *rows):
    assert all(len(row) == 9 and row[0] == rows[0][0] and row[-1] == rows[0][-1]
               for row in rows)
    return (_x(x0), _x(x1), *[[_y(a) for a in row] for row in rows])


# Chin, oral fissure, nostrils, pupil, eyebrow, hairline and crown.
CLOSE = {
    1: _close([772, 772, 772, 771, 770, 773, 779],
              [452, 369.8, 319, 226.8, 193, 87, 3], 1.985),
    2: _close([260, 263, 263, 262, 261, 257, 258],
              [960, 866.4, 814, 725.2, 690, 598, 516], 2.006),
    3: _close([782, 782, 783, 781, 780, 780, 779],
              [968, 881.2, 827, 733, 701, 602, 517], 1.97),
    4: _close([264, 264, 264, 263, 263, 263, 264],
              [1468, 1382, 1335, 1244.4, 1202, 1097, 1026], 1.935),
}

# Two lid apertures and the upper, interlabial and lower vermilion traces.
# Asymmetric corners are shared exactly, so no seams open during speech.
GUIDES = {
    1: (1254, [
        _line(685.2, 738.6,
              [229.8, 224.8, 221.5, 219.7, 219.5, 220.3, 223.6, 228.2, 236.1],
              [229.8, 231.1, 233.8, 235.2, 235.6, 235.4, 234.8, 234.4, 236.1]),
        _line(805.4, 859.8,
              [234.2, 226.4, 221.9, 219.3, 218.6, 219.4, 221.2, 224.7, 229.4],
              [234.2, 233.7, 234.2, 234.8, 234.6, 232.9, 230.6, 229.4, 229.4])],
        _line(723.4, 820.2,
              [367.2, 369.2, 369.3, 369.0, 370.1, 369.2, 368.3, 368.0, 366.3],
              [367.2, 364.8, 357.7, 353.6, 356.3, 353.9, 357.8, 363.5, 366.3],
              [367.2, 375.4, 384.5, 390.3, 391.8, 389.3, 383.2, 374.7, 366.3])),
    2: (1254, [
        _line(171.8, 229.3,
              [727.7, 723.9, 720.9, 718.8, 718.5, 718.9, 721.5, 725.9, 733.6],
              [727.7, 728.0, 730.0, 732.4, 733.5, 733.4, 732.6, 732.2, 733.6]),
        _line(296.1, 354.7,
              [733.2, 726.1, 721.6, 719.1, 718.5, 719.0, 720.9, 723.8, 728.1],
              [733.2, 732.4, 732.9, 733.6, 733.4, 732.1, 730.3, 728.8, 728.1])],
        _line(210.8, 315.5,
              [865.0, 866.9, 866.1, 865.7, 867.0, 865.9, 866.0, 866.4, 864.8],
              [865.0, 861.3, 855.7, 850.4, 854.3, 850.2, 854.6, 860.9, 864.8],
              [865.0, 876.0, 884.2, 888.0, 889.9, 888.5, 883.7, 874.7, 864.8])),
    3: (1254, [
        _line(693.9, 749.1,
              [735.0, 730.7, 728.0, 726.0, 725.8, 726.7, 729.9, 734.3, 741.6],
              [735.0, 735.3, 737.6, 739.6, 740.3, 739.8, 739.2, 739.5, 741.6]),
        _line(814.2, 869.5,
              [740.1, 733.2, 728.9, 726.6, 725.8, 726.4, 728.5, 731.2, 735.8],
              [740.1, 739.0, 739.3, 739.6, 739.1, 738.3, 736.4, 735.4, 735.8])],
        _line(734.0, 831.3,
              [878.7, 880.6, 880.7, 879.8, 881.6, 880.3, 879.6, 879.6, 877.6],
              [878.7, 874.5, 870.0, 864.7, 868.5, 865.8, 869.9, 874.4, 877.6],
              [878.7, 888.0, 896.0, 901.6, 903.9, 901.2, 895.5, 886.4, 877.6])),
    4: (1254, [
        _line(174.1, 231.4,
              [1249.1, 1244.7, 1240.5, 1237.8, 1236.8, 1237.4, 1240.1, 1245.4, 1253.1],
              [1249.1, 1248.6, 1249.8, 1251.1, 1252.3, 1252.6, 1252.0, 1252.1, 1253.1]),
        _line(295.9, 353.1,
              [1252.8, 1245.2, 1240.4, 1237.5, 1236.9, 1237.9, 1240.2, 1244.0, 1249.0],
              [1252.8, 1251.9, 1252.2, 1252.0, 1251.4, 1250.1, 1248.5, 1248.2, 1249.0])],
        _line(211.4, 318.3,
              [1376.5, 1379.0, 1380.7, 1381.0, 1382.6, 1381.1, 1379.7, 1378.0, 1374.6],
              [1376.5, 1375.8, 1372.3, 1368.2, 1370.5, 1368.4, 1371.7, 1374.5, 1374.6],
              [1376.5, 1384.0, 1394.2, 1400.1, 1402.4, 1400.2, 1392.9, 1383.7, 1374.6])),
}

# Coronal half widths at the ten jaw levels in features.head.
PROFILE = {
    1: [2., 16.6, 26.8, 39.8, 49.9, 56.6, 62.8, 66.1, 69.9, 71.8],
    2: [2., 18.8, 31.8, 47.6, 57.4, 63.2, 67.2, 70.1, 72.9, 72.8],
    3: [2., 15.8, 26.0, 38.1, 47.9, 54.1, 60.8, 66.3, 70.9, 72.3],
    4: [2., 16.8, 27.1, 39.9, 49.7, 56.3, 62.1, 66.9, 70.5, 71.9],
}
EYE_PX = {1: 1.59, 2: 1.67, 3: 1.59, 4: 1.69}
MOUTH_PX = {1: 1.57, 2: 1.62, 3: 1.59, 4: 1.61}
LIP_PX = {1: 1.94, 2: 1.99, 3: 1.96, 4: 1.89}
EYE_RADIUS = {1: 14.5, 2: 15.1, 3: 14.74, 4: 14.8}
LIP_RADIUS = {1: 23.7, 2: 25.1, 3: 24.15, 4: 25.2}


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
