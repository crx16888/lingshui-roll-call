"""Cut and mix separate, approved voice takes and build cue and waveform tables.
The private recordings are not required by the exported game."""
from pathlib import Path
import argparse, json, math, re, shutil, zlib
import numpy as np
import scipy.signal as dsp
import soundfile as sf
base=Path(__file__).resolve().parents[1]/'game'
radio=base/'radio'
lines=json.loads((radio/'lines.json').read_text())
orig=json.loads((base/'audio/voice.json').read_text())
master=json.loads((base/'audio/peaks.json').read_text())
R=32000
def seconds(t):
    return int(round(t*R))
def band(a,lo,hi):
    return dsp.sosfilt(dsp.butter(3,[lo,hi],btype='bandpass',fs=R,output='sos'),a)
def ramp(a,front=.009,back=.026):
    a=a.copy()
    n,m=seconds(front),seconds(back)
    a[:n]*=np.linspace(0,1,n)
    a[-m:]*=np.linspace(1,0,m)
    return a
def radio_voice(x,key):
    rng=np.random.default_rng(zlib.crc32(key.encode()))
    # Band limit and level speech separately from the short radio gates.
    x=band(x,232,5230)
    rms=np.std(x)
    if not .001<rms<.4:raise ValueError((key,rms))
    x=np.tanh(x/(rms*3.2))*.695
    x=ramp(band(x,265,4870))
    def hiss(d,hz=1220):
        v=band(rng.normal(0.,1.,seconds(d)),hz,8220)
        return v/np.std(v)
    out=np.zeros(len(x)+seconds(.165))
    t=np.arange(seconds(.116))/R
    head=hiss(.116)*np.exp(-30*t)*.093+.147*np.cos(2*math.pi*(2010*t-3140*t*t))*np.exp(-53*t)
    out[:len(t)]+=head
    out[seconds(.062):seconds(.062)+len(x)]+=x
    out[seconds(.105):seconds(.105)+len(x)]+=x*.036
    out[seconds(.04):seconds(.04)+len(x)]+=hiss(len(x)/R,670)*.0039
    n=seconds(.153)
    out[-n:]+=hiss(.153,1150)*np.exp(-24*np.arange(n)/R)*.077
    out=ramp(out,.001,.023)
    out=np.tanh(.819*out/np.abs(out).max())
    return .89*out/max(.001,np.abs(out).max())
def envelope(path):
    a,sr=sf.read(path,always_2d=True)
    rms=np.array([np.sqrt(np.mean(p*p)) for p in np.array_split(a,123)])
    return [round(len(a)/sr,3),*[round(100*(x/max(.01,rms.max()))**.65) for x in rms]]
def cut(x,start,end,key):
    lo=max(0,seconds(start-.295))
    hi=min(len(x),seconds(end+.360))
    x=x[lo:hi]
    frame=R//100
    e=np.std(x[:len(x)//frame*frame].reshape(-1,frame),axis=1)
    idx=np.flatnonzero(e>e.max()*.018)
    if not len(idx):raise ValueError(key+' no speech')
    if idx[0]<4 or idx[-1]>len(e)-5:print('EDGE',key,idx[0],len(e)-idx[-1])
    left=max(0,idx[0]-11)
    right=min(len(e),idx[-1]+18)
    parts=[];pt=left
    for i in np.flatnonzero(np.diff(idx)>63):
        a,b=idx[i:i+2]
        parts.extend([x[pt*frame:(a+14)*frame],np.zeros(5*frame)])
        pt=b-14
    parts.append(x[pt*frame:right*frame])
    return np.concatenate(parts)
def process(folder,object_names,output):
    entries={k:{} for k in lines}
    choices={}
    edits=folder/'edits.json'
    if edits.is_file():choices=json.loads(edits.read_text())
    for stem in object_names:
        metadata=json.loads((folder/'locales'/(stem+'.json')).read_text())
        loc=metadata['locale']
        src=folder/'private'/(stem+'.wav')
        x,r=sf.read(src,always_2d=True)
        if not np.isfinite(x).all() or abs(len(x)/r-metadata['seconds'])>.025:raise ValueError(stem+' duration')
        x=dsp.resample_poly(x.mean(1),R,r)
        for row in metadata['rows']:
            key=row['id'];uid=loc+'_'+key
            if key not in orig or row['text']!=lines[loc][key]:raise ValueError((stem,key,'transcript mismatch'))
            selection=choices.get(uid,{})
            if selection.get('mute') or selection.get('source',stem)!=stem:continue
            if key in entries[loc]:raise ValueError(uid+' selected twice')
            segment=cut(x,selection.get('start',row['start']),selection.get('end',row['end']),uid)
            if 'voice_mix' in selection:
                # Smooth conspicuous register jumps between takes from the same actor.
                import parselmouth as pm
                pitch,formant=selection['voice_mix']
                segment=pm.praat.call(pm.Sound(segment,R),'Change gender',70,490,formant,pitch,.90,1.).values[0]
            clip=radio_voice(segment,uid)
            path=output/loc/(key+'.ogg')
            path.parent.mkdir(exist_ok=True,parents=True)
            sf.write(path,clip,R,format='OGG',subtype='VORBIS')
            decoded,sr=sf.read(path)
            if np.max(np.abs(decoded))>=1.:
                sf.write(path,clip*.89,R,format='OGG',subtype='VORBIS')
                decoded,sr=sf.read(path)
            if np.max(np.abs(decoded))>=1. or not np.isfinite(decoded).all():raise ValueError(uid+' bad level')
            duration=round(len(decoded)/sr,3)
            if duration<orig[key][1]*.43 or duration>orig[key][1]*1.28:print('TIMING',uid,duration,orig[key][1])
            entries[loc][key]=duration
    catalog={}
    for loc in ['zh','db','sc','yue']:
        clips=entries.get(loc,{k:value[1] for k,value in orig.items()})
        arc={};samples={}
        for k in clips:
            env=envelope((base/'audio'/(k+'.wav')) if loc=='zh' else output/loc/(k+'.ogg'))
            if k in master:arc[k]=env
            samples[k]=env
        catalog[loc]=dict(files=clips,archive=arc,samples=samples)
        print(loc,len(clips),'of',len(orig), 'duration',round(sum(clips.values()),1), 's')
    target=output/'catalog.json'
    target.write_text(json.dumps(catalog,separators=(',',':'),sort_keys=True)+'\n')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('folder',type=Path)
    p.add_argument('takes',nargs='*')
    p.add_argument('--dest',type=Path,default=radio)
    a=p.parse_args()
    a.dest.mkdir(exist_ok=True,parents=True)
    for loc,x in lines.items():
        assert x.keys()==orig.keys(),loc
    process(a.folder, a.takes, a.dest)
