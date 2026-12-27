"""Motion-safe retopology of a registered human surface, millimetres.
Source: Human face, thunk3d.scanner, CC BY 4.0. See faces.md for
alignment and changes. The sampled patch is the frontal part of the skull.
"""
from pathlib import Path
import numpy as np
from scipy.ndimage import map_coordinates,gaussian_filter
from scipy.interpolate import PchipInterpolator

with np.load(Path(__file__).with_suffix('.npz')) as data:
    scan=data['z'].astype(float)*.01

def fall(v,lo,hi):
    t=np.clip((v-lo)/(hi-lo),0,1)
    return t*t*(3-2*t)

def fit(idx,x,y,z):
    depth=map_coordinates(scan,[4*(y+101),4*(x+66)],order=1,mode='nearest')
    edge=PchipInterpolator([-101,-89,-78,-63,-50,-41,-35,-28,-10,7,26,42,56],
        [20,30,37,44,50,53,54,55,57,57,56,47,36])(np.clip(y,-101,56))
    # Blend the crop beneath the hair. Preserve the lid and lip apertures
    # and the oral cavity so the scan's closed expression isn't baked in.
    weight=fall(edge-abs(x),0,14)*fall(y,-100,-88)*fall(y,56,35)*fall(z,-41,-63)
    weight*=1.-.52*np.exp(-((y+36)/4.8)**2-(x/14)**4)
    weight*=fall(depth,14,54)
    # Damp the nasolabial furrow at rest. Its depth changes with a smile.
    weight*=1.-.85*fall(y,-33,-53)*fall(y,-84,-65)*fall(abs(x),7,22)
    weight*=1.-.31*fall(y,-9,2)*fall(y,26,11)
    weight*=1.-.25*np.exp(-((y+30)/12)**2-(x/18)**4)
    scale={0:.76,5:.91,6:.82}[idx]
    # Blend laterally across the zygoma. In the neutral pose the philtrum
    # runs into the lip roll, not a deep groove between the nose and lip.
    v=z+weight*scale*(-depth-z)
    front=fall(z,-26,-66)
    v+=front*(1.65*np.exp(-((y+28)/9.3)**2-(x/11.)**2)
              -1.63*np.exp(-((y+45)/9.)**2-(x/17.7)**2)
              -1.2*np.exp(-((y+16)/12.)**2-((abs(x)-35)/22.)**2))
    return v
