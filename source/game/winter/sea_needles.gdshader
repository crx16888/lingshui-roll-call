shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain:filter_linear,repeat_enable;
varying vec3 p;
void vertex(){
 p=VERTEX;
 VERTEX.x+=smoothstep(1.,9.,p.y)*sin(TIME*2.27+p.z+p.x*.31)*.077;
}
void fragment(){
 vec3 uv=p.xyz*.044;
 vec4 fuzz=texture(grain,vec2(uv.x+uv.z,uv.y)*vec2(1.,3.));
 vec3 col=COLOR.rgb*(.62+fuzz.g*.781+fuzz.b*.29);
 ALBEDO=OUTPUT_IS_SRGB?sqrt(col):col;
 ROUGHNESS=.92;
}
