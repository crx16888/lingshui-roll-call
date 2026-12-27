// A local ripple starts with a small bright rim. It dissipates before reaching
// the edge of its cell, avoiding discontinuities between independently timed drops.
vec3 rain_ring(vec2 xz, float range, float t){
 vec2 coord=xz*2.05;
 vec2 grid=floor(coord);
 vec3 h=fract(vec3(grid.xyx)*vec3(.1031,.11369,.13787));
 h+=dot(h,h.yxz+19.19);
 vec3 v=fract((h.xxy+h.yzz)*h.zyx);
 vec2 p=fract(coord)-(.31+.38*v.xy);
 float radius=length(p);
 float age=fract(t*(.61+v.y*.77)+v.x);
 float f=radius-age*.252;
 float rip=(1.-smoothstep(.0,.061,abs(f)))*sin(113.*f);
 float w=smoothstep(.0,.06,age)*(1.-age)*step(.47,v.z)*(1.-smoothstep(4.,14.,range));
 return vec3(p/max(.002,radius)*rip,abs(rip))*w;
}
