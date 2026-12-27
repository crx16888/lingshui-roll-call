shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 tint;
void vertex(){
 vec3 q=VERTEX;
 float t=TIME;
 float bob=.067*sin(t*2.3)+.091*sin(t*.7);
 q.y+=.016*q.x*sin(t*1.67)+bob;
 q+=vec3(261.-mod(302.+t*1.28,522.),-1.65,-107.);
 VERTEX=q;
 tint=COLOR.rgb*vec3(1.162,.9815,.953)*(.615+.323*abs(NORMAL.y));
}
void fragment(){ALBEDO=OUTPUT_IS_SRGB?sqrt(tint):tint;}
