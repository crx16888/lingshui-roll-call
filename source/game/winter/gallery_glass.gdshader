shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec3 normal_w;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal_w=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 v=normalize(CAMERA_POSITION_WORLD-p);
 float f=pow(1.-abs(dot(normal_w,v)),3.);
 vec3 q=reflect(-v,normal_w);
 vec3 colour=mix(vec3(.257,.293,.363),vec3(.756,.415,.215),smoothstep(.1,.76,abs(q.z)));
 float sea=smoothstep(-.11,.021,q.y);
 float streaks=texture(grain,(q.xz+q.y)*.065).a;
 colour=mix(colour*vec3(.41,.55,.76),colour*(streaks*.627+.73),sea);
 float beam=pow(max(.0,dot(q,normalize(vec3(.531,.151,-1.)))),333.);
 colour+=beam*vec3(2.65,.96,.437);
 ALBEDO=OUTPUT_IS_SRGB?sqrt(colour):colour;
 ALPHA=.135+.328*f+.237*beam;
}
