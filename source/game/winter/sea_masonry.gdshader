shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
uniform sampler2D grain: repeat_enable,filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec3 j=abs(fract(pos*vec3(.83,1.26,.56))-.5)/max(vec3(.001),fwidth(pos));
 float grid=smoothstep(.0,.611,min(j.x,j.y));
 float c=texture(grain,pos.xy*.068).g;
 ALBEDO=(OUTPUT_IS_SRGB?sqrt(COLOR.rgb):COLOR.rgb)*(.62+.2*c+.24*grid);
 ROUGHNESS=.74;
}
