"""Mesh data for spent rounds and the loose shell during a reload."""
from sculpt import *
brass='e1a638:1';glint='ffe195:1';red='be4028';copper='935317:1';void='321f16'
for name,r,d in [('hull',.0107,.064),('case',.0053,.022)]:
 g=Shape("shell")
 h=d*.5
 tone=red if name=='hull' else brass
 g.tube((0,-h,0),(0,h-.0009,0),r,tone,n=14)
 g.tube((0,-h,0),(0,-h+d*.27,0),r*1.024,brass,n=14)
 g.tube((0,-h,0),(0,-h+.0017,0),r*1.116,glint,n=14)
 g.tube((0,-h-.00014,0),(0,-h,0),r*.5,copper,n=12)
 g.tube((0,-h-.0002,0),(0,-h,0),r*.26,glint,n=8)
 g.tube((0,h-.00092,0),(0,h-.00083,0),r*.868,void,n=14)
 if name=='hull':
  for j in [-.011,.008,.011]:g.tube((0,j,0),(0,j+.0012,0),r*1.011,void,n=14)
 save(name,[g])
