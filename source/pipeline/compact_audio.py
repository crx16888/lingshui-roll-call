"""A short mechanical game sound, designed to leave gaps in sustained fire."""
import numpy as np, soundfile as sf
from scipy import signal
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'game/audio'
sr=32000
rng=np.random.default_rng(55136)
def band(t,lo,hi,rate,delay=0.,rise=.00048):
 x=signal.sosfilt(signal.butter(3,[lo,hi],fs=sr,btype='bandpass',output='sos'),rng.standard_normal(len(t)))
 time=np.maximum(t-delay,0.)
 return x/(x.std()+1e-8)*np.minimum(1.,time/rise)*np.exp(-time*rate)
for i in range(3):
 t=np.arange(21120)/sr
 scale=rng.uniform(.967,1.037)
 cone=np.sin(2*np.pi*scale*(87.*t+3.61*(1.-np.exp(-69*t))))*np.exp(-47*t)*np.minimum(1,t/.0015)
 thump=band(t,110,362,39)*1.43+cone*2.11
 snap=band(t,1820,12930,113)*1.17+band(t,387,2292,48)
 scrape=band(t,1040,6784,132,.033)*.73+band(t,510,2900,232,.046)*.61
 front=np.tanh(.76*(thump+snap+scrape))
 tail=.167*band(t,201,1274,9,.039,.009)+.114*band(t,76,634,10,.067,.011)
 sound=front+tail+.12*np.roll(front,2170)+.042*np.roll(front,3217)
 wave=np.tanh(sound*1.28)
 wave*=.93/wave.max()*np.clip((.659-t)/.107,0.,1.)
 sf.write(out/('auto%d.wav'%i),wave,sr,subtype='PCM_16')
