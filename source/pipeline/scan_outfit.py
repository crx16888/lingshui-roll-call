"""Shen's photographic costume, fitted to the articulated portrait rig.
Derived from Real Women modelling by vaishak.i.kuppast (CC BY 4.0).
https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958
Use the 7th pose from the Objaverse GLB. Requires numpy, scipy, fast-simplification.
Run python pipeline/scan_outfit.py /path/to/98a9dc4.glb [output_directory]
"""
from pathlib import Path
import hashlib
import json
import struct
import sys

import fast_simplification
import numpy as np
from scipy import fft, ndimage
from scipy.spatial import cKDTree
import sculpt
from sculpt import Shape, unit

SOURCE_SHA256='4dd6d2012483abb0dd5a92837042dc12938f1584eeb0f593fd1f43d28581581c'


def load(src,pose):
    # The scene graph and alignment below refer to one specific GLB.
    with open(src,'rb') as f:
        digest=hashlib.sha256()
        for chunk in iter(lambda:f.read(1<<20),b''):
            digest.update(chunk)
        if digest.hexdigest()!=SOURCE_SHA256:
            raise ValueError("Expected the Objaverse 98a9dc4 GLB (see SOURCE_SHA256).")
        f.seek(0)
        header=f.read(20)
        data=json.loads(f.read(struct.unpack_from('<I',header,12)[0]))
        f.read(8)
        base=f.tell()

        def read(index):
            a=data['accessors'][index]
            view=data['bufferViews'][a['bufferView']]
            f.seek(base+view.get('byteOffset',0)+a.get('byteOffset',0))
            width=dict(VEC3=3,VEC4=4,SCALAR=1)[a['type']]
            dtype={5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']]
            return np.fromfile(f,dtype,a['count']*width).reshape(-1,width)

        vertices,triangles,colors=[],[],[]
        offset=0
        node=data['nodes'][1]['children'][pose]
        for child in data['nodes'][node]['children']:
            mesh=data['nodes'][child]['mesh']
            section=data['meshes'][mesh]['primitives'][0]
            p=read(section['attributes']['POSITION'])
            vertices.append(p)
            colors.append(read(section['attributes']['COLOR_0'])[:,:3])
            triangles.append(read(section['indices']).astype('int32').reshape(-1,3)+offset)
            offset+=len(p)
    return np.vstack(vertices),np.vstack(triangles),np.vstack(colors)


def surface(v,f):
    # Divergence of the area-weighted, outward-facing normal field.
    # Solve on the uniform capture grid to mend depth-camera holes.
    h = 1.86
    lo=v.min(0)-8*h
    p=((v-lo)/h).astype('f')
    dims=tuple(fft.next_fast_len(int(x)+10,real=True) for x in p.max(0))
    a,b,c=p[f].transpose(1,0,2)
    g=np.cross(b-a,c-a)*.5
    x=(a+b+c)/3
    q=np.floor(x).astype('i')
    d=x-q
    div=np.zeros(dims,dtype='f')
    for i in range(3):
        j,k=(i+1)%3,(i+2)%3
        for dj,dk in ((0,0),(1,0),(0,1),(1,1)):
            w=g[:,i]*(d[:,j] if dj else 1.-d[:,j])*(d[:,k] if dk else 1.-d[:,k])
            t=q.copy()
            t[:,j]+=dj
            t[:,k]+=dk
            np.add.at(div,tuple(t.T),-w)
            t[:,i]+=1
            np.add.at(div,tuple(t.T),w)
    s=fft.dctn(div,overwrite_x=True,workers=2)
    ev=[np.float32(2.-2.*np.cos(np.arange(n)*np.pi/n)) for n in dims]
    s[0,0,0]=0
    for k in range(len(s)):
        denom=ev[0][k]+ev[1][:,None]+ev[2]
        if k==0:denom[0,0]=1.
        s[k]/=denom
    grid=fft.idctn(s,overwrite_x=True,workers=2)
    ndimage.gaussian_filter(grid,.84,output=grid)
    grid-=np.median(ndimage.map_coordinates(grid,p.T,order=1))
    # A false opening in the depth scan of the billowing skirt runs
    # completely through the fabric above a second ragged edge.
    # Close the two defects only within the affected section of the hem.
    center=np.rint((np.array([252.,182.,149.])-lo)/h).astype(int)
    region=tuple(slice(i-42,i+42) for i in center)
    patch=grid[region]
    coords=np.indices((13,13,13),dtype='i')-6
    ball=(coords*coords).sum(0)<=36
    mask=ndimage.binary_closing(patch<0,structure=ball)
    area=ndimage.gaussian_filter((mask & (patch>0)).astype('f'),.85)
    patch-=area*1.2
    # Surface nets: every sign-changing edge contributes one quad.
    print('grid',dims,'range',grid.min(),grid.max(),flush=True)
    faces=[];xyz=[]
    step=np.array([dims[1]*dims[2],dims[2],1])
    for i in range(3):
        a=np.moveaxis(grid,i,0)
        p=np.argwhere((a[:-1]>=0)!=(a[1:]>=0))
        p=p[:,([0,1,2],[1,0,2],[1,2,0])[i]]
        m=p@step
        y0=grid.ravel()[m]
        y1=grid.ravel()[m+step[i]]
        r=p.astype('f')
        r[:,i]+=y0/(y0-y1)
        j,k=step[(i+1)%3],step[(i+2)%3]
        face=m[:,None]+np.array([0,-j,-j-k,-k])
        face[y0>0]=face[y0>0,::-1]
        faces.append(face)
        xyz.append(r)
    face=np.vstack(faces)
    q,t,n=np.unique(face.ravel(),return_inverse=True,return_counts=True)
    t=t.reshape(-1,4)
    v=np.zeros((len(n),3))
    points=np.vstack(xyz)
    for ids in t.T:np.add.at(v,ids,points)
    return v/n[:,None]*h+lo,t[:,[0,1,2,0,2,3]].reshape(-1,3).astype('i')

def smoothstep(y,a,b):
    w=np.clip((y-a)/(b-a),0.,1.)
    return w*w*(3.-2.*w)

def costume(path):
    source,tri,rgb=load(path,6)
    p,f=surface(source,tri)
    f=f[(p[f,1].max(1)<851.2)]
    ids,faces=np.unique(f.ravel(),return_inverse=True)
    p,f=fast_simplification.simplify(np.ascontiguousarray(p[ids]),faces.reshape(-1,3).astype('i'),target_count=122000)
    dist,hit=cKDTree(source).query(p,10)
    color=rgb[hit]
    median=np.median(color,1)
    w=1./((.8+dist**2)*(1.+20.*np.sum((color-median[:,None])**2,axis=2)))
    color=(color*w[:,:,None]).sum(1)/w.sum(1)[:,None]
    pos=(p-[252.,4.,190.])*[-1.66,1.695,-1.66]
    x,y,z=pos.T
    # Interior overlap at the moving cervical joint. The upper edge
    # converges to a reduced ellipse inside the portrait's neck.
    k=smoothstep(y,1396.,1435.)
    a=np.arctan2((x+3.)/1.07,16.-z)
    x+=k*(36.*np.sin(a)-x)
    z+=k*(16.-35.*np.cos(a)-z)
    y[:]=np.maximum(y-y.min()*(1.-smoothstep(y,3.,62.)),0.)
    pos*=.001
    xyz=pos[f]
    n=np.cross(xyz[:,1]-xyz[:,0],xyz[:,2]-xyz[:,0])
    normals=np.zeros_like(pos)
    for ids in f.T:np.add.at(normals,ids,n)
    rgba=np.c_[np.round(color*255.),np.zeros(len(p))]
    print('bounds',pos.min(0),pos.max(0),'volume',np.sum(n*xyz[:,0])/6.,flush=True)
    if not np.all(np.isfinite(pos)) or np.sum(n*xyz[:,0])<=0:
        raise ValueError("Unexpected orientation or position in costume")
    g=Shape('robe')
    g.raw(xyz,rgba[f],unit(normals)[f])
    return g

if __name__=='__main__':
    if len(sys.argv)>2:sculpt.D=Path(sys.argv[2])
    sculpt.save('winter_dress',[costume(sys.argv[1])])
