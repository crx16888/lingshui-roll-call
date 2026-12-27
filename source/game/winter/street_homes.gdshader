shader_type spatial;
render_mode cull_disabled,diffuse_lambert;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool night;
varying vec3 p;
varying vec3 normal;
void vertex() {
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal=NORMAL;
}
float dice(vec2 p0){
 vec3 q=fract(vec3(p0.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float slot(float x,float d) {
 return 1.-smoothstep(d,d+.008+min(fwidth(x),.06),abs(x));
}
void fragment(){
 vec2 id=floor(UV);vec2 a=fract(UV);
 float random=dice(id);
 float win=slot(a.x-.49,.288)*slot(a.y-.50,.321);
 float open=slot(a.x-.49,.315)*slot(a.y-.50,.35);
 float frame=max(slot(a.y-.64,.018),max(slot(a.x-.35,.016),slot(a.x-.69,.017)));
 float lit=step(night?.87:.68,random);
 vec4 patch=texture(grain,vec2(p.y,p.x+p.z)*.067)-.5;
 vec3 tile=vec3(.54,.49,.428)*(.85+(dice(vec2(floor(UV.x*.25),1.))*0.36)+.08*patch.b);
 tile=mix(tile,vec3(.345,.265,.224),step(.68,dice(vec2(floor(UV.x*.33),.23))));
 tile*=1.-slot(a.y-.058,.035)*.215;
 tile*=.83+smoothstep(.1,.49,a.y)*.24;
 tile=mix(tile,vec3(.42,.44,.436),open);
 vec3 room=vec3(.065,.111,.14)*(.7+.46*a.y+patch.r*.13);
 float curtain=.12+.4*smoothstep(.14,.33,abs(a.x-.57-random*.12));
 room+=vec3(.17,.12,.082)*curtain*lit;
 vec3 tint=mix(vec3(1.,.535,.23),vec3(1.,.785,.52),random);
 vec3 lamp=tint*(.42+.24*patch.r+.22*a.y-.28*curtain)*lit;
 float inner=win*(1.-frame);
 vec3 wall=mix(tile,room,inner);
 float snow=slot(a.y-.139,.024)*slot(a.x-.49,.344);
 wall=mix(wall,vec3(.84,.86,.90),snow);
 ALBEDO=wall*(.92+patch.g*.18);
 ROUGHNESS=.9-.48*inner;
 EMISSION=inner*(lamp+vec3(.015,.025,.036));
}
