shader_type canvas_item;
render_mode unshaded;
uniform float pain=0.;
uniform float healing=0.;
uniform float storm=1.;
uniform float menu=0.;
uniform float veil=0.;
uniform float fl=0.;
uniform float critical=0.;
uniform float seed=0.;
float rnd(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float rain(vec2 p,float speed,float seed2){
 vec2 u=vec2(p.x*147.+p.y*12.,p.y*4.7-speed*TIME);
 vec2 cell=floor(u);
 float k=rnd(cell+seed2);
 vec2 f=fract(u)-.5;
 return (1.-smoothstep(.0,.079,abs(f.x+.35-k*.7)))*(1.-smoothstep(.0,.194,abs(f.y+.24-k*.48)))*smoothstep(.86,.99,k);
}
void fragment(){
 vec2 center=UV-.5;
 float corner=smoothstep(.205,.754,length(center*vec2(.92,1.13)));
 float band=menu*(1.-smoothstep(.06,.71,UV.x));
 float grain=rnd(FRAGCOORD.xy+floor(TIME*24.));
 float drop=storm*(rain(UV,3.41,24.7)+rain(UV*1.28,5.2,49.1))*.124;
 float edge=.46*corner;
 float alpha=clamp(edge+band*.76+veil+.045*grain,0.,.954);
 vec3 color=vec3(.011,.049,.071);
 float health=corner*min(.95,pain*.86+critical*(.34+.087*sin(TIME*6.)));
 color=mix(color,vec3(.604,.041,.011),health);
 color+=healing*corner*vec3(.023,.45,.31);
 color+=vec3(.42,.63,.81)*drop*2.7;
 color+=vec3(.28,.38,.51)*fl;
 COLOR=vec4(color,clamp(alpha+health*.63+drop+.14*fl+healing*.3*corner,0.,1.));
}
