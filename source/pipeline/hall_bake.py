"""Extract Teaching Hall No.1 and actual rear of Main Building as a winter game facade.
Based on DUT-Modeling v1.0 by DUT-Modeling contributors © 2026, CC BY 4.0.
Input is the original game's extracted sky directory. Coordinates are transformed
into a flat gameplay space around the entrance. This only bakes exterior meshes.
Run: python hall_bake.py path/to/bake/sky path/to/game/winter/hall.lsc
"""
from pathlib import Path
import json, numpy as np, re, sys, struct, zlib
root, output = map(Path, sys.argv[1:3])
db = json.loads((root/'index.json').read_text())
mats = json.loads((root/'mat.json').read_text())
theta = .010667
rot = np.array([[np.cos(theta),0.,np.sin(theta)],[0.,1.,0.],[-np.sin(theta),0.,np.cos(theta)]])
seq = []
def get(i):
    _, name, group, m, mt, _, _ = next(x for x in db if int(x[0])==i)
    with np.load(root/f'{i}.npz') as g:
        v = g['pos'] @ np.array(m)[:3,:3].T + np.array(m)[:3,3]
        v -= [214.374,4.985,164.20]
        v = v @ rot
        return v[g['tri']],g['mat'],mt,name

def aperture(q,ids,x0,x1,y0,y1):
    # Subtract a rectangular hole for actual see-through openings.
    mn=q.min(1);mx=q.max(1)
    sel=(mn[:,0] < x1)&(mx[:,0] > x0)&(mn[:,1] < y1)&(mx[:,1] > y0)
    sub=sel& ((mn[:,0]<x0)|(mx[:,0]>x1)|(mn[:,1]<y0)|(mx[:,1]>y1))
    out=[];index=[]
    for tri,i in zip(q[sub],ids[sub]):
        p=list(tri)
        for dim,b,sign in [(0,x0,1.),(0,x1,-1.),(1,y0,1.),(1,y1,-1.)]:
            if len(p)<3: break
            inside=[];outside=[]
            for j,v in enumerate(p):
                u=p[j-1];du=(u[dim]-b)*sign;dv=(v[dim]-b)*sign
                if (du<0)!=(dv<0):
                    edge=u+(v-u)*(du/(du-dv))
                    inside.append(edge);outside.append(edge)
                (inside if dv>=0 else outside).append(v)
            p=inside
            for j in range(2,len(outside)):
                out.append([outside[0],outside[j-1],outside[j]])
                index.append(i)
    if not out: return q[~sel],ids[~sel]
    return np.concatenate([q[~sel],np.array(out)]),np.r_[ids[~sel],index]

def tone(n):
    s=np.sqrt(np.array(mats[n][0][:3]))
    k=0
    if re.search(r'h1sky|glass|老楼玻璃|晴窗|smoked',n):k=1; s=np.array([.23,.34,.4])
    elif re.search(r'铁|铜|grip|frame|silver|anodized|pewter|h1black|zinc|iron',n):k=2
    elif re.search(r'box|叶|pine|leaf|hedge|olive',n):k=3
    return np.r_[np.clip(s,0,1)*255.,k]

def process(i):
    q,ids,mt,name=get(i)
    mid=q.mean(1)
    # Collisions and interactive objects are authored separately.
    if i in [973,974]:
        # Set jamb depth to the interior wall plane.
        q[:,:,2]=np.maximum(q[:,:,2],-1.17)
        for x in [12.36,15.36,18.36,21.36,24.36]:
            if i==973:x=-x
            q,ids=aperture(q,ids,x-.8,x+.8,.755,3.218)
    if i==976:
        # Keep all but the central double doors and identifiers.
        keep=~np.isin(ids,[j for j,n in enumerate(mt) if n in ['indigo','porcelain','silver','h1floor']])
        q,ids=q[keep],ids[keep]
        q[:,:,2]=np.maximum(q[:,:,2],-.25)
        q,ids=aperture(q,ids,-1.03,1.03,-1.4,2.665)
    if i==972:
        use=mid[:,1]>12.
        q,ids=q[use],ids[use]
    mid=q.mean(1)
    if i in [981,982,983,979]:
        q[:,:,1]+=.727
    dist = i<940
    # Real rear elevation of main building in the window view.
    if dist:
        q[:,:,1]+=.65
    side=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0])
    a=np.linalg.norm(side,axis=1)
    # Ignore surfaces invisible from this side and distant facade trim.
    use=(a>(.121 if dist else .00045))&(q[:,:,1].max(1)>-.028)
    if dist:use&=(mid[:,2]<93.) & (mid[:,0]<118.)
    if i==975:use&=(np.abs(mid[:,0])>52.)
    if i in (981,982,983):use&=(np.abs(mid[:,0])<26.)&(a>.005)
    q,side,ids=q[use],side[use],ids[use]
    # Face winding from Blender is inverted by Godot.
    normal=side/a[use,None]
    rgb=np.array([tone(n) for n in mt])[ids]
    seq.append((q[:,[0,2,1]],normal,rgb))

def pack(items):
    seq.clear()
    for i in items:
        process(i)
    v,n,c=[np.concatenate(g) for g in zip(*seq)]
    v=np.round(v.reshape(-1,3),4).astype('<f')
    n=np.repeat(n,3,axis=0).astype('<f')
    c=np.repeat(c,3,axis=0).round().astype('u1')
    raw=v.tobytes()+n.tobytes()+c.tobytes()
    return struct.pack('<I',len(v))+zlib.compress(raw,9)

near=pack([972,973,974,975,976,977,978,979,981,982,983])
far=pack([724,725,726,727,728,729,730,731,732,733,740,741,742,747,748,749])
output.write_bytes(struct.pack('<I',len(near))+near+far)
print("Hall and campus packed sizes", len(near), len(far))
