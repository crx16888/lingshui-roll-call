shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float clock=0.;
uniform float gust=.0;
uniform float evening=.0;
varying vec3 shade;
varying vec2 edge;
void vertex(){
 float slot=INSTANCE_CUSTOM.r;
 float drop=fract(INSTANCE_CUSTOM.g+clock*(.092+slot*.13));
 float grounded=INSTANCE_CUSTOM.a;
 float whirl=clock*(.85+slot*1.58)+INSTANCE_CUSTOM.b*6.283;
 float spin=whirl*2.63+17.*drop;
 vec3 dir=vec3(cos(whirl),0.,sin(whirl));
 vec3 pos=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
 float amount=gust*(.78+.3*sin(whirl));
 float live=grounded+(1.-grounded)*amount*step(.46,slot);
 float raised=(1.-grounded)*amount*(.096+.52*slot)*max(0.,sin(whirl));
 float fall=drop*drop*(3.-2.*drop);
 vec3 disp=(dir*(.3+.7*amount)+vec3(1.,0.,.39)*amount*2.21)*live;
 disp.y=(1.-fall)*(6.7+2.41*slot)*grounded+raised+.036;
 disp.x+=sin(whirl*2.3)*.52*grounded;
 float scale=mix(1.,smoothstep(.0,.07,drop)*(1.-smoothstep(.954,1.,drop))*(.36+.81*gust),grounded);
 float ang=live*spin+slot*49.;
 vec3 p=VERTEX;
 float tilt=sin(spin*.75)*1.46*live;
 p.yz=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)))*p.yz;
 p.xz=mat2(vec2(cos(ang),sin(ang)),vec2(-sin(ang),cos(ang)))*p.xz;
 p*=scale*mix(.69,1.27,slot);
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(pos+disp+p,1.);
 shade=mix(vec3(.538,.139,.023),vec3(1.33,.774,.096),INSTANCE_CUSTOM.b);
 shade*=.64+.36*abs(cos(tilt));
 shade*=mix(vec3(1.),vec3(.297,.233,.16),evening);
 edge=UV;
}
void fragment(){
 float rib=smoothstep(.74,.898,abs(sin(edge.x*29.7)));
 ALBEDO=shade*(.65+.22*edge.y+.16*rib);

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
