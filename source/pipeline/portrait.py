"""Head accessories."""
from sculpt import *

def accessory(idx):
 f=idx in [0,4,5,6]
 g=Shape('trim')
 for s in (-1,1):
  if idx==0:
   g.ball((s*.076,-.028,-.011),.0024,'fff0c1:1')
   g.tube((s*.076,-.028,-.011),(s*.076,-.041,-.011),.0006,'d8a96a:1')
   g.ball((s*.076,-.041,-.011),(.0022,.0037,.0022),'f7e8d7')
  if idx==5:
   # Slender bronze hoops and a dark enamel amber drop.
   g.line([(.077*s,-.033+.009*cos(a),-.006+.007*sin(a)) for a in np.linspace(0,2*pi,19)],[.001]*19,'dfa257:1')
   g.ball((.077*s,-.048,-.006),(.0038,.009,.0038),'9d3e26:1')
  if idx==6:
   g.ball((.076*s,-.029,-.009),.004,'f6eee4:1')
  if idx in (1,4):
   points=[(s*(.032+.0257*cos(a)),.005+.0188*sin(a),-.097+.006*cos(a)) for a in np.linspace(0,2*pi,35)]
   g.line(points,[.00097]*len(points),'543d34:1' if idx==1 else 'a2835f:1')
   g.tube((s*.058,.006,-.091),(s*.074,.004,.014),.00143,'4f4142:1')
 if idx in (1,4):g.tube((-.007,.009,-.102),(.007,.009,-.102),.0011,'725e4d:1')
 if idx in (2,3,4):
  c=['','','e29e42','387073','34735e'][idx]
  g.ball((0,.083,.011),(.092,.079,.109),c+':4',n=36,rings=18)
  g.lathe([(.043,.089,.106),(.047,.093,.110),(.072,.094,.111),(.076,.091,.109)],tint(c,.95),(0,0,.009),n=48)
  if idx==2:g.ball((0,.151,.012),.022,c)
  if idx==4:g.ball((0,.055,-.097),(.092,.009,.064),c,n=26)
  g.box((0,.061,-.099),(.031,.016,.003),'e9d9b6',.001)
 return g
