"""Convert the two Live Link Face ROM files to portable, offline Godot curves.

Python 3.9+, standard library. See FACE_SOURCES.md for terms and acquisition.
Use: python3 bake_face.py path/to/anim path/to/face_samples.gd
"""
import argparse
import bisect
import csv
import hashlib
import math
from pathlib import Path
from statistics import median

SHA256 = {
    3: "424bf902b436ee7bcb6dc5ef722e13348cd995e7f6d2e510abdebedfcf1b74f6",
    4: "985a5699f1384e41155480b32353d53a8851c9dc7598acf3c26187a8dadfb317",
}

FPS = 30
# Filename suffix, first time in seconds, frame intervals, central fixation
# interval (local seconds) for per-take eye calibration.
CLIPS = {
    "smile":  (4, 8 + 14 / 30, 112, (1.80, 2.70)),
    "soft":   (3, 112 + 29 / 30, 120, (1.40, 2.54)),
    "laugh":  (3, 128 + 16 / 30, 121, (.10, 3.73)),
    "rest":   (4, 64.5, 132, (.30, 3.10)),
    "look":   (4, 116.7, 78, (2.10, 2.50)),
    "blink":  (3, 2 + 8 / 30, 17, (.0, .56)),
    "speech": (4, 41.2, 147, (.60, 2.60)),
}
FIELDS = "smile_l smile_r blink_l blink_r cheek squint wide jaw rounding lower upper dimple press brow asymmetry x y".split()
SCALE = 4096


def tc(s):
    hour, minute, second, sub = map(float, s.split(":"))
    # The fractional timecode counts sixtieths. Most rows are two ticks apart.
    return ((hour * 60 + minute) * 60 + second) + sub / 60


def source(directory, take):
    p = directory / f"alex_rom_{take}.csv"
    if hashlib.sha256(p.read_bytes()).hexdigest() != SHA256[take]:
        raise ValueError(f"Unexpected CSV: {p}")
    with p.open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    times = [tc(d.pop("Timecode")) for d in rows]
    if not all(0 < b - a < .08 for a, b in zip(times, times[1:])):
        raise ValueError("Unexpected timecode discontinuity")
    return [t - times[0] for t in times], [{k: float(v) for k,v in d.items()} for d in rows]


def at(data, t):
    times, rows = data
    pos = bisect.bisect_right(times, t)
    if not 0 < pos < len(times):
        raise ValueError("Time outside take")
    # Pick the nearest frame to preserve short eyelid closures, interpolating
    # only across a missing camera sample. Jitter is under one hundredth of a frame.
    t0, t1 = times[pos - 1], times[pos]
    a, b = rows[pos - 1], rows[pos]
    if t1 - t0 < .05:
        return a if t - t0 < t1 - t else b
    u = (t - t0) / (t1 - t0)
    return {key: a[key] + (b[key] - a[key]) * u for key in a}


def clip(x, lo=0.0, hi=1.0):
    return max(lo, min(hi, x))


def channels(d, take):
    def pair(k):
        return (d[k + "Left"] + d[k + "Right"]) * .5

    pitch = (d["LeftEyePitch"] + d["RightEyePitch"]) * .5
    yaw = (d["LeftEyeYaw"] + d["RightEyeYaw"]) * .5
    # Looking down partially covers the eye without being a blink. True
    # closures are brief high peaks; preserve small bilateral timing differences.
    def blink(side):
        baseline = .09 if take == 3 else .018
        down = max(0., pitch - .14)
        onset = baseline + (1.48 if take == 3 else .76) * down
        value = d["EyeBlink" + side]
        return clip((value - onset) / (.72 - onset))

    sl, sr = d["MouthSmileLeft"], d["MouthSmileRight"]
    smile_bias = (sr - sl) * 4.8 + (d["MouthRight"] - d["MouthLeft"]) * .63
    brow = .67 * d["BrowInnerUp"] + .33 * pair("BrowOuterUp") - .13 - .62 * pair("BrowDown")
    mouth_round = d["MouthPucker"] * 1.64 + (d["MouthFunnel"] - .12) * .88 - .13
    return [
        clip(sl), clip(sr), blink("Left"), blink("Right"),
        clip((pair("CheekSquint") - .018) * 3.96),
        clip((pair("EyeSquint") - .032) * 2.86),
        clip(pair("EyeWide")),
        clip(d["JawOpen"] - d["MouthClose"]), clip(mouth_round),
        clip(pair("MouthLowerDown") - .055), clip(pair("MouthUpperUp") - .032),
        clip((pair("MouthDimple") - .028) * 3.86),
        clip((pair("MouthPress") - .022) * 3.54),
        clip(brow, -1.), clip(smile_bias, -1.), yaw, -pitch
    ]


def resample(data, take, start, count, fixation):
    samples = [channels(at(data, start + i/FPS), take) for i in range(count + 1)]
    eye_reference = [j for j, d in enumerate(samples) if max(d[2:4]) < .34]
    # The pupils are not observable through a closed eyelid. During a blink
    # interpolate the last and next measured fixation rather than looking down.
    for k in (-2,-1):
        observed = [samples[j][k] for j in eye_reference if fixation[0] <= j/FPS <= fixation[1]]
        center = median(observed)
        values = [row[k] for row in samples]
        for i, row in enumerate(samples):
            if i not in eye_reference:
                p = bisect.bisect_left(eye_reference, i)
                a, b = eye_reference[max(p-1,0)], eye_reference[min(p,len(eye_reference)-1)]
                values[i] = samples[a][k] if a == b else (samples[a][k]*(b-i) + samples[b][k]*(i-a))/(b-a)
        for i, row in enumerate(samples):
            row[k] = values[i] - center
    if not all(len(row)==len(FIELDS) and all(math.isfinite(x) for x in row) for row in samples):
        raise ValueError("Invalid face sample")
    return [[round(x * SCALE) for x in row] for row in samples]


HEADER = """extends RefCounted
# Live Link Face ROM excerpts, copyright (c) 2021 Alexandre Donciu-Julin, MIT.
# Full license in FACE_SOURCES.md. Generated with pipeline/bake_face.py.
# Time in seconds. Eye motion is relative, in radians, positive right/up.
"""
FOOTER = """
static func duration(clip: String) -> float:
 return float(TRACKS[clip].size() - 1) / FPS

static func sample(clip: String, seconds: float) -> Dictionary:
 var rows: Array = TRACKS[clip]
 var frame := clampf(seconds * FPS, 0.0, float(rows.size() - 1))
 var index := floori(frame)
 var first: Array = rows[index]
 var last: Array = rows[mini(index + 1, rows.size() - 1)]
 var out := {}
 for i in FIELDS.size():
  out[FIELDS[i]] = lerpf(float(first[i]), float(last[i]), frame - index) / SCALE
 out.smile = (out.smile_l + out.smile_r) * 0.5
 out.blink = (out.blink_l + out.blink_r) * 0.5
 out.gaze = Vector2(out.x, out.y)
 return out
"""


def bake(directory, destination):
    sources = {n:source(directory, n) for n in SHA256}
    out = [HEADER, f"const FPS = {FPS}.0\n", f"const SCALE = {SCALE}.0\n",
           'const FIELDS = ["' + '","'.join(FIELDS) + '"]\n', "const TRACKS = {\n"]
    for name, values in CLIPS.items():
        rows = resample(sources[values[0]], *values)
        out.append(f' "{name}": [\n')
        out.extend("  [" + ",".join(map(str, row)) + "],\n" for row in rows)
        out.append(" ],\n")
    out += ["}\n", FOOTER]
    destination.write_bytes("".join(out).encode("utf-8"))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="folder containing original alex_rom_3.csv and alex_rom_4.csv")
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    bake(args.directory, args.destination)
