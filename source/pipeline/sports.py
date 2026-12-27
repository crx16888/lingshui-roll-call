"""Fictional event lighting, timing gantries and last-lap relay equipment."""
from sculpt import *
random.seed(711)
ink='182334';metal='36485b:1';silver='9fb5c7:1';red='fb4018:3';led='b5edff:3';gold='ff8b2f:2';mint='65ffe2:2';panel='132433';orange='f4601b'
g=Shape('mast')
for u in [-1,1]:
 for v in [-1,1]:
  g.tube((u*1.02,.03,v*1.02),(.44*u,23.,.44*v),.11,metal,.07,n=8)
  for i in range(10):
   r=1.02-.058*i
   g.tube((r*u,i*2.3,r*v),(-(r-.058)*u,(i+1)*2.3,(r-.058)*v),.053,silver,n=5)
   g.tube((r*u,i*2.3,r*v),((r-.058)*u,(i+1)*2.3,-(r-.058)*v),.056,metal,n=5)
g.box((0,22,0),(6.4,.16,2.41),metal,.067)
for i in range(3):
 h=22.44+1.03*i
 g.box((0,h,-.45),(6.48,.154,.274),metal)
 for j in range(6):
  x=(j-2.5)*1.05
  g.tube((x,h,-.45),(x,h,.21),.36,ink,.48,n=12)
  g.tube((x,h,.18),(x,h,.3),.51,silver,.475,n=12)
  g.tube((x,h,.298),(x,h,.333),.428,led,n=12)
for x in [-3.,3.]:
 g.tube((x,21.9,-.47),(x,25.23,-.47),.089,metal)
 g.tube((x,25.24,-.47),(x,25.49,-.47),.143,red)
save('flood',[g])
g=Shape('score')
for x in [-6.,6.]:
 g.box((x,6.5,0),(.57,13.,.78),metal)
 g.box((x*.81,6.8,.0),(.34,13.4,.32),silver)
 for y in [7.2,8,8.8,9.6]:g.box((x,y,0.),(.8,.13,.96),gold)
g.box((0.,11.91,0),(15.9,6.1,.76),ink,.19)
g.box((0.,11.96,.45),(15.41,5.62,.193),'060f17',.074)
for y in [9.05,14.85]:g.box((0.,y,.52),(15.86,.149,.143),gold,.035)
for x in [-7.8,7.8]:g.box((x,11.95,.52),(.134,5.85,.164),silver)
for j in range(31):
 h=.19+abs(math.sin(j*.67)*math.cos(j*.36))*2.3
 for side in [-1,1]:
  g.box((side*(6.98-j*.061),11.91,.6),(.044,h,.092),mint)
save('scoreboard',[g])
g=Shape('timing')
g.box((0,.284,0),(.61,.568,.62),ink,.087)
for y in [.04,.534]:g.box((0,y,0),(.648,.046,.64),silver,.015)
g.tube((0,.547,0),(0,3.96,0),.123,silver,.064,n=8)
for y in [.76,1.28,1.8,2.32,2.84]:
 g.tube((0,y,0),(0,y+.21,0),.129,orange,n=8)
g.box((0,3.68,0),(.318,.88,.314),ink,.048)
for y in [3.33,3.748,4.04]:g.box((0,y,0),(.348,.157,.35),gold,.055)
save('timing',[g])
g=Shape('signal')
g.ball((0,0,0),(.44,.44,.44),'ff4823:3',n=18,rings=11)
for j in range(12):
 a=j*pi/6
 p=(.556*cos(a),.556*sin(a),0)
 g.box(p,(.154,.194,.19),metal,.033,(0,0,j*30))
 g.box(p,(.112,.116,.214),gold,.017,(0,0,j*30))
 if j%3==0:
  g.box((.699*cos(a),.699*sin(a),0),(.22,.08,.082),red,.016,(0,0,j*30))
for a in [0,90]:
 h=angles((0,a,0))
 for i in range(14):
  p=h@np.array([.475*cos(i*pi/7),.475*sin(i*pi/7),0])
  q=h@np.array([.475*cos((i+1)*pi/7),.475*sin((i+1)*pi/7),0])
  g.tube(p,q,.033,ink,n=6)
g.tube((0,0,.434),(0,0,.47),.157,'fff3bf:3',n=16)
save("interference",[g])
