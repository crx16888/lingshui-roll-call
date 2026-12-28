"""Resample frame seven of the CC BY 4.0 RGB-D model 'Real Women modelling'.
vaishak.i.kuppast, https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958
Usage: python pipeline/bake_cranial.py /path/to/98a9dc4ab2b742dfa94529b3c2ab6958.glb
Requires the Objaverse 1.0 file, numpy and scipy.  No runtime downloads.
"""
from pathlib import Path
import sys,struct,json
import numpy as np
from scipy.spatial.transform import Rotation
from scipy.spatial import cKDTree
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter,median_filter

def samples(source,frame=6):
    # Surface vertices from every primitive of a capture.
    with open(source,'rb') as f:
        header=f.read(20)
        assert header[:4]==b'glTF'
        data=json.loads(f.read(struct.unpack_from('<I',header,12)[0]))
        f.read(8)
        base=f.tell()
        parts=[]
        pose=data['nodes'][1]["children"][frame]
        for node in data['nodes'][pose]['children']:
            idx=data['nodes'][node]['mesh']
            for section in data['meshes'][idx]['primitives']:
                ref=data['accessors'][section['attributes']['POSITION']]
                view=data['bufferViews'][ref['bufferView']]
                assert ref['componentType']==5126 and ref['type']=='VEC3'
                f.seek(base+view.get('byteOffset',0)+ref.get('byteOffset',0))
                parts.append(np.fromfile(f,'<f4',3*ref['count']).reshape(-1,3))
    return np.vstack(parts)

def align(p):
    # Bilateral registration of the upper face and correction of the
    # performer's nod. The game looks toward -Z, the capture toward +Z.
    p=p[p[:,1]>752]-[250,910,210]
    r=Rotation.from_euler("zyx",[-3.294,6.47,-11.],degrees=True).apply(p)
    r[:,0]+=4.431
    return (r-[0,5.,0])*[-1.48,1.68,-1.62]

def rings(p,neck):
    if neck:
        # Keep the cervical surface behind the chin. Midline changes
        # with height, since the shoulders are not square to the head.
        heights=[-188,-162,-142,-129,-111,-99,-91,-83,-71,-60,-46,-31]
        axis=[24,25,25,24,22,19,18,17,16,15,15,15]
        cx=[2.,1.,1.,0.,-1.,-2.,-3.,-3.,-4.,-4.,-5.,-5.]
        p=p[(p[:,1]<-29)&(p[:,1]>-191)&(p[:,2]>-47)&(p[:,2]<99)&(abs(p[:,0])<82)]
    else:
        heights=[-96,-92,-85,-80,-72,-64,-48,-35,-25,0,24,58,82,102,124,140]
        axis=[-60,-56,-50,-43,-31,-19,-9,-3,1,6,9,9,10,12,15,17]
        cx=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
        p=p[(p[:,1]>-96)&(p[:,1]<141)&(p[:,2]<113)&(abs(p[:,0])<83)]
        # At the mandibular symphysis the throat and chin occupy the
        # same transverse plane. Treat them as two separate patches.
        p=p[p[:,2]<np.interp(p[:,1],[-96,-87,-79,-67,-51,-36,-23],[-42,-21,0,29,78,100,114])]
    y=p[:,1]
    x=p[:,0]-np.interp(y,heights,cx)
    z=p[:,2]-np.interp(y,heights,axis)
    radius=np.hypot(x,z)
    angle=np.arctan2(x,-z)
    # Search along an auxiliary cylinder so that -pi and pi are adjacent.
    def embed(y,a):
        return np.stack([y,54*np.sin(a),54*np.cos(a)],-1)
    grid=np.arange(heights[0],heights[-1]+1)
    r1,r2=np.meshgrid(grid,np.arange(-120,120)*np.pi/120,indexing='ij')
    dist,idx=cKDTree(embed(y,angle)).query(embed(r1,r2),k=8)
    raw=np.median(radius[idx],axis=-1)
    mode=('nearest','wrap')
    a=gaussian_filter(median_filter(np.pad(raw,((0,0),(2,2)),mode='wrap'),(5,5),mode='nearest')[:,2:-2],(2.55,2.13),mode=mode)
    # Remove displaced hair, the bun, and ringing at thin silhouettes.
    # Retain small asymmetries while rejecting isolated depth outliers.
    b=np.roll(a[:,::-1],1,axis=1)
    dif=np.clip(.5*(a-b),-1.24,1.24)
    clean=np.minimum(a,b)+np.clip(.5*abs(a-b),0,2.45)+.36*dif
    clean=gaussian_filter(clean,(1.75,1.22),mode=mode)
    print(('neck' if neck else 'head'),len(p),'samples',clean.shape,'rings')
    return np.rint(clean*100).astype('<i2'),np.rint(np.interp(grid,heights,axis)*100).astype('<i2')

if __name__=='__main__':
    points=align(samples(sys.argv[1]))
    head,hz=rings(points,False)
    neck,nz=rings(points,True)
    np.savez_compressed(Path(__file__).with_name('cranial.npz'),head=head,hz=hz,neck=neck,nz=nz)
