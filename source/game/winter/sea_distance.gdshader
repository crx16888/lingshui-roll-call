shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 vec4 field=texture(grain,w.xz*.0026+vec2(w.y*.00075,w.y*.00154));
 float warm=clamp(dot(normalize(w),normalize(vec3(.531,.151,-1.))),.0,1.);
 vec3 light=mix(vec3(.415,.313,.36),vec3(.813,.418,.251),pow(warm,6.));
 float gap=.82+.35*field.a+.18*field.g;
 vec3 rock=COLOR.rgb*gap;
 vec3 final_color=mix(rock,light,clamp(length(w.xz)*.000322-.123+.166*(1.-smoothstep(.0,86.,w.y)),.024,.825));
 ALBEDO=OUTPUT_IS_SRGB?sqrt(final_color):final_color;
}
