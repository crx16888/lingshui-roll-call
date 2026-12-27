"""Small amplitude envelopes for the in-game audio log. Source is the processed mix."""
from pathlib import Path
from json import dumps
import numpy as np
import soundfile as sf
audio=Path(__file__).resolve().parents[1]/'game'/'audio'
data={}
for k in ['control0','he1','she2','knock','relay0','line0','relay4','line2','friend0','noteb0','noteb1','friend4','finaleb0','friend2','noteb2','finaleb8']:
 a,r=sf.read(audio/(k+'.wav'),always_2d=True)
 rms=np.array([np.sqrt(np.mean(p*p)) for p in np.array_split(a,123)])
 data[k]=[round(len(a)/r,3),*[round(100*(x/max(.01,rms.max()))**.65) for x in rms]]
(audio/'peaks.json').write_text(dumps(data,separators=(',',':'))+'\n')
