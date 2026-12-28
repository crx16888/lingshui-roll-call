"""Fit the walking outfit to the same scan as the gallery costume.

See measure_shen.py for source, licence and extraction. Coordinates are
millimetres in the local rig. Keep the cervical opening fixed and never
move a joint or contact plane. The kaftan hid the legs and the insides of
the fingers: infer the missing shape, do not draw a second opaque body.
"""
from functools import lru_cache
from pathlib import Path

import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter1d, map_coordinates

from sculpt import unit, Shape, c8
from winter_clothes import _loft, _sphere, _surface


@lru_cache(maxsize=1)
def _scan():
    with np.load(Path(__file__).with_name('shen_fit.npz'), allow_pickle=False) as file:
        return {key: file[key].astype(float) for key in file.files}


def _ramp(a, b, x):
    t = np.clip((x-a)/(b-a), 0., 1.)
    return t*t*(3.-2.*t)


def _spline(x, y):
    curve = PchipInterpolator(x, y)
    return lambda t: curve(np.clip(t, x[0], x[-1]))


def _adjust(piece, warp):
    """Deform trim and fabric together. Transport the original hard and
    smooth normals by the cofactor matrix of the same nonlinear map.
    """
    v, n, c = piece.arrays()
    p, ids = np.unique(v.reshape(-1, 3), axis=0, return_inverse=True)
    p = p.T*1000.
    d = ids.reshape(-1, 3)
    out = warp(*p).T[d]*.001
    dx, dy, dz = [(warp(*(p+step)).T-warp(*(p-step)).T)/.12
                  for step in (np.eye(3)*.06)[:, :, None]]
    adj = np.stack([np.cross(dy, dz), np.cross(dz, dx), np.cross(dx, dy)], 1)
    if np.min(np.sum(dx*adj[:, 0], axis=1)) < .28:
        raise ValueError('Fold in '+piece.name+' body fit')
    normal = unit(np.einsum('ijk,ijkl->ijl', n, adj[d]))
    face = unit(np.cross(out[:, 1]-out[:, 0], out[:, 2]-out[:, 0]))
    crease = np.einsum('ij,ij->i', face, normal.mean(axis=1)) < .04
    normal[crease] = face[crease, None]
    piece.batch = [(out, normal, c)]


def fit(pieces):
    data = _scan()
    # The original sash pinches a loose printed dress. Replace its gathers
    # with two flat side darts and move the belt *part* of the way to the
    # measured waist. Keep overlap above the independently animated skirt.
    sway = data['waist'].mean(0)
    h, radius = sway[sway[:, 1].argmin()]
    dh = np.clip(((h-4)*1.695-925.-142.)*.55, -12., 12.)
    waist = np.clip((radius-16.)/113., .96, 1.095)
    shoulder = data['shoulder'].mean()
    chest = data['chest'].mean(0)
    yy = (chest[:, 0]-4)*1.695-925.
    depth = (chest[:, 2]-chest[:, 1])*.5
    # Follow the front profile where there is no sleeve. Remove the
    # outward drape at the bottom and add space for the padded yoke.
    depth += np.interp(yy, [250., 303., 382., 447.], [-27., -9., 13., 22.])
    plate = np.interp(yy, [250., 284., 316., 362., 402., 449.],
                     [110., 124., 124., 111., 101., 85.])
    rib = _spline(yy, np.clip(gaussian_filter1d(depth-plate, 1.2), -8., 9.))
    # Shoulder drop measured along both deltoids. Fit to a common relaxed
    # posture by averaging the raised and hanging sides, then smoothing.
    top = gaussian_filter1d(data['slope'].mean((0, 1)), 1.1)
    span = np.arange(36, 101, 4)*1.66
    base = np.interp(span, [60., 82., 115., 136., 152., 166.],
                     [491., 482., 473., 466., 458., 455.])
    drop = _spline(span, np.clip(top-top[2]-(base-base[2]), -10., 8.))
    wx = _spline([37., 87., 130., 161., 220., 299., 386., 444., 495.],
                 [1., 1.+.47*(waist-1), waist, waist, 1.+.55*(waist-1),
                  shoulder*.414/145., shoulder*.403/149., shoulder*.424/157., 1.])
    hip = data['hip'].mean(0)
    hip_w = np.median(hip[7:17, 1])
    hip_d = np.median(hip[7:17, 2])
    seat = _spline((hip[:, 0]-4)*1.695-999., gaussian_filter1d(hip[:, 1:], 1.65, axis=0))

    def shoulder_line(x, y):
        t = abs(x)
        return drop(t)*_ramp(67., 107., t)*_ramp(377., 450., y)

    def bodice(x, y, z):
        panel = _ramp(221., 291., y)*_ramp(465., 405., y)
        bb = _ramp(42., 121., y)*_ramp(290., 164., y)
        p = y+dh*bb+shoulder_line(x, y)
        q = z*(1.+.44*(waist-1.)*bb)
        q += rib(y)*panel*np.tanh(z/76.)
        return np.array([x*wx(y), p, q])

    def skirt(x, y, z):
        w = _ramp(0., -63., y)*_ramp(-317., -150., y)
        outer, depth = seat(y).T
        # The hem needs room to stride. Follow the captured hip profile,
        # then graduate back to the original flare at the lower edge.
        nw = 1.+w*np.clip((outer+18.)/181.-1., -.044, .052)
        nd = 1.+w*np.clip((depth-19.)/137.-1., -.05, .066)
        return np.array([x*nw, y, z*nd+2.1*w])

    stations = data['arm']
    elbow = np.median(stations[-9:-2, 1:3], 0)
    # Ease over the biceps is inferred from the elbow and shoulder span.
    # Keep the sleeve cap inside the shoulder pad and taper towards
    # the existing elbow pivot used by the motion-capture retarget.
    cap = np.clip(.5*shoulder+18.-215., -17., 6.)
    roundness = np.clip((elbow[0]+16.)/46., .93, 1.05)
    ax = _spline([-331., -290., -191., -91., -28., 31.],
                 [1., 1., roundness, roundness-.01, roundness, 1.])
    cx = _spline([-330., -254., -147., -45., -5., 31.],
                 [0., 0., -.6, .45*cap, .79*cap, cap])

    def upper(x, y, z):
        a = x*ax(y)+j*cx(y)
        return np.array([a, y+shoulder_line(a+170.*j, y+439.), z*ax(y)])

    # Frame 7 exposes a straight forearm down to the wrist. Subtract the
    # captured arm's lean before adding sleeve ease, cuff and lining.
    dims = _spline(stations[:, 0], gaussian_filter1d(stations[:, 1:3], 1.55, axis=0))

    def lower(x, y, z):
        width, depth = dims(630.+y*.468).T
        weight = _ramp(-240., -180., y)*_ramp(-9., -57., y)
        ax = np.clip((width+13.4)/38., .895, 1.064)
        az = np.clip((depth+11.2)/43., .916, 1.064)
        return np.array([x*(1.+weight*(ax-1.)), y, z*(1.+weight*(az-1.))])

    # No bare knee or calf in this capture. The fitted boot and covered
    # upper leg interpolate between ankle, instep and hip, not between
    # the outer folds of a full-length dress. Both sides use the same
    # dimensions, mirrored about the two original leg axes.
    small, long = np.median(data['ankle'][:, 2:7], axis=(0, 1))
    foot = np.clip((np.mean(data['forefoot'])+10.5)/92., .94, 1.07)
    apex = np.clip(.58*small+.077*hip_w, 44., 50.)
    knee = apex/47.
    # The scan's sandal has a high heel. Compensate for the oblique
    # ankle section when matching the pitch of the game boot.
    ank = np.clip((small/2.+3.)/36., .92, 1.078)
    az = np.clip((long*.405+3.)/42., .935, 1.071)
    calf = np.clip((.52*small+.134*hip_w)/53., .96, 1.07)
    thigh = np.clip((hip_w*.402)/66., .92, 1.045)
    tx = _spline([-467., -425., -360., -340., -267., -197., -100., 12.],
                 [knee, knee, .5*(knee+thigh), .5*(knee+thigh),
                  thigh, thigh, thigh, 1.])
    sx = _spline([-485., -426., -375., -332., -283., -165., -60., -25., 45.],
                 [foot, foot, 1., ank, ank, calf, knee, knee, knee])
    sz = _spline([-485., -403., -318., -277., -143., -35., 45.],
                 [1., 1., az, az, calf, knee, knee])

    def upper_leg(x, y, z):
        amount = _ramp(-321., -257., y)*_ramp(-127., -182., y)
        depth = tx(y)+.023*amount*np.clip(hip_d/hip_w, .9, 1.1)
        return np.array([x*tx(y), y, z*depth-1.93*amount])

    def lower_leg(x, y, z):
        return np.array([x*sx(y), y, z*sz(y)])

    funcs = {'coat': bodice, 'hem': skirt, 'arm': upper, 'hand': lower,
             'leg': upper_leg, 'shin': lower_leg}
    for piece in pieces:
        j = -1 if '-' in piece.name else 1
        _adjust(piece, funcs[piece.name.rstrip('-1')])


def _skin_shell(g, pieces):
    """Unite the separate finger volumes and sampled metacarpals during
    the bake. Supersampled oriented winding along X -> one soft isosurface.
    A shared web between fingers replaces hard seams at the first knuckle.
    """
    from scipy.ndimage import gaussian_filter
    from scipy.spatial import cKDTree

    pos, _, colors = pieces.arrays()
    mm = pos*1000.
    pitch = 1.68
    lo = mm.min(axis=(0, 1))-10.
    xyz = (mm-lo)/pitch
    dims = tuple(np.ceil(xyz.max(axis=(0, 1))).astype(int)+9)
    grid = np.zeros(dims)
    # Orthographic scan conversion in narrow strips. A tiny offset avoids
    # casting a ray exactly through a shared vertex of the triangulation.
    xyz += np.array([0., .0000113, .0000571])
    a, b, c = xyz.transpose(1, 0, 2)
    b, c = b-a, c-a
    det = b[:, 1]*c[:, 2]-c[:, 1]*b[:, 2]
    start = np.ceil(xyz[:, :, 1:].min(axis=1)).astype(int)
    size = np.floor(xyz[:, :, 1:].max(axis=1)).astype(int)+1-start
    for k in np.flatnonzero((abs(det) > 1.e-8) & np.all(size > 0, axis=1)):
        dy, dz = np.ogrid[:size[k, 0], :size[k, 1]]
        y, z = dy+start[k, 0]-a[k, 1], dz+start[k, 1]-a[k, 2]
        left = (y*c[k, 2]-z*c[k, 1])/det[k]
        right = (z*b[k, 1]-y*b[k, 2])/det[k]
        ij = np.nonzero((left >= 0) & (right >= 0) & (left+right < 1))
        hit = a[k, 0]+left[ij]*b[k, 0]+right[ij]*c[k, 0]
        i = hit.astype(int)
        iy, iz = ij[0]+start[k, 0], ij[1]+start[k, 1]
        direction = -np.sign(det[k])
        grid[i, iy, iz] += direction*(1.+i-hit)
        grid[i+1, iy, iz] += direction*(hit-i)
    w = np.clip(np.cumsum(grid, axis=0), 0., 1.)
    # A softer blend at the knuckles keeps the proximal web smooth. Keep
    # the far ends of the fingers separated, even in the relaxed pose.
    weight = _ramp(-350., -315., np.arange(dims[1])*pitch+lo[1])[None, :, None]
    field = gaussian_filter(w, .73)*(1.-weight)+gaussian_filter(w, 1.29)*weight
    field = (.446-field)[::2, ::2, ::2].copy()
    # Resolve checkerboard faces between touching finger pads before
    # creating the dual contour. Otherwise four faces may share an edge.
    for _ in range(8):
        changed = False
        for axis in range(3):
            m = np.moveaxis(field, axis, 0)
            a, b, c, d = [m[:, u, v] < 0 for u, v in
                          [(slice(None, -1), slice(None, -1)), (slice(1, None), slice(None, -1)),
                           (slice(1, None), slice(1, None)), (slice(None, -1), slice(1, None))]]
            for i, j, k in np.argwhere((a == c) & (b == d) & (a != b)):
                tile = m[i, j:j+2, k:k+2]
                index = np.argmax(np.where(tile < 0., tile, -1.))
                tile.flat[index] = .046
                changed = True
        if not changed:
            break
    # Surface nets: accumulate cut-edge midpoints per cell.
    blocks, cuts = [], []
    step = np.array([field.shape[1]*field.shape[2], field.shape[2], 1])
    for axis in range(3):
        m = np.moveaxis(field, axis, 0)
        p = np.argwhere((m[:-1] >= 0) != (m[1:] >= 0))
        p = p[:, ([0, 1, 2], [1, 0, 2], [1, 2, 0])[axis]]
        ix = p@step
        a, b = field.ravel()[ix], field.ravel()[ix+step[axis]]
        cross = p.astype(float)
        cross[:, axis] += a/(a-b)
        j, k = step[(axis+1) % 3], step[(axis+2) % 3]
        ring = ix[:, None]+np.array([0, -j, -j-k, -k])
        ring[a > 0] = ring[a > 0, ::-1]
        blocks.append(ring)
        cuts.append(cross)
    points = np.vstack(cuts)
    ids, inverse, counts = np.unique(np.vstack(blocks), return_inverse=True, return_counts=True)
    corners = inverse.reshape(-1, 4)
    p = np.zeros((len(ids), 3))
    for col in corners.T:
        np.add.at(p, col, points)
    p = p/counts[:, None]
    # One tangential pass evens out the irregular sampling along diagonals.
    near = np.zeros_like(p)
    for u, v in zip(corners.T, np.roll(corners, 1, axis=1).T):
        np.add.at(near, u, p[v])
        np.add.at(near, v, p[u])
    p = .67*p+.33*near/(2*counts[:, None])
    normals = unit(np.stack([map_coordinates(arr, p.T, order=1)
                             for arr in np.gradient(field)], axis=1))
    mm_pos = p*(2.*pitch)+lo
    # Cumulative winding is sampled at half a cell offset along the
    # scanline. Undo that offset before laying down the nail beds.
    mm_pos[:, 0] += .5*pitch
    d, nbr = cKDTree(mm.reshape(-1, 3)).query(mm_pos, 9)
    factor = 1./(1.+d**2)
    shade = (colors.reshape(-1, 4)[nbr]*factor[:, :, None]).sum(1)/factor.sum(1)[:, None]
    # Slightly warmer joints and fingertips, less saturated on the palm.
    x, y, z = mm_pos.T
    warmth = np.exp(-((y+309.)/11.)**2)+.81*_ramp(-355., -386., y)
    shade[:, 3] = 15.
    shade[:, :3] *= 1.+warmth[:, None]*np.array([.02, -.044, -.047])
    triangles = corners[:, [0, 1, 2, 0, 2, 3]].reshape(-1, 3)
    g.raw(mm_pos[triangles]*.001, shade[triangles], normals[triangles])


def hand(g, side, skin):
    """Retopologize the measured dorsum and wrist with the original hand's
    separate digit topology. Preserve curl, thumb web and individual nails.
    The distal tips and thumb were fused to cloth in the source scan.
    """
    data = _scan()
    arm = data['arm']
    j = side
    # h=523 is the local minimum of the carpal width. Do not transfer
    # the compressed fingertip silhouette below the metacarpal heads.
    h = np.linspace(472., 540., 23)[:, None]
    w, r, center, offset = _spline(arm[:, 0], arm[:, 1:])(h).transpose(2, 0, 1)
    ang = np.linspace(0., 2*np.pi, 32, endpoint=False)[None]
    u = np.cos(ang)
    v = -np.sin(ang)
    y = np.broadcast_to(-239.+(h-523.)*1.66, (len(h), 32)).copy()
    pos = np.broadcast_arrays((h-472.)/4., (v+1.)*7.)
    visible = _ramp(.01, .68, u*j)
    rel = map_coordinates(data['dorsal'], pos, order=2, mode='nearest')
    transfer = np.stack([map_coordinates(channel, pos, order=1)
                         for channel in data['colour'].transpose(2, 0, 1)], -1)
    # Blend to a generated palm along the sides. The captured dorsum is
    # not rotationally symmetric. Retain the flatter little-finger edge.
    ridge = np.clip(rel-w*u*j, -4.25, 5.25)
    dorsal = u*w+j*visible*ridge*.88
    knuckle = _ramp(509., 472., h)
    dorsal *= 1.-.29*knuckle**3
    x = dorsal-j*((center-138.)*.48+knuckle*2.3)
    z = v*(r+1.95*knuckle)-(offset-174.)*.37
    # Relax the tendons, sweep the line of knuckles, and finish the palm
    # just inside the base of the fingers.
    y += knuckle**2*(2.2*v+5.*v*v)
    web = np.exp(-((h-487.)/17.)**2)
    x += j*.82*web*visible*np.cos((v+.09)*11.)
    tone = (1.-.119*_ramp(481., 472., h)-.128*_ramp(530., 540., h))*(1.-.102*web)
    tint = np.clip((transfer-1.)*.28, -.086, .08)*visible[:, :, None]
    color = np.broadcast_to(c8(skin), (len(h), 32, 4)).astype(float).copy()
    color[:, :, :3] *= (1.+tint)*tone[:, :, None]
    volumes = Shape("palm")
    _surface(volumes, np.stack([x, y, z], axis=-1), color, 1.)
    nail = 'd89b8b:15'
    _loft(volumes, [(-346, 3, 4, -22*j, -43), (-343, 6.1, 7, -21*j, -44),
              (-333, 7.7, 8.3, -20*j, -44), (-319, 8, 8.7, -19*j, -44, .97),
              (-309, 9, 9, -16*j, -42), (-294, 10.3, 12.1, -12*j, -35),
              (-278, 11.3, 12., -8*j, -26), (-263, 8., 8., -5*j, -18)],
          skin, 12)
    _sphere(g, (-19*j, -335., -50.94), (4.4, 6.8, 1.45), nail, n=8, rings=4)
    digits = data['digits']
    lengths = np.linalg.norm(np.diff(digits[:, :, :3], axis=1), axis=2).sum(axis=1)
    # Fused tips bias the last two measurements short. Use anatomical
    # ratios to the middle finger as priors for the missing pads.
    expected = lengths[1]*np.array([.933, 1., .951, .781])
    lengths = .26*lengths+.74*expected+7.3
    for i, length in enumerate(lengths):
        z0 = (i-1.5)*17.88-1.48
        y0 = (-309., -311., -310., -305.)[i]
        radius = np.median(digits[i, 1:5, 3])*.405+[2.46, 2.47, 2.41, 1.71][i]
        radius = np.clip(radius, 7.24, 8.76)
        curl = (17.4, 22., 26., 30.)[i]+2.15*np.sin(i+j*1.5)

        def point(t):
            return (-j*(1.+curl*t**1.82-1.64*np.sin(t*np.pi)),
                    y0-length*t+(4.7+2.29*i)*t*t,
                    z0+(i-1.47)*6.93*t-(1.2+1.63*i)*t*t)
        rows = []
        for t, width, light in [(1., .32, .95), (.97, .63, .985), (.918, .77, 1.),
                                (.816, .76, 1.), (.70, .86, .99), (.61, .835, 1.),
                                (.47, .96, .99), (.392, .96, .98), (.28, .96, 1.),
                                (.15, 1.065, .976), (.0, .96, .944)]:
            px, py, pz = point(t)
            rows.append((py, radius*width*1.056, radius*width, px, pz, light))
        _loft(volumes, rows, skin, 10, .941)
        px, py, pz = point(.876)
        _sphere(g, (px+radius*.673*j, py, pz), (1.38, 5.32, 4.06),
                nail, 10, (0, 0, -j*(19.+5.5*i)), 5)
    _skin_shell(g, volumes)
