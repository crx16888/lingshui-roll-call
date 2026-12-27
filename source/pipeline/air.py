"""High-pass filter wind rumble, keep stereo and crossfade a seamless loop."""
import numpy as np
import os, soundfile as sf
from pathlib import Path
from scipy import signal as sig
w=Path(os.environ['W'])/'audio'
d=Path(__file__).resolve().parents[1]/'game/audio'
rate=32000
for name in ['courtyard','afterhours']:
 a,r=sf.read(w/(name+'.wav'),always_2d=True)
 x=sig.resample_poly(a,rate,r,axis=0)
 x=sig.sosfilt(sig.butter(2,79,btype='highpass',fs=rate,output='sos'),x,axis=0)
 x+=sig.sosfilt(sig.butter(2,1780,btype='highpass',fs=rate,output='sos'),x,axis=0)*.52
 z=round(3.62*rate)
 phi=np.linspace(0,np.pi/2,z,endpoint=False)[:,None]
 x=np.concatenate([x[z:-z],np.cos(phi)*x[-z:]+np.sin(phi)*x[:z]])
 x*=min(.8/np.max(np.abs(x)),.106/np.std(x))
 print(name,len(x)/rate,20*np.log10(np.std(x)),20*np.log10(np.max(abs(x))))
 sf.write(d/(name+'.ogg'),x,rate,format='OGG',subtype='VORBIS')

