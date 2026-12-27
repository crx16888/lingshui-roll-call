shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec3 w;
varying vec3 n;
void vertex(){
 w=VERTEX; n=NORMAL;
}
void fragment(){
 vec2 uv=w.xz+w.y*vec2(-.45,1.77);
 vec4 mottled=texture(grain,uv*.0716);
 vec4 basalt=texture(grain,uv*vec2(.302,.862)+.0317*mottled.rg);
 float vein=abs(fract(mottled.r*3.9+mottled.a+uv.y*.8)-.5);
 float band=(1.-smoothstep(.0,.029,vein))*mottled.g;
 float wet=1.-smoothstep(-1.69,-.85,w.y+.16*basalt.a);
 float light=.53+mottled.a*.34+.26*basalt.r+.347*basalt.g+.67*band;
 float lichen=smoothstep(.53,.798,mottled.r*.58+basalt.g*.42);
 vec3 stone=COLOR.rgb*light;
 stone=mix(stone,vec3(.215,.157,.049),lichen*max(.0,n.y));
 ALBEDO=(OUTPUT_IS_SRGB?sqrt(stone):stone)*(1.0-.58*wet)*(.69+.31*smoothstep(-1.56,-.46,w.y));
 ROUGHNESS=.84-.556*wet;
 SPECULAR=.26+.11*wet;
}
