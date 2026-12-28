"""Bake neutral facial volume using all seven RGB-D captures of
Real Women modelling (vaishak.i.kuppast, CC BY 4.0).
python pipeline/bake_single.py path/to/98a9dc4ab2b742dfa94529b3c2ab6958.glb
Coordinates are mm. No other head or external topology is sampled.
"""
from pathlib import Path
import sys
import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation
from scipy.ndimage import gaussian_filter
from bake_cranial import samples

def seed(source,frame):
    p=samples(source,frame).astype(float)
    p=p[p[:,1]>790]
    if frame==6:
        rot=Rotation.from_euler('zyx',[-3.294,6.47,-11.],degrees=True)
        return (rot.apply(p-[250,910,210])+[4.431,-5.,0])*1.665
    center=np.median(p[p[:,1]>868],axis=0)
    init=[[3,24,-8],[-3,42,-5],[-5,44,-6],[9,23,-6],[15,24,-3],[8,12,-6]]
    return Rotation.from_euler('zyx',init[frame],degrees=True).apply(p-center)*1.665+[0,30,-24]

def align(a,b):
    # Iteratively reduce the correspondence radius. Ignore moving ears,
    # the bun and the large non-rigid neck displacement between frames.
    def face(p):
        x,y,z=p.T
        return p[(y>-94)&(y<80)&(z>21)&(abs(x)<80)]
    tree=cKDTree(face(b))
    p=face(a)
    for step in range(70):
        d,j=tree.query(p)
        ok=d<max(4.,22.-step*.46)
        q=tree.data[j[ok]]
        r=p[ok]
        y=q.mean(0)
        x=r.mean(0)
        u,_,v=np.linalg.svd((r-x).T@(q-y))
        m=u@np.diag([1.,1.,np.sign(np.linalg.det(u@v))])@v
        p=(p-x)@m+y
        a=(a-x)@m+y
    assert np.median(d)<2.5
    print('ICP residual (mm)',round(np.median(d),3))
    return a

def bake(src):
    anchor=seed(src,6)
    layers=[]
    yy,xx=np.mgrid[-96:87,-72:73]
    for frame in range(7):
        a=align(seed(src,frame),anchor) if frame!=6 else anchor
        a=a[a[:,2]>19]
        dist,ids=cKDTree(a[:,:2]).query(np.stack((xx,yy),-1),k=7)
        w=np.exp(-.5*(dist/1.62)**2)
        h=(a[ids,2]*w).sum(-1)/np.maximum(1e-6,w.sum(-1))
        layers.append(np.where(dist[:,:,0]<4.,h,0.))
    z=np.median(layers,axis=0)
    # Smooth tiny holes in object space. Never let a background sample
    # enter the diffusion kernel at the cheek / hair silhouette.
    valid=(z>24).astype(float)
    g=lambda a: gaussian_filter(a,2.05)
    z=g(z*valid)/np.maximum(g(valid),.001)
    assert 95<z[73,72]<110
    np.savez_compressed(Path(__file__).with_name('single.npz'),mm=np.rint(z*100).astype('<i2'))

if __name__=='__main__':bake(sys.argv[1])
