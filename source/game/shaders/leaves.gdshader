shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap;
uniform sampler2D sprig: repeat_disable,filter_linear_mipmap;
varying vec4 verts;
void vertex(){
 verts=CUSTOM0;
 float amp=clamp(VERTEX.y*.011,.001,.097);
 VERTEX.x+=sin(TIME*1.7+VERTEX.x*.47+VERTEX.z*.41+VERTEX.y*.23)*amp;
 VERTEX.z+=cos(TIME*1.36+VERTEX.z*.164+VERTEX.x*.38)*amp*.61;
}
void fragment(){
 float tex=texture(sprig,UV).r;
 if(tex<.244)discard;
 ALBEDO=verts.rgb*verts.rgb*(.49+.68*tex);
 ROUGHNESS=.96;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
