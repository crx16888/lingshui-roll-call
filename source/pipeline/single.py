"""Deform the neutral Shen rig to her seven-frame facial surface.
Keep motion topology, unobstructed eyelids and the teeth/lip seal.
The 360 degree continuation and throat live in cranial.py.
"""
from pathlib import Path
import numpy as np
from scipy.ndimage import map_coordinates
from scipy.interpolate import PchipInterpolator
from surface import fall

def face(x,y,z):
    with np.load(Path(__file__).with_suffix('.npz')) as data:
        measured=data['mm'].astype(float)*.01
    keys=[-106,-95,-83,-63,-50,-36,-27,7,27,48,78,131]
    def curve(a): return PchipInterpolator(keys,a)(y)
    # Relocate tip, philtrum, brows and cheekbone to articulation loops.
    sy=curve([-94.,-86.,-75.,-55.,-44.,-32.,-23.,9.,25.,46.,75.,128.])
    sx=x*curve([.99,.99,.98,.98,.992,1.01,1.02,1.,1.,1.02,1.,1.])
    def sample(u):
        return map_coordinates(measured,[sy+96,u+72],order=1,mode='nearest')
    depth=sample(sx)
    other=sample(-sx)
    # Temper differences in the depth noise across the bridge without
    # forcing perfect bilateral symmetry on the skin.
    depth+=.31*np.clip(other-depth,-5.,5.)
    depth+=curve([-2.,-2.,-2.,-1.3,-3.,-2.6,-.2,.75,-3.,-1.6,0.,0.])
    ax=np.abs(x)
    edge=curve([7.,22.,33.,49.,54.,57.,59.,61.,61.,60.,51.,15.])
    w=fall(edge-ax,0,13.)*fall(z,-33,-65)*fall(y,-105,-92)*fall(y,77,48)
    w*=fall(depth,37.,63.)
    # Margin for the lid rim and open mouth; the original has no
    # mouth cavity, individual nostril apertures or free eyelids.
    def g(cx,cy,rx,ry):
        return np.exp(-((ax-cx)/rx)**2-((y-cy)/ry)**2)
    w*=1.-.43*g(31,7,21,11)
    w*=1.-.53*g(9,-34,9,6)
    w*=1.-.28*g(22,-57,11,10)
    return z-w*9.8*np.tanh((depth+z)/9.8)
