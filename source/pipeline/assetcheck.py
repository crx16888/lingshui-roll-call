"""Offline consistency checks. Only --decode needs NumPy and SoundFile."""
from pathlib import Path
import argparse
import json
import re
import struct
import wave
import zlib

GAME = Path(__file__).resolve().parents[1] / "game"

def ensure(good,reason):
    if not good:
        raise ValueError(reason)

def audio_check():
    directory=GAME/"audio"
    cues=json.loads((directory/"voice.json").read_text(encoding="utf-8"))
    peaks=json.loads((directory/"peaks.json").read_text())
    archive=(GAME/"code/archive.gd").read_text(encoding="utf-8")
    clips=json.loads(re.search(r"^const FILES=(.*)$",archive,re.M)[1])
    ensure(len(clips)==16 and set(peaks)==set(clips),"Archive clip list differs from waveforms")
    duration=0.
    for key in set(cues)|set(clips):
        with wave.open(str(directory/(key+".wav")),"rb") as reader:
            n=reader.getnframes()
            seconds=n/reader.getframerate()
            count=len(reader.readframes(n))
            ensure(n>0 and reader.getnchannels()*reader.getsampwidth()*n==count,key+" has truncated PCM data")
            if key in cues:
                caption,expected=cues[key]
                ensure(caption.strip() and abs(seconds-expected)<.001,key+" caption or length mismatch")
                duration+=seconds
    return dict(voice_lines=len(cues),voice_duration_s=round(duration,3),archive_clips=len(clips))

def decode_audio():
    """Inspect decoded samples before game mixing, keeping the basic check dependency-free."""
    import numpy as np
    import soundfile as sf
    directory=GAME/"audio"
    files=sorted(p for p in directory.iterdir() if p.suffix in (".wav",".ogg"))
    required={"storm","theme","danger","courtyard","afterhours"}
    ensure(required.issubset({p.stem for p in files if p.suffix==".ogg"}),"Missing ambient or score loop")
    duration=0.
    peak=0.
    for path in files:
        with sf.SoundFile(str(path)) as stream:
            x=stream.read(dtype="float32",always_2d=True)
            ensure(len(x)>0 and len(x)==stream.frames and np.isfinite(x).all(),path.name+" failed decoding")
            duration+=len(x)/stream.samplerate
        level=float(np.max(np.abs(x)))
        ensure(level>.001,path.name+" appears silent")
        ensure(level<1.,path.name+" reaches or exceeds digital full scale")
        peak=max(peak,level)
    return dict(decoded_audio_files=len(files),decoded_duration_s=round(duration,3),
                max_abs_sample=round(peak,5))

def world_check():
    directory=GAME/"art"
    records=json.loads((directory/"lastbus.json").read_text())
    ensure(len(records)==6,"Expected six sections")
    for leg,item in enumerate(records):
        name=directory/f"line{leg}.lsc"
        ensure(len(zlib.decompress(name.read_bytes()))==4096*4096,name.name)
        if leg:
            ensure(item["start"]==records[leg-1]["stop"],f"Broken route at section {leg+1}")
    ensure(len(zlib.decompress((directory/"walk.lsc").read_bytes()))==2*4096**2,"Incorrect walking grid size")
    total=0
    with (directory/"overview.lsc").open("rb") as f:
        cells,=struct.unpack("<I",f.read(4))
        for i in range(cells):
            level,size,n=struct.unpack("<III",f.read(12))
            buf=zlib.decompress(f.read(size))
            ensure(level<=2 and n%3==0 and len(buf)==n*20,f"Bad geometry group {i}")
            total+=n//3
        ensure(f.read()==b"","Trailing data in overview geometry")
    return dict(campus_cells=cells,campus_triangles=total,signal_stops=len(records),
                initial_route_model_m=round(sum(x["length"] for x in records),1))

def references():
    paths=set()
    for folder in ("code","shaders"):
        for f in (GAME/folder).iterdir():
            if f.suffix not in (".gd",".gdshader"):continue
            for x in re.findall(r'''['"]res://([^'"]+\.(?:gdshader|png|json|gd|jpg|wav|ogg|lsc|tscn))['"]''',f.read_text()):
                if "%" not in x:paths.add(x)
    for x in sorted(paths):ensure((GAME/x).is_file(),x+" absent")
    return dict(literal_resource_paths=len(paths))

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--decode",action="store_true",help="Decode WAV and Ogg files and check their signal levels")
    args=parser.parse_args()
    result={**audio_check(),**world_check(),**references()}
    if args.decode:
        result.update(decode_audio())
    print(json.dumps(result,indent=2))
