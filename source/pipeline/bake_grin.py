#!/usr/bin/env python3
"""Fit the CC0 Colin smile and cheek displacements to the game's head (NumPy + SciPy)."""

import argparse
import hashlib
from pathlib import Path
import struct
import zipfile
import zlib

import numpy as np
from scipy.ndimage import gaussian_filter


def decode_fbx(path):
    """Read only the geometry nodes in the pinned binary FBX, version 7500+."""
    with zipfile.ZipFile(path) as bundle:
        data = bundle.read("colin_shape_data/colin_dst_rig.fbx")
    if data[:18] != b'Kaydara FBX Binary' or struct.unpack_from('<I', data, 23)[0] < 7500:
        raise ValueError("Unexpected FBX version")

    def prop(p):
        c = chr(data[p])
        p += 1
        if c in 'SR':
            n = struct.unpack_from('<I', data, p)[0]
            p += 4
            return data[p:p+n], p+n
        if c in 'fdlicb':
            n, compressed, size = struct.unpack_from('<III', data, p)
            p += 12
            b = data[p:p+size]
            if compressed:
                b = zlib.decompress(b)
            dtype = {'f':'<f4', 'd':'<f8', 'i':'<i4', 'l':'<i8', 'c':'u1', 'b':'u1'}[c]
            return np.frombuffer(b, dtype=dtype, count=n), p+size
        fmt = {'I':'<i', 'L':'<q', 'D':'<d', 'F':'<f', 'Y':'<h', 'C':'<?'}[c]
        return struct.unpack_from(fmt, data, p)[0], p+struct.calcsize(fmt)

    def nodes(p, stop):
        while p < stop:
            end, count, size, length = struct.unpack_from('<QQQB', data, p)
            if not end:
                break
            p += 25
            key = data[p:p+length].decode()
            p += length
            props = []
            childp = p + size
            for _ in range(count):
                val, p = prop(p)
                props.append(val)
            if p != childp or end > len(data):
                raise ValueError("Bad FBX node length")
            yield key, props, nodes(p, end)
            p = end

    for name, args, children in nodes(27, len(data)):
        if name == 'Objects':
            for key, values, sub in children:
                if key == 'Geometry':
                    geo = {x:y[0] for x, y, _ in sub if y}
                    yield values[1].split(b'\0')[0].decode(), values[2].decode(), geo


def triangles(indices):
    """FBX closes each polygon with the bitwise complement of its last index."""
    polygon = []
    for q in indices:
        polygon.append(int(q if q >= 0 else ~q))
        if q < 0:
            for i in range(2, len(polygon)):
                yield [polygon[0], polygon[i-1], polygon[i]]
            polygon = []


def project(src):
    groups = {}
    names = ('mouthSmile_L', 'mouthSmile_R', 'cheekSquint_L', 'cheekSquint_R')
    for name, kind, geom in decode_fbx(src):
        if kind == 'Mesh':
            u = geom['Vertices'].reshape(-1, 3)
            faces = triangles(geom['PolygonVertexIndex'])
        elif name in names:
            a = groups.setdefault(name[:-2], np.zeros_like(u))
            a[geom['Indexes']] += geom['Vertices'].reshape(-1, 3)

    # Level the eye line, then align eye, nose, lip and chin landmarks in mm.
    theta = .027
    x = (u[:, 0] + .028) - (u[:, 1] - 10.146)*theta
    y = (u[:, 1] - 10.146) + (u[:, 0] + .028)*theta
    v = u.copy()
    v[:, 0] = x * (9.18 - .49*np.exp(-((y+6.7)/1.83)**2))
    v[:, 1] = np.interp(
        y, [-20, -10.7, -8.9, -6.51, -4.9, -3.27, 0., 5., 12.],
        [-190, -106, -87, -63, -36, -24, 7., 53., 120.]
    )
    v[:, 1] += 2.8*np.exp(-((np.abs(x)-2.61)/1.28)**2 - ((y+6.65)/1.16)**2)
    v[:, 2] = u[:, 2]*9.2
    fields = []
    for key in ['mouthSmile', 'cheekSquint']:
        a = groups[key]
        fields.append(np.stack([a[:, 0]-theta*a[:, 1], a[:, 1]+theta*a[:, 0], -a[:, 2]], -1)*9.2)
    values = np.concatenate(fields, 1)

    # Sample the frontmost visible triangle at each 1 mm point in the rest pose.
    out = np.zeros((132, 145, 6))
    depth = np.full(out.shape[:2], -1.)
    for face in faces:
        tri = v[face]
        if tri[:, 2].max() < 35.:
            continue
        x0, y0 = np.ceil(tri[:, :2].min(0)).astype(int)
        x1, y1 = np.floor(tri[:, :2].max(0)).astype(int)
        if x0 > x1 or y0 > y1 or y0 > 23 or y1 < -108 or x0 > 72 or x1 < -72:
            continue
        xx, yy = np.meshgrid(
            np.arange(max(-72, x0), min(72, x1)+1), np.arange(max(-108, y0), min(23, y1)+1)
        )
        xx, yy = xx.ravel(), yy.ravel()
        a, b, c = tri[:, :2]
        basis = np.column_stack([b-a, c-a])
        if abs(np.linalg.det(basis)) < 1e-7:
            continue
        uv = (np.column_stack([xx, yy])-a) @ np.linalg.inv(basis).T
        bary = np.column_stack([1-uv.sum(1), uv])
        yz, xz = yy+108, xx+72
        z = bary @ tri[:, 2]
        keep = (bary.min(1) >= -1.e-6) & (z > depth[yz, xz])
        if np.any(keep):
            depth[yz[keep], xz[keep]] = z[keep]
            out[yz[keep], xz[keep]] = bary[keep] @ values[face]

    # Symmetrize the rest-space field. The live controls set left/right bias.
    out *= np.clip((depth-39)/17., 0., 1.)[..., None]
    out = gaussian_filter(out, (1.55, 1.55, 0))
    s = out[:, 72:].copy()
    s += out[:, 72::-1] * np.array([-1, 1, 1, -1, 1, 1])
    return s*.5


# Optimized once on this face and frozen for deterministic offline builds.
BASIS = np.array([
    [37.8, -58.4, 10.6, 28.3], [31.8, -65.8, 15.7, 24.1],
    [20.0, -63.5, 10.9, 8.3], [11.1, -65.6, 22.0, 14.9],
    [12.0, -65.6, 11.9, 6.0], [9.4, -36.5, 24.2, 27.1],
    [6.4, -33.7, 15.2, 25.8], [58.0, -43.3, 22.2, 14.3],
    [35.5, -62.8, 7.8, 22.5], [52.1, -41.0, 12.6, 16.4],
    [48.3, -18.2, 21.4, 14.1], [22.2, -21.9, 40.0, 17.1],
    [25.1, -90.2, 17.0, 22.4], [5.2, -67.4, 17.6, 14.1],
    [44.3, -58.6, 13.6, 32.0], [57.8, -5.3, 12.5, 29.4],
])


def fit(grid):
    """Fit both vector fields, scaling for this rig's lip clearance and action range."""
    x, y = np.meshgrid(np.arange(59), np.arange(-100, 1))
    x, y = x.ravel(), y.ravel()
    scale = [.67, .66, .43, .23, .29, .25]
    target = grid[y+108, x] * scale
    weights = (.5 + 1.5*np.exp(-((x-14)/19)**2 - ((y+62)/17)**2)
               + .37*np.exp(-((x-37)/21)**2 - ((y+21)/13)**2))
    cx, cy, wx, wy = BASIS.T
    features = np.exp(-((x[:, None]-cx)/wx)**2 - ((y[:, None]-cy)/wy)**2)
    centerline = x / np.sqrt(100. + x*x)
    coeff = np.zeros((len(BASIS), 6))
    pred = np.zeros_like(target)
    for channels, basis in (([0, 3], features*centerline[:, None]), ([1, 2, 4, 5], features)):
        weighted = basis * weights[:, None]
        obs = target[:, channels] * weights[:, None]
        coeff[:, channels] = np.linalg.solve(
            weighted.T @ weighted + .008*np.eye(len(BASIS)), weighted.T @ obs
        ).round(4)
        pred[:, channels] = basis @ coeff[:, channels]
    rms = np.sqrt(((pred-target)**2).mean(0))
    print('RMS before feathering (mm), smile XYZ and cheek XYZ', rms.round(4))
    if rms.max() > .22:
        raise ValueError("unexpected projection error")
    return coeff


def validate(coeff):
    """Check for local XY folding of the isolated field on a 0.5 mm grid."""
    def smooth(a, b, value):
        t = np.clip((value-a)/(b-a), 0, 1)
        return t*t*(3-2*t)

    x, y = np.meshgrid(np.arange(-63, 63.1, .5), np.arange(-110, 2, .5))
    u = np.abs(x)
    cx, cy, wx, wy = BASIS.T
    basis = np.exp(-((u[..., None]-cx)/wx)**2 - ((y[..., None]-cy)/wy)**2)
    mask = smooth(-106, -88, y)*(1-smooth(-11, 1, y))*(1-smooth(48, 61, u))
    d = (basis @ coeff)*mask[..., None]
    d[:, :, ::3] *= (x/np.sqrt(100+x*x))[..., None]
    for a, b in ((0, 0), (1, 0), (0, 1), (1, 1)):
        disp = d[:, :, :3]*a + d[:, :, 3:]*b
        yx, xx = np.gradient(x+disp[:, :, 0], .5)
        yy, xy = np.gradient(y+disp[:, :, 1], .5)
        jac = xx*yy - xy*yx
        print(f"Smile={a}, cheek={b}, XY Jacobian range {jac.min():.3f}–{jac.max():.3f}")
        if not np.all(jac > .25):
            raise ValueError("excessive compression of the projected skin")


def shader(coeff):
    lines = [
        '// Solved from Colin scan expressions, Filmic Worlds (CC0). See bake_grin.py.',
        '// xy = (absolute lateral distance, height). Result = outward, up, back in mm.',
        'vec3 scan_grin(vec2 xy, float grin, float raised) {',
        ' float a=clamp(grin,0.,1.);',
        ' float b=clamp(raised,0.,1.);',
        ' vec3 d=vec3(0.);',
    ]
    for (cx, cy, wx, wy), row in zip(BASIS, coeff):
        u, v, w, r, s, t = row
        lines.append(
            f' d+=(a*vec3({u:.4f},{v:.4f},{w:.4f})+b*vec3({r:.4f},{s:.4f},{t:.4f}))'
            f'*mound(xy,vec2({cx:.1f},{cy:.1f}),vec2({wx:.1f},{wy:.1f}));'
        )
    lines.extend([
        ' d.x*=xy.x*inversesqrt(100.+xy.x*xy.x);',
        ' float mask=smoothstep(-106.,-88.,xy.y)*(1.-smoothstep(-11.,1.,xy.y));',
        ' return d*mask*(1.-smoothstep(48.,61.,xy.x));',
        '}',
    ])
    return '\n'.join(lines)+'\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    digest = hashlib.sha256(args.archive.read_bytes()).hexdigest()
    if digest != 'd93910584d2a15521fe60397b7fa8020c036a015f7ca89c777d8aabb3ea7efc3':
        raise ValueError("Expected the original Colin CC0 rig archive")
    coeff = fit(project(args.archive))
    validate(coeff)
    args.output.write_text(shader(coeff), encoding='utf-8')


if __name__ == '__main__':
    main()
