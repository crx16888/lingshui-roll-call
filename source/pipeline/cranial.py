"""360° registration of Shen's head and neck, in rig-local millimetres.
Adapted from 'Real Women modelling', vaishak.i.kuppast (CC BY 4.0).
See bake_cranial.py for the RGB-D source, alignment and scan filtering.
"""
from pathlib import Path
import numpy as np
from scipy.interpolate import PchipInterpolator, RegularGridInterpolator
from scipy.ndimage import gaussian_filter, map_coordinates
from surface import fall

with np.load(Path(__file__).with_suffix('.npz')) as data:
    source={k:v.astype(float)*.01 for k,v in data.items()}

def register(x,y,z,neck):
    table,axis,offset=('neck','nz',188) if neck else ('head','hz',96)
    radii=source[table]
    depth=source[axis]
    if neck:
        sy=y+offset
        # Submental overlap is required as the jaw turns and opens.
        sx=.947
        sz=.965
        dz=-3.15
    else:
        # Eye line, base of the nose, chin and crown on the new rig.
        keys=[-106,-92,-77,-62,-36,-23,7,23,50,76,102,131]
        def curve(values):
            return PchipInterpolator(keys,values)(y)
        sy=offset+curve([-94.,-83.,-71.,-57.,-34.,-22.,9.,25.,53.,78.,102.,128.])
        # Fit the capture to the character's facial dimensions. This
        # retains her original distance between the eyes and mouth width.
        sx=curve([1.04,1.1,1.1,1.13,1.11,1.1,1.,.965,1.,1.073,1.06,1.])
        sz=.987
        dz=curve([1.,1.,.95,1.,2.,1.2,1.,.2,.5,.0,.0,-1.])
    # Look up the measured envelope along the receiving mesh's ray,
    # including under the mandible, at both temples and behind the head.
    sz0=np.interp(sy,np.arange(len(depth)),depth)
    fwd=sz0-(z-dz)/sz
    side=x/sx
    a=np.arctan2(side,fwd)
    r=np.hypot(side,fwd)
    sr=map_coordinates(radii,[np.clip(sy,0,len(depth)-1),a*(120./np.pi)+120.],
                       order=3,mode='grid-wrap')
    return (sr-r),a

def smooth(v,y,a,sigma):
    # Smooth the displacement at a uniform physical sampling interval.
    # The eye and nose loops have a much denser vertex spacing than the nape.
    levels=np.arange(y[0,0],y[-1,0]+1.)
    angles=np.linspace(-np.pi,np.pi,361)
    yy,aa=np.meshgrid(levels,angles,indexing='ij')
    interp=RegularGridInterpolator((y[:,0],a[0]),v,method='linear',
                                    bounds_error=False,fill_value=None)
    uniform=interp((yy,aa))
    smooth=gaussian_filter(uniform,sigma,mode=('nearest','wrap'))
    return RegularGridInterpolator((levels,angles),smooth)((y,a))

def skull(x,y,z,cs):
    d,a=register(x,y,z,False)
    # Compensate for missing data at the back of the bun and the sharp
    # edge of the depth map at the chin. Keep hair and ear attachments.
    temple=fall(cs,.41,.0)*fall(cs,-.39,.0)
    valid=fall(y,-105.,-89.)*fall(y,131.,102.)
    strength=.78-.47*temple
    strength*=1.-.71*fall(y,44.,98.)*fall(cs,.33,-.6)
    strength*=1.-.49*fall(y,-54.,-85.)*fall(cs,.2,-.36)
    # A denser frontal scan already contributes the nasal bridge and
    # cheek details. Keep the lid loops and lips free to articulate.
    front=fall(cs,.16,.82)
    lids=fall(abs(y-6.),20.,9.)*fall(abs(abs(x)-31.),24.,16.)
    lips=fall(abs(y+63.),24.,10.)*fall(abs(x),40.,24.)
    centre=fall(abs(x),56.,32.)*fall(y,57.,29.)*fall(y,-91.,-69.)
    strength*=1.-front*np.maximum.reduce([.98*lids,.97*lips,.87*centre])
    # Smooth and constrain residuals in physical space so occluded regions
    # cannot pull the new mesh through the existing coat, hair or eyelids.
    motion=7.6*np.tanh(d/7.6)*valid*strength
    motion=np.where(motion>0,motion*(.58+.42*front),motion)
    ring=np.sign(x)*np.arccos(np.clip(cs,-1.,1.))
    motion=smooth(motion,y,ring,(7.5,7.2))
    motion*=1.-.85*front*np.maximum(lids,lips)
    motion*=fall(y,-106.,-96.)*fall(y,131.,113.)
    mx=motion*np.sin(a)*fall(abs(x),31.,54.)
    mz=-motion*np.cos(a)
    return x+mx,z+mz

def throat(x,y,z):
    # Convert neck-local samples into the skull's rest frame.
    d,a=register(x,y-633.,z+18.,True)
    w=fall(y,466.,504.)*fall(y,602.,563.)
    # The upper-front band disappears inside the articulating jaw.
    w*=1.-.79*fall(y,530.,562.)*fall(np.cos(a),.34,.92)
    motion=6.48*np.tanh(d/6.48)*w
    ring=np.broadcast_to(np.linspace(-np.pi,np.pi,x.shape[1]),x.shape)
    motion=smooth(motion,y,ring,(5.8,11.2))
    return x+motion*np.sin(a),z-motion*np.cos(a)
