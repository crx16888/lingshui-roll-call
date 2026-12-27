"""Retarget real walking from Ian Mason's 100STYLE onto our coat rig.

Only the 32-sample phase curves ship. The source BVH is development input.
See WALK_SOURCES.md for provenance, licence and the reproducible command.
"""
import argparse
from hashlib import sha256
from pathlib import Path
import subprocess

import numpy as np
from scipy.ndimage import gaussian_filter1d
from scipy.spatial.transform import Rotation


SOURCE = "https://drive.google.com/uc?id=1-TqZdIJvpr-QVvAmYJREUZkuAgpAQSfd&export=download"
SHA256 = "2f28800baa299547c42c257d1c926172542a1e69b46a3d3e6aa0aded0e9b40f6"
OUTPUT = Path(__file__).resolve().parents[1] / "game/winter/walk_samples.gd"
# Zero-based heel contacts (right, left, next right). Distinct takes of
# ordinary forward walking, selected for turn rate and reciprocal arm swing.
CUTS = [
    ((535, 575, 613), (1369, 1411, 1452)),   # Lin
    ((1869, 1910, 1951), (535, 575, 613)),   # Shen
    ((613, 652, 694), (1615, 1658, 1699)),   # Xu
]
N = 128
STANCE = .605


def read_bvh(raw):
    """Forward kinematics in the original BVH's intrinsic Y-X-Z order."""
    header, rows = raw.decode("ascii").replace("\r", "").split("MOTION\n")
    stack, names, parents, offsets = [], [], [], []
    for line in header.splitlines():
        args = line.split()
        if not args:
            continue
        if args[0] in ("ROOT", "JOINT"):
            names.append(args[1])
            parents.append(stack[-1] if stack else -1)
            stack.append(len(names) - 1)
        elif args[0] == "End":
            stack.append(-1)
        elif args[0] == "}":
            stack.pop()
        elif args[0] == "OFFSET" and stack[-1] >= 0:
            offsets.append(np.array(args[1:], float) * .01)
        elif args[0] == "CHANNELS":
            assert args[-3:] == ["Yrotation", "Xrotation", "Zrotation"]
    count, interval, values = rows.split("\n", 2)
    assert abs(float(interval.split()[-1]) - 1 / 60) < .000001
    data = np.fromstring(values, sep=" ").reshape(int(count.split()[-1]), 3*len(names) + 3)
    matrix = Rotation.from_euler("YXZ", data[:, 3:].reshape(-1, 3), degrees=True)
    matrix = matrix.as_matrix().reshape(len(data), -1, 3, 3)
    pos = np.empty((len(data), len(names), 3))
    pos[:, 0] = data[:, :3] * .01
    for i, parent in enumerate(parents[1:], 1):
        pos[:, i] = pos[:, parent] + matrix[:, parent] @ offsets[i]
        matrix[:, i] = matrix[:, parent] @ matrix[:, i]
    return dict(zip(names, pos.swapaxes(0, 1))), dict(zip(names, matrix.swapaxes(0, 1)))


def unit(v):
    return v / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-8)


def local(v, axes):
    return np.einsum("nij,ni->nj", axes, v)


def extract(x, rot):
    """Remove the travelled path. Keep small hip translations, chest and head
    orientation, independent shoulder/elbow motion, wrist twist and both feet.
    The positive-X side of a character facing -Z is the actor's right side.
    """
    root = x["Hips"]
    path = gaussian_filter1d(root, 16., axis=0)
    tangent = np.gradient(path, axis=0)
    tangent[:, 1] = 0.
    back = -unit(tangent)
    up = np.zeros_like(back)
    up[:, 1] = 1.
    axes = np.stack([np.cross(up, back), up, back], 2)
    loc = {key: local(value-root, axes) for key, value in x.items()}
    shift = local(root-path, axes)
    shift[:, 1] = root[:, 1]

    def orientation(name):
        q = axes.swapaxes(1, 2) @ rot[name] @ np.diag([-1, 1, -1])
        return Rotation.from_matrix(q).as_euler("YXZ")

    # The overcoat is a single rigid piece. Fit it to the measured shoulder
    # line and spine, rather than copying an individual vertebra's rotation.
    line = unit(loc["RightShoulder"] - loc["LeftShoulder"])
    spine = loc["Neck"]
    shoulder = np.column_stack([
        np.arctan2(-line[:, 2], line[:, 0]),
        np.arctan2(spine[:, 2], spine[:, 1]),
        .68*np.arcsin(line[:, 1]) + .32*np.arctan2(-spine[:, 0], spine[:, 1]),
    ])
    trunk = Rotation.from_euler("YXZ", shoulder).as_matrix()
    columns = [shift, orientation("Hips"), shoulder, orientation("Head")]

    def angles(v):
        return np.arctan2(-v[:, 2], -v[:, 1]), np.arcsin(np.clip(unit(v)[:, 0], -.999, .999))

    for side, sign in [("Right", 1.), ("Left", -1.)]:
        upper = local(loc[side+"Elbow"] - loc[side+"Shoulder"], trunk)
        swing, spread = angles(upper)
        arm = Rotation.from_euler("YXZ", np.column_stack([swing*0., swing, spread])).as_matrix()
        fore = local(local(loc[side+"Wrist"] - loc[side+"Elbow"], trunk), arm)
        bend, side_bend = angles(fore)
        palm = local(local(rot[side+"Wrist"][:, :, 1], axes), trunk)
        twist = np.unwrap(np.arctan2(-sign*palm[:, 2], sign*palm[:, 0]))
        ankle = loc[side+"Ankle"]
        tip = loc[side+"Toe"] - ankle
        pitch = np.arctan2(tip[:, 1], -tip[:, 2]) + np.arctan2(.0969983, .19151588)
        columns.append(np.column_stack([
            swing, sign*spread, bend, sign*side_bend, twist, pitch,
            ankle[:, 0]*sign, ankle[:, 2], x[side+"Ankle"][:, 1], x[side+"Toe"][:, 1],
        ]))
    return np.column_stack(columns)


def cycle(channels, cut):
    a, b, c = cut
    # Align both heel strikes so the game can retime them for the route.
    t = np.linspace(0., 1., N+1)
    frames = np.interp(t, [0., .5, 1.], cut)
    data = np.column_stack([
        np.interp(frames, np.arange(a, c+1), channel[a:c+1]) for channel in channels.T
    ])
    # Remove the slow drift of the original path and close the loop.
    data -= (t*t*(3.-2.*t))[:, None] * (data[-1] - data[0])
    return gaussian_filter1d(data[:-1], 1.8, axis=0, mode="wrap")


def scaled(values, limit):
    values = values - values.mean(axis=0)
    return values * np.asarray(limit) / np.maximum(np.max(np.abs(values), axis=0), .0005)


def profile(channels, cuts, index):
    a, b = [cycle(channels, cut) for cut in cuts]
    motion = .72*a + .28*b
    # Equalise excursion for the coat rig, preserving the recorded time
    # offsets, left/right asymmetry, flexion and changing acceleration.
    result = np.zeros_like(motion)
    result[:, :12] = scaled(motion[:, :12], [
        .025, .015, .009, .111, .024, .033, .073, .018, .034, .029, .011, .014,
    ])
    for start, offset in [(12, 0), (22, N//2)]:
        source = np.roll(motion[:, start:start+10], -offset, axis=0)
        p = np.arange(N)/N
        out = np.empty_like(source)
        # Keep the reference neutral proportions. Shift the mean outward in
        # gait.gd to clear each character's thick sleeves and winter coat.
        out[:, :5] = scaled(source[:, :5], [
            (.191, .212, .173)[index], .029, .113, .036, .106,
        ])
        out[:, 5] = np.clip(source[:, 5], -1.15, .46) * .55
        out[:, 6] = scaled(source[:, 6], .016)
        # Ankle displacement in travel space, expressed as a correction to
        # a Hermite sweep. No absolute horizontal translation enters the game.
        u = np.clip((p-STANCE)/(1.-STANCE), 0., 1.)
        z = source[:, 7]
        z0 = np.interp(STANCE, p, z)
        stride = (cuts[0][2]-cuts[0][0])/60.*.94
        progress = ((p-STANCE)*stride+z0-z) / ((1.-STANCE)*stride+z0-z[0])
        out[:, 7] = np.clip(progress-u*u*(3.-2.*u), -.12, .12) * np.sin(np.pi*u)
        # Boot clearance and the forefoot rocker above the stance floor.
        height = np.minimum(source[:, 8] - np.percentile(source[:, 8], 10),
                            source[:, 9] - np.percentile(source[:, 9], 15))
        out[:, 8] = .052*np.clip(height/.047, 0., 1.)*np.sin(np.pi*u)**.5
        out[:, 9] = np.maximum(0., -out[:, 5]) * np.sin(np.pi*u)
        result[:, start:start+10] = np.roll(out, offset, axis=0)
    return np.rint(result[::4] * 10000.).astype(int)


def bake(raw):
    channels = extract(*read_bvh(raw))
    lines = [
        "extends RefCounted",
        "# Generated by pipeline/bake_walk.py. Do not hand edit.",
        "# The 100STYLE Dataset - Ian Mason, https://www.ianxmason.com/100style/",
        "# CC BY 4.0 https://creativecommons.org/licenses/by/4.0/",
        "# Adapted Neutral_FW.bvh. Cut, retimed, blended and fitted to this rig.",
        "# 32 cyclic knots per profile. Units are 1e-4 metres, radians or ratios.",
        "# 0 hip xyz, 3 pelvis yxz, 6 shoulders yxz, 9 head yxz.",
        "# 12 right and 22 left: swing, spread, flex, deflection, wrist,",
        "# foot pitch, lateral swing, advance correction, clearance, rocker.",
        "const TRACKS = [",
    ]
    for i, cuts in enumerate(CUTS):
        lines.append(" [")
        for row in profile(channels, cuts, i):
            lines.append("  [" + ",".join(map(str, row)) + "],")
        lines.append(" ],")
    lines.append("]")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="external cache path for Neutral_FW.bvh")
    parser.add_argument("--download", action="store_true", help="fetch the source if absent")
    parser.add_argument("--check", action="store_true", help="verify without modifying game assets")
    args = parser.parse_args()
    if args.download and not args.source.exists():
        args.source.parent.mkdir(parents=True, exist_ok=True)
        raw = subprocess.check_output(["curl", "--fail", "--silent", "--show-error", "--location", SOURCE])
        if sha256(raw).hexdigest() != SHA256:
            raise SystemExit("Source checksum mismatch. The BVH download was not saved.")
        args.source.write_bytes(raw)
    raw = args.source.read_bytes()
    if sha256(raw).hexdigest() != SHA256:
        raise SystemExit("Expected the original Neutral_FW.bvh. See WALK_SOURCES.md.")
    text = bake(raw)
    if args.check:
        if OUTPUT.read_bytes() != text.encode("utf-8"):
            raise SystemExit("Bundled motion differs from the regenerated curves.")
    else:
        OUTPUT.write_bytes(text.encode("utf-8"))
    print("Verified", OUTPUT.name, len(text), "bytes")


if __name__ == "__main__":
    main()
