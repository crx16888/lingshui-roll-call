"""Prepare local, original game audio. No microphone or network needed at runtime."""
import numpy as np, math, os, re, json
import scipy.signal as sig
import soundfile as sf
from pathlib import Path
W=Path(os.environ['W'])/'audio'
D=Path(__file__).resolve().parents[1]/'game/audio'
R=32000
rng=np.random.default_rng(628)
def t(d):return np.arange(round(d*R))/R
def noise(d,low=40,high=12000):
 a=filter(rng.normal(0,1,len(t(d))),low,high)
 return a/max(1e-5,np.std(a))
def filter(a,low,high):return sig.sosfilt(sig.butter(3,[low,high],btype='band',fs=R,output="sos"),a)
def mix(*clips):
 out=np.zeros(max(round(tm*R)+len(s) for tm,s in clips))
 for tm,s in clips:out[round(tm*R):round(tm*R)+len(s)]+=s
 return out
def fade(a,l=.001,r=.023):
 a=a.copy();lc=int(l*R);rc=int(r*R)
 a[:lc]*=np.linspace(0,1,lc);a[-rc:]*=np.linspace(1,0,rc)
 return a
def export(n,a,peak=.85,compression=.4):
 a=fade(a)
 a=np.tanh(a/np.max(abs(a))*(.8+compression))
 a*=peak/np.max(abs(a))
 sf.write(D/(n+'.wav'),a,R,subtype='PCM_16')
def wind(d,lo,hi,decay,rise=.0007):
 return noise(d,lo,hi)*np.exp(-t(d)*decay)*np.minimum(1,t(d)/rise)
def pop(d,p0,p1,decay,rise=.001):
 axis=t(d)
 phase=(p0-p1)*(.035*(1-np.exp(-axis/.035)))+p1*axis
 return np.cos(phase*np.pi*2)*np.exp(-axis*decay)*np.minimum(1,axis/rise)
def tick(s=1):
 return wind(.12,890,7350,120)*.48+pop(.12,1650*s,1230*s,78)*.26+wind(.12,330,480,72)*.6
def slide():
 return mix((0,tick(.53)*.65),(.015,wind(.14,1540,5600,24,.027)*.4),(.076,tick(1.45)),(.089,tick(.65)*.75),(.092,pop(.2,520,213,40)))
def slap():
 return mix((0,pop(.18,333,94,21)*1.2),(.004,wind(.16,400,3700,42)*.45),(.019,tick(.55)*.7))
def shot(heavy=False):
 d=.39
 snap=wind(d,640,14300,55)*.95+wind(d,179,1204,23)*.91+pop(d,285,73,22)*1.4+wind(d,87,342,32)*1.47
 if heavy:
  snap=snap+wind(d,86,488,14)*1.62+pop(d,295,47,12)*2.14+wind(d,1830,12560,31)*.53
 snap=np.tanh(1.15*snap)
 echo=wind(1.03,90,852,4.7,.016)*.43+wind(1.03,300,3285,6.4,.014)*.23
 return mix((0,snap),(.05,echo),(.082,snap*.13),(.165,snap*.074),(.09,tick(.82)*.19))
for i in range(3):
 export('shot'+str(i),shot(),.94,.7)
 export('boom'+str(i),shot(True),.97,.74)
 export('step'+str(i),mix((0,wind(.23,95,410,29)),(.007,pop(.26,147,61,22)*.7),(.027,wind(.21,1530,7480,21,.018)*.26),(.06,wind(.25,2600,7900,23,.021)*.16)),.73)
 export('shell'+str(i),mix((0,pop(.22,3721,3510,38)),(.002,tick(1.6)*.24),(.077,pop(.1,4450,4100,42)*.59),(.15,pop(.096,4330,4020,62)*.27)))
 export('hit'+str(i),mix((0,wind(.22,356,3542,42)),(.002,pop(.23,340,95,26)*1.7),(.019,wind(.17,110,2607,28)*.85),(.037,wind(.18,1470,4100,20)*.55)),.8)
export("metal",mix((0,tick()),(.009,pop(.33,4710,2230,19)*.28),(.003,wind(.29,2870,11220,31)*.31)))
export("pump",mix((0,slide()),(.25,slide()[::-1]*.53),(.39,slap()),(.405,tick(.74)*1.1)))
export("magout",mix((0,tick()),(.053,wind(.14,720,5100,13,.05)),(.134,tick(.46)*.9)))
export("magin",mix((0,slap()),(.023,tick(1.62)),(.049,tick(.65)*.53)))
export("rack",slide());export("clack",tick(.6));export("single",mix((0,tick(.4)),(.07,slap()),(.09,tick(1.8)*.67)))
export('swish',wind(.42,220,3710,11,.114)+wind(.42,80,210,9,.11))
export('claw',mix((0,wind(.28,186,2500,12,.045)*.7),(.035,wind(.21,900,6210,27)),(.038,pop(.3,311,48,21)*1.6),(.041,wind(.34,70,310,14))))
export('pulse',mix((0,pop(.25,105,49,18,.02)),(.164,pop(.25,94,48,22,.04)*.73)))
export('drop',mix((0,pop(.46,177,43,19)),(.013,wind(.4,150,961,17)*.64),(.1,wind(.4,230,3700,19)*.14)))
export('acquire',mix((0,tick()),(.08,slap()),(.168,pop(.42,1480,1450,16)*.51)))
export('beacon',mix((0,pop(.23,721,742,9)),(.23,pop(.21,925,920,10)*.86),(.4,pop(.6,771,785,12)*.8)))
export('knock',mix(*[(tm,pop(.23,421,231,29)+wind(.23,320,724,32)*.5) for tm in [0,.49,1.21]]))
export('scan',wind(.45,1600,5400,13)*.22+pop(.45,1114,1107,17)*.68)
export('choose',mix((0,tick(.63)),(.04,pop(.16,1180,1289,25)*.3)))
export('ping',mix((0,pop(.45,1240,1225,6)*.6),(.11,pop(.62,1741,1660,6)*.49),(.2,wind(.53,3250,5960,7,.05)*.042)))
export('head',mix((0,pop(.24,1012,549,35)),(.01,wind(.21,1880,5601,41)*.67),(.033,pop(.36,3203,2920,21)*.42)))
export('dead',mix((0,wind(.94,45,206,7)),(.012,pop(2,145,42,3)*1.5),(.09,wind(1.42,260,1203,5,.17)*.43)))
export('thunder',mix((0,wind(3.6,35,210,1.2,.128)),(.096,wind(2.85,160,637,1.92,.021)*.37),(.35,wind(3.04,32,121,.84,.3)*1.12),(.44,wind(1.9,760,3490,2.4,.035)*.069)))
def source(n,mono=True):
 x,rate=sf.read(W/(n+'.wav'),always_2d=True)
 return sig.resample_poly(x.mean(1) if mono else x,R,rate,axis=0)
for n,orig,overlap in [('theme','themeFinal',2.72),('storm','storm',3.2),('danger','danger',2.)]:
 x=source(orig,False)
 k=int(R*overlap)
 if n=='danger':
  rms=np.abs(x).max(1); y=np.max(rms.reshape(-1,320),axis=1)
  cor=sig.correlate(y-y.mean(),y-y.mean(),mode='full')[len(y)-1:];q=np.argmax(cor[34:68])+34
  period=np.argmax(cor[q*4-4:q*4+5])+q*4-4
  # choose a beat-aligned cut by comparing the drum envelopes
  match=max(range(3560,3910),key=lambda v:np.corrcoef(y[v:],y[:len(y)-v])[0,1]); k=len(x)-match*320
  print('rhythmic crossfade',k/R,q)
 ramp=np.arange(k)[:,None]/k
 x=np.concatenate((x[k:-k],x[-k:]*(np.cos(ramp*np.pi*.5))+x[:k]*np.sin(ramp*np.pi*.5)))
 sf.write(D/(n+'.ogg'),x*.78/np.max(abs(x)),R,format="OGG",subtype='VORBIS')
a=source("howl")
for i,(s,e) in enumerate([(.545,2.9),(5.29,8.49),(10.74,13.02),(14.35,17.46)]):
 export('growl'+str(i),a[int(s*R):int(e*R)],.87,.57)
for i,(s,e) in enumerate([(.58,1.1),(5.52,5.94),(10.82,11.51),(14.69,15.24)]):
 x=a[int(s*R):int(e*R)]
 export('grunt'+str(i),fade(x,.017,.122),.76,.91)
scripts=json.load(open(Path(__file__).with_name("speech.json")))
letters=json.load(open(Path(__file__).with_name("mail.json")))
letters.update(json.load(open(Path(__file__).with_name("night.json"))))
scripts.update(letters)
def shorten(x):
 # Cut long silences on quiet samples. Leave the original pitch and breathing.
 d=int(.01*R)
 e=np.std(x[:len(x)//d*d].reshape(-1,d),axis=1)
 hits=np.flatnonzero(e>.023*e.max())
 if len(hits)<2:return x
 out=[]
 anchor=0
 for k in np.flatnonzero(np.diff(hits)>48):
  a=hits[k];b=hits[k+1]
  out.extend((x[anchor:(a+13)*d],np.zeros(rng.integers(4,12)*d)))
  anchor=(b-13)*d
 out.append(x[anchor:])
 return np.concatenate(out)
manifest={}
for prefix,lines in scripts.items():
 if prefix=="coach":
  effects_rng=rng;rng=np.random.default_rng(59)
 a=source("vo"+prefix)
 for i,(start,end,txt) in enumerate(lines):
  key=prefix+str(i);txt=re.sub(r'\[.*?\]\s*','',txt)
  x=a[round((start-.131)*R):round((end+.169)*R)]
  if key=='coach1':x=np.r_[a[int(7.52*R):int(9.06*R)],a[int(11.96*R):int(13.36*R)]]
  if key=='control11':
   x=np.r_[a[int(65.2*R):int(66.8*R)],a[int(68.02*R):int(68.99*R)]];txt="离信号区太远了，快回来！"
  if key=='control12':x=a[int(69.9*R):int(71.949*R)];txt="撑住，附近有补给。"
  if key=='finaleb1':continue
  if prefix in letters:x=shorten(x)
  # Compression followed by an analogue radio bandpass and squelch tail
  x=filter(x,245,4800)
  x=np.tanh(x/(np.std(x)*3.21+.000001))*.69
  x=filter(x,280,4460)
  x=fade(x,.015,.029)
  n=len(x)/R
  x=mix((0,wind(.116,1200,8510,29)*.098),(0,pop(.085,2000,1345,44)*.18),(.062,x),(.105,x*.038),(.04,noise(n,600,5900)*.004),(n+.012,wind(.153,1080,5300,23)*.092))
  export(key,x,.91,.015)
  manifest[key]=[txt,round(len(x)/R,3)]
rng=effects_rng
json.dump(manifest,open(D/'voice.json','w'),ensure_ascii=False)
# Short effects are derived from this game's own dialogue and noise beds.
def resample_clip(key,lo,hi):
 x,_=sf.read(D/(key+'.wav'))
 return fade(x[round(lo*R):round(hi*R)],.017,.035)
e=resample_clip('she0',.11,2.31)
export('echo',mix((0,e),(.165,e*.41),(.399,e*.19),(.82,wind(1.69,88,230,1.31,.19)*.06)),.82)
export('echo_intro',resample_clip('control0',.037,2.26),.83)
export('drag',mix((0,wind(.38,273,560,11)*.93),(.012,pop(.26,137,68,23)),(.052,wind(.48,920,5610,9,.151)*.48),(.089,wind(.48,111,206,7,.055)*.64)),.76)
export('breath',mix((0,wind(.93,81,278,3,.176)*.99),(.05,wind(.86,1380,3030,2.6,.27)*.67)),.92)
# Loose bicycle freewheel, slowing as the player approaches the first stairs.
ticks=[];time=.0
while time<8.41:
 frag=mix((0,tick(1.56)*.33),(.006,wind(.067,3050,7310,71)*.24),(.018,pop(.083,1925,1949,63)*.16))
 ticks.append((time,frag*(1-.055*time)*rng.uniform(.68,1.02)))
 time+=.053+.00291*time*time
export("wheel",mix(*ticks),.75,.28)
export("bell",mix((0,pop(1.1,1848,1832,5.8)),(.001,pop(1.3,2311,2307,4.6)*.57),(.019,wind(.133,2550,11250,66)*.16),(.044,pop(1.11,1881,1826,6.1)*.22)),.75,.46)
# One contact per visible pulse on the two-band receiver.
export("tap",mix((0,pop(.21,477,223,29)+wind(.21,302,832,31)*.61),(.026,wind(.24,771,2700,46)*.135)),.83)
export("feedback",mix((0,pop(.48,533,136,6,.033)),(.0,wind(.86,1527,4055,6,.106)*.36),(.16,pop(.48,179,78,5,.027))),.72)
# Flexible polymer cartridge body, hollow end and the metal rim bouncing.
export('hulldrop',mix((0,pop(.24,381,163,28)),(.014,tick(.58)*.5),(.044,pop(.23,1666,1182,29)*.51),(.098,pop(.17,424,389,34)*.68),(.168,tick(.46)*.3)),.81)
for i in range(3):
 export('turf'+str(i),mix((0,wind(.19,105,510,21)),(.012,pop(.25,117,54,22)*.67),(.011,wind(.28,1350,5330,16,.023)*.52),(.041,wind(.25,2370,5110,16,.039)*.36)),.77)
 export('runway'+str(i),mix((0,wind(.23,131,390,25)),(.003,pop(.26,167,64,23)*1.3),(.024,wind(.17,995,3500,20,.011)*.23),(.042,pop(.112,2600,1210,26)*.036)),.8)
export("staticburst",mix((0,wind(.43,115,7600,21)),(.015,pop(.85,510,54,7)*1.16),(.046,wind(.48,90,210,32)*.64),(.022,wind(.37,4500,9800,13)*.25)),.9)

# Short radio cassette mechanism and the wind bed are separate from speech.
export("cassette",mix((0,slide()),(.119,wind(.39,312,5000,6.4,.074)*.31),(.286,tick(.51)),(.324,pop(.31,154,114,29)*1.36)),.87)
a=source("gust")
a=filter(a,67,10900)
sf.write(D/'gust.ogg',fade(a,.13,.86)*.91/np.max(abs(a)),R,format="OGG",subtype="VORBIS")

# Recede from ear level to the far end of the lane. Use the continuous engine wash
# in reverse and blend an air release into the beginning.
a=source("leaving")
a=fade(filter(a[::-1],38,4700),.36,1.1)
a=a/np.max(abs(a))
a=mix((.0,wind(.85,780,6130,5.4,.12)*.047),(.31,slap()*.092),(.79,a))
sf.write(D/'departure.ogg',a*.81/np.max(abs(a)),R,format='OGG',subtype='VORBIS')
