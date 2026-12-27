from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
import random,math
r=np.random.default_rng(43);random.seed(136)
out=Path(__file__).resolve().parents[1]/'game/art'
N=1024
def layer(s):
 a=r.normal(size=(s,s))
 q=ndimage.zoom(a,N/s,order=2,mode='grid-wrap',grid_mode=True)
 return (q-q.mean())/q.std()
p=[layer(2**i) for i in range(2,11)]
m=sum(v*.63**j for j,v in enumerate(p))
s=sum(v*.71**j for j,v in enumerate(p[4:]))
n=sum(v*.54**j for j,v in enumerate(p[::-1]))
m2=sum(v*.68**j for j,v in enumerate(p[2:]))
Image.fromarray(np.clip(np.stack([m,s,n,m2],-1)*42+128,0,255).astype('B')).save(out/'cloud.png')
a=Image.new('L',(512,512));dr=ImageDraw.Draw(a)
def stem(x,y,angle,l,depth):
 if depth==0:
  for t in range(7):
   al=angle+random.uniform(-1.9,1.9)
   xx=x+random.uniform(-13,13);yy=y+random.uniform(-13,13)
   a=random.uniform(10,27);b=random.uniform(4,11)
   dr.polygon([(xx+math.cos(al)*a*co+math.sin(al)*b*si,yy+math.sin(al)*a*co-math.cos(al)*b*si)for co,si in [(-.8,0),(-.35,.7),(.25,.93),(1,0),(.3,-1),(-.43,-.72)]],fill=random.randint(90,255))
  return
 nx=x+math.cos(angle)*l;ny=y+math.sin(angle)*l
 dr.line((x,y,nx,ny),fill=137,width=depth*2)
 for i in range(3):stem(nx,ny,angle+random.uniform(-.42,.42)+.83*(i-1),l*random.uniform(.48,.88),depth-1)
for i in range(6):stem(256,256,i*math.pi/3+random.uniform(-.25,.25),random.uniform(60,94),3)
a.resize((256,256),Image.Resampling.LANCZOS).save(out/'sprig.png')
v,u=np.mgrid[-1:1:256j,-1:1:256j];d=(u*u+v*v)**.5
glow=(np.exp(-d*5)*.51+np.exp(-d*d*134)*.45+.08*np.exp(-abs(v)*140-d*2))*(1-d.clip(0,1))
def alpha(m,name):
 im=Image.new('RGBA',(256,256),'white');im.putalpha(Image.fromarray(np.uint8(np.clip(m,0,1)*255)));im.save(out/(name+'.png'))
alpha(glow,'halo');alpha((1-d**2).clip(0,1)**1.65,'contact')
a=Image.new('RGBA',(512,512),(0,0,0,0));dr=ImageDraw.Draw(a)
dr.rounded_rectangle((24,24,488,488),112,fill='#0b1d25',outline='#17333f',width=7)
for radius in [80,130,179]:
 for z in [0,180]:dr.arc((256-radius,240-radius,256+radius,240+radius),z-42,z+42,fill='#ee7b46',width=18)
dr.polygon([(214,392),(247,223),(265,223),(298,392),(274,392),(256,295),(238,392)],fill='#ebeee2')
dr.ellipse((225,208,287,270),fill='#fff5dc');dr.line((176,394,336,394),fill='#ec7543',width=16)
a.save(out/'icon.png')
