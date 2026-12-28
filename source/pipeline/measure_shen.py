"""Rebuild shen_fit.npz without retaining the raw scan.

Source: Vaishakh I Kuppast, Real Women modelling (CC BY 4.0)
https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958
https://creativecommons.org/licenses/by/4.0/
In the project root: python3 pipeline/measure_shen.py /path/to/98a9dc4.glb
All landmark coordinates below use the validated GLB's local frame. The
same scales and orientation are used in scan_outfit.py. The garment was
loose; see BODY_SOURCES.md for assumptions. This is not a bare-body scan.
"""
import sys
from pathlib import Path

import numpy as np
from scipy.ndimage import gaussian_filter, gaussian_filter1d

from scan_outfit import load


def select(source, pose):
    v, _, rgb = load(source, pose)
    r, g, b = rgb.T
    # Segment skin only inside local landmark boxes. The print on the
    # original kaftan also contains red and orange patches.
    skin = (r > g*1.08) & (g > b*1.05) & (r > b*1.34) & (r > .22) & (g > .085)
    return v.astype(float).T, skin, rgb.astype(float)


def span(a, pct=2):
    return np.diff(np.percentile(a, [pct, 100-pct]))[0]


def extremity(frame):
    (x, y, z), skin, rgb = frame
    # In poses 2 and 3 the feet are side by side. Sample the ankle on
    # the right of the image where the hem ends well above the malleoli.
    # Footwear is pitched in this scan, so use width, never sole length.
    heights = np.arange(46, 115, 8)
    dims = []
    for h in heights:
        k = skin & (abs(y-h) < 4) & (z > 459) & (z < 521) & (x < 312)
        a = np.stack([z[k], x[k]], axis=1)
        a -= np.median(a, axis=0)
        _, _, axes = np.linalg.svd(a, full_matrices=False)
        depth, width = map(span, (a@axes.T).T)
        dims.append([width, depth])
    toe = (y > 11) & (y < 30) & (z > 453) & (z < 516) & (x < 242)
    return np.array(dims)*1.66, span(z[toe])*1.66


def dorsal(frame):
    """Unwrap the *visible* metacarpal surface. Keep separate samples
    along/across the hand so the relaxed palm does not inherit the pose
    (the scanned fingertips curl against the hip and are merged there).
    """
    (x, y, z), skin, rgb = frame
    roi = skin & (x < 162) & (z > 132) & (z < 205) & (y > 460) & (y < 641)
    x, y, z, rgb = x[roi], y[roi], z[roi], rgb[roi]
    stations = np.arange(472, 637, 4)
    bands, relief, chroma = [], [], []
    for h in stations:
        sel = abs(y-h) < 4
        lo, hi = np.percentile(z[sel], [2, 98])
        outer, inner = np.percentile(x[sel], [2, 98])
        center = (outer+inner)/2
        bands.append([h, (inner-outer)*.83, (hi-lo)*.83, center, (lo+hi)*.5])
        xx, cc = [], []
        # The reverse side is fused to the skirt at some stations.
        # Take the nearest skin points to the dorsal side, then estimate
        # colour differences there independently of the global illumination.
        for zz in np.linspace(hi, lo, 15):
            use = sel & (abs(z-zz) < 2.8)
            near = np.flatnonzero(use)
            if len(near) < 5:
                near = np.argsort(((y-h)/4)**2+((z-zz)/2.8)**2)[:9]
            near = near[np.argsort(x[near])[:max(2, len(near)//3)]]
            xx.append((center-np.median(x[near]))*1.66)
            cc.append(np.median(rgb[near], axis=0))
        relief.append(xx)
        chroma.append(cc)
    bands = gaussian_filter1d(bands, .97, axis=0, mode='nearest')
    bands[:, 0] = stations
    r = gaussian_filter(relief, (.73, .8))
    c = gaussian_filter(chroma, (.9, .91, 0))
    c = c/np.median(c, axis=(0, 1))
    return dict(arm=bands, dorsal=r, colour=c)


def fingers(frame):
    # Split four dorsal ridges of the splayed right hand in pose 2.
    # The anchor rails are hand-picked on a projection along -X, then
    # each section is snapped in 3D to the median visible surface.
    (x, y, z), skin, rgb = frame
    ok = skin & (x < 235) & (x > 178) & (y > 579) & (y < 656) & (z > 351) & (z < 412)
    x, y, z = x[ok], y[ok], z[ok]
    paths = []
    for z0, y0, z1, y1 in [(364, 623, 401, 646), (364, 618, 405, 631),
                            (364, 607, 401, 615), (364, 598, 392, 590)]:
        axis = np.array([z1-z0, y1-y0])
        axis = axis/np.linalg.norm(axis)
        along = (z-z0)*axis[0]+(y-y0)*axis[1]
        radial = (y-y0)*axis[0]-(z-z0)*axis[1]
        run = []
        for d in np.linspace(0., np.hypot(z1-z0, y1-y0), 8):
            valid = (abs(along-d) < 3.65) & (abs(radial) < 5.35)
            run.append([np.median(x[valid]), np.median(y[valid]),
                        np.median(z[valid]), span(radial[valid], 4)])
        paths.append(run)
    return gaussian_filter1d(paths, .7, axis=1, mode='nearest')*1.66


def torso(frame, cx, cz, yaw):
    (x, y, z), skin, rgb = frame
    co, si = np.cos(np.radians(yaw)), np.sin(np.radians(yaw))
    # Align the upper body by the horizontal shoulder axis (the head
    # looks in a different direction). Level each shoulder before merging.
    u = (x-cx)*co-(z-cz)*si
    d = (z-cz)*co+(x-cx)*si
    band = (abs(d) < 65) & (y > 760) & (y < 854)
    topline = []
    for side in [-1, 1]:
        heights = []
        for rad in np.arange(36, 101, 4):
            heights.append(np.percentile(y[band & (abs(u-side*rad) < 4)], 98))
        topline.append(heights)
    # The right sleeve is flared. Do not mistake its connected cloth
    # surface for the ribcage. Sample front and back only on the midline.
    chest = []
    for h in np.arange(700, 817, 8):
        k = (abs(y-h) < 4.) & (abs(u) < 31.)
        chest.append([h, *np.percentile(d[k], [4, 96])])
    h = np.arange(796, 811, 3)
    span_shoulder = np.median([span(u[(abs(y-t) < 3) & (abs(d) < 38)], 1) for t in h])
    # The sash narrows under the right arm. Follow the cloth inward
    # from that side, and use the unobstructed hip span below both hands.
    waist = []
    for h in np.arange(604, 639, 4):
        k = ~skin & (abs(y-h) < 4.) & (x > 149) & (abs(z-cz) < 58)
        waist.append([h, cx-np.percentile(x[k], 3)])
    hip = []
    for h in np.arange(445, 586, 7):
        k = ~skin & (abs(y-h) < 4.) & (x > 134) & (x < 350)
        hip.append([h, span(x[k], 1)*.83, span(z[k & (abs(x-cx) < 33)], 5)*.83])
    return dict(shoulder=span_shoulder*1.66, slope=np.array(topline)*1.695,
                chest=np.array(chest)*[1., 1.66, 1.66], waist=np.array(waist)*[1., 1.66],
                hip=np.array(hip))


def measure(src):
    first = select(src, 1)
    ankle1, shoe1 = extremity(first)
    ankle2, shoe2 = extremity(select(src, 2))
    a = torso(select(src, 5), 252., 268., -13.)
    last = select(src, 6)
    b = torso(last, 246., 179., 0.)
    data = {k: np.stack([a[k], b[k]]) for k in a}
    data.update(dorsal(last))
    data.update(digits=fingers(first), ankle=np.stack([ankle1, ankle2]), forefoot=[shoe1, shoe2])
    if not all(np.isfinite(x).all() for x in map(np.asarray, data.values())):
        raise ValueError('Missing body scan section')
    return {k: np.round(v, 4).astype('<f4') for k, v in data.items()}


if __name__ == '__main__':
    data = measure(sys.argv[1])
    out = Path(__file__).with_name('shen_fit.npz')
    np.savez_compressed(out, **data)
    print(out, out.stat().st_size, 'bytes')
