shader_type spatial;
render_mode diffuse_lambert;
uniform sampler2D grain: repeat_enable,filter_linear_mipmap;
varying vec3 w;
void vertex(){w=VERTEX;}
float toss(vec2 p){
 vec3 a=fract(p.xyx*vec3(.133,.171,.102));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.z)*a.y);
}
void fragment(){
 vec2 slot=fract(UV)-.5;
 float index=toss(floor(UV));
 float f=1.-smoothstep(.286,.373+min(.11,fwidth(UV.x)*.3),abs(slot.x));
 float g=1.-smoothstep(.305,.33+min(.16,fwidth(UV.y)*.22),abs(slot.y));
 float win=f*g;
 vec4 noise=texture(grain,vec2(w.x+w.z,w.y)*.00127);
 vec3 sky=mix(vec3(.295,.241,.31),vec3(.61,.399,.302),noise.r);
 ALBEDO=mix(COLOR.rgb*.53,sky*(.158+.15*noise.a+.049*index),win);
 EMISSION=win*step(.889,index)*mix(vec3(1.018,.412,.173),vec3(.967,.739,.517),noise.g)*.466;
 ROUGHNESS=.6;
}
