from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np,random
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'game/art'
f=ImageFont.truetype(str(Path.home()/'Library/Fonts/NotoSansCJKsc-Black.otf'),332)
im=Image.new("L",(1630,433),0);d=ImageDraw.Draw(im)
for i,ch in enumerate("凌水晚点名"):
 d.text((i*317+16,9),ch,255,font=f,anchor="lt")
im=im.crop(im.getbbox())
w,h=im.size
im=im.transform((w+int(.129*h),h),Image.Transform.AFFINE,(1,.125,-.125*h,0,1,0),Image.Resampling.BICUBIC)
a=np.asarray(im).copy(); r=np.random.default_rng(2020)
a=np.uint8(a*r.uniform(.89,1.,a.shape))
img=Image.fromarray(a)
d=ImageDraw.Draw(img);random.seed(53)
for s in range(5100):
 x=random.uniform(0,w);y=random.uniform(0,h)
 size=random.expovariate(1.)
 d.line((x,y,x+size*1.18,y-.42*size),random.randint(0,155),width=random.choice([1,1,2,3]))
for i in range(16):
 x=random.randint(0,w);y=random.randint(0,h)
 d.line((x,y,x+random.randint(81,160),y-random.randint(0,32)),random.randint(0,189),width=random.randint(1,2))
# Respect the exact silhouette of the typeset title.
img=Image.fromarray(np.minimum(np.array(im),np.array(img)))
title=Image.new("RGBA",img.size,"white");title.putalpha(img)
title.save(out/'title.png')
print(title.size)
