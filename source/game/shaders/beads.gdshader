shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled;
uniform float brightness=0.;
varying float power;
varying float warm;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 float d=distance(CAMERA_POSITION_WORLD,p);
 power=brightness*(.25+.91*COLOR.r)*(1.-smoothstep(750.,1530.,d));
 warm=COLOR.g;
 vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz;
 float radius=clamp(1.18+.008*d,1.42,12.);
 v.xy+=VERTEX.xy*radius*(.52+.62*COLOR.r);
 v.z+=.22;
 POSITION=PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
 vec2 d=UV-.5;
 float rr=dot(d,d)*4.;
 float flare=1./(1.+rr*24.)*(1.-smoothstep(.25,.99,rr));
 float star=pow(1.-smoothstep(.0,.029,abs(d.y)),2.)*(1.-smoothstep(.0,.455,abs(d.x)));
 float lamp=(.71*flare+4.71*exp(-165.*rr)+.083*star);
 ALBEDO=mix(vec3(.56,.755,1.),vec3(1.,.552,.22),warm);
 ALPHA=lamp*power;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
