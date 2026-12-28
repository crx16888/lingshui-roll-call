"""Recover the natural hairline and swept-back temple volumes in seven
RGB-D captures of 'Real Women modelling' by vaishak.i.kuppast (CC BY 4.0).
https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958
Usage: python pipeline/bake_roots.py path/to/98a9dc4ab2b742dfa94529b3c2ab6958.glb
The fitted curves are inputs to the offline groom only. No runtime download.
"""
from pathlib import Path
import json,struct,sys
import numpy as np
from scipy.ndimage import gaussian_filter, gaussian_filter1d
from scipy.spatial import cKDTree
from bake_cranial import samples
from bake_single import seed,align


def color(source,frame):
    # Use the exact primitive/vertex order of the facial registration.
    with open(source,'rb') as f:
        header=f.read(20)
        data=json.loads(f.read(struct.unpack_from('<I',header,12)[0]))
        f.read(8)
        base=f.tell()
        parts=[]
        pose=data['nodes'][1]['children'][frame]
        for node in data['nodes'][pose]['children']:
            mesh=data['meshes'][data['nodes'][node]['mesh']]
            for section in mesh['primitives']:
                ref=data['accessors'][section['attributes']['COLOR_0']]
                view=data['bufferViews'][ref['bufferView']]
                dim={'VEC3':3,'VEC4':4}[ref['type']]
                assert ref['componentType']==5126
                f.seek(base+view.get('byteOffset',0)+ref.get('byteOffset',0))
                parts.append(np.fromfile(f,'<f4',dim*ref['count']).reshape(-1,dim)[:,:3])
    return np.vstack(parts)[samples(source,frame)[:,1]>790]


def capture(p,c):
    # In the registered frontal patch find the transition from skin to
    # dark roots. Exclude the eyebrows and the detached back of the bun.
    x,y,z=p.T
    valid=(y>30)&(y<114)&(z>18)&(abs(x)<72)
    yy,xx=np.mgrid[40:105,-56:57]
    d,j=cKDTree(p[valid,:2]).query(np.stack([xx,yy],-1),k=10)
    weight=np.exp(-.5*(d/2.)**2)
    weight/=np.maximum(1.e-8,weight.sum(-1,keepdims=True))
    field=gaussian_filter((weight*c[valid,0][j]).sum(-1),(1.8,1.52))
    depth=(weight*z[valid][j]).sum(-1)
    # Low-frequency arch prior keeps unreliable silhouette samples away
    # from the upper eyelid. Subpixel centroid on the dominant gradient.
    prior=85.-28.*(abs(xx)/56.)**4
    score=np.maximum(0.,-np.gradient(field,axis=0))*np.exp(-.5*((yy-prior)/12.)**2)
    peaks=yy[score.argmax(axis=0),0]
    w=score*np.exp(-.5*((yy-peaks)/3.75)**2)
    w/=np.maximum(1.e-8,w.sum(axis=0))
    line=np.stack([(yy*w).sum(0),(depth*w).sum(0)],-1)
    # Elevation and azimuth about the forehead/ear axis. Use a spherical
    # search to avoid stretching the texture at the upper silhouette.
    q=(p-[0.,22.,-9.])*[1.,1.,-1.]
    good=(q[:,1]>-12.)&(q[:,2]<37.)
    q=q[good]
    r=np.linalg.norm(q,axis=-1)
    el,az=np.deg2rad(np.mgrid[0:85:4,-105:106:5])
    direction=np.stack([np.sin(az)*np.cos(el),np.sin(el),-np.cos(az)*np.cos(el)],-1)
    _,j=cKDTree(q/r[:,None]).query(direction,k=9)
    return line,np.median(r[j],axis=-1)


def bake(src):
    target=seed(src,6)
    scans=[]
    for i in range(7):
        p=align(seed(src,i),target) if i!=6 else target
        scans.append(capture(p,color(src,i)))
    lines,heads=map(np.stack,zip(*scans))
    line=gaussian_filter1d(np.median(lines,axis=0),1.81,axis=0)[::2]
    dome=gaussian_filter(np.median(heads,axis=0),(.82,1.05))
    assert (line[:,0]>39.).all() and (line[:,0]<99.).all()
    assert (dome>58.).all() and (dome<152.).all()
    np.savez_compressed(Path(__file__).with_name('roots.npz'),
                        line=np.rint(line*100).astype('<i2'),
                        dome=np.rint(dome*100).astype('<i2'))

if __name__=='__main__':bake(sys.argv[1])
