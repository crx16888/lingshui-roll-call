"""Bake 40 Hz jaw/rounding guides from the existing original winter lines."""
import numpy as np
import soundfile as sf
import json
from scipy.ndimage import gaussian_filter1d
from pathlib import Path

def envelope(file):
 data,sr=sf.read(file,always_2d=True)
 x=data.mean(axis=1)
 n=round(.028*sr)
 padded=np.pad(x,(n,n))
 window=np.hanning(2*n)
 frames=np.array([padded[i:i+2*n]*window for i in np.rint(np.arange(0,len(x)-1,sr/40)).astype(int)])
 p=np.abs(np.fft.rfft(frames,axis=1))**2
 f=np.fft.rfftfreq(2*n,1/sr)
 def power(lo,hi):return p[:,(f>=lo)&(f<hi)].sum(axis=1)
 low=power(85,470)
 mid=power(470,1120)
 high=power(1120,3750)
 effort=np.sqrt(low+mid+high*.37)
 effort=np.clip((effort/np.percentile(effort,96))**.70-.075,0,1)
 opening=effort*(.43+.67*np.sqrt(mid/(low+mid+high+.00001)))
 rounding=effort*(.92-2.46*np.sqrt(high/(low+mid+high+.00001)))
 features=gaussian_filter1d(np.stack((opening,rounding),axis=-1),.92,axis=0)
 return np.rint(np.clip(features,-1,1)*100).astype(int).ravel().tolist()

if __name__=='__main__':
 d=Path(__file__).resolve().parents[1]/'game/winter'
 lines=json.loads((d/'lines.json').read_text())
 tracks={k:envelope(d/'mix'/(k+'.ogg')) for k in lines if not k.startswith('studio')}
 (d/'articulation.json').write_text(json.dumps(tracks,separators=(',',':'))+'\n')
 print('Tracks:',len(tracks))
