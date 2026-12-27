shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;

uniform mat3 drape;
uniform float sway=0.;
uniform float air=0.;
uniform float web_fill=0.;

varying vec3 hair_axis;
varying vec3 pigment;
varying vec2 comb;
varying float contrast;

// The first two bytes store the longitudinal, not surface, direction.
// +Y is up in the portrait rig. The codec favours downward-pointing fibres.
vec3 decode_axis(vec2 enc) {
 vec2 v=enc*2.-1.;
 float h=abs(v.x)+abs(v.y)-1.;
 if(h>0.) v=(1.-abs(v.yx))*sign(v);
 return normalize(vec3(v.x,h,v.y));
}

void vertex(){
 float cell=round(CUSTOM0.a*255.);
 float cut=floor(cell/64.);
 bool groomed=cut>.5;
 vec3 axis=vec3(.0,-1.,.0);
 float tone=.95;
 vec3 p=VERTEX;
 if(groomed){
  axis=decode_axis(CUSTOM0.rg);
  tone=.32+mod(cell,64.)/37.;
  pigment=cut<1.5?vec3(.078,.072,.092):(cut<2.5?vec3(.196,.118,.098):vec3(.284,.182,.132));
  comb=vec2(CUSTOM0.b,VERTEX.y);
 }else{
  pigment=CUSTOM0.rgb;
  comb=vec2(VERTEX.x*4.,VERTEX.y);
 }
 contrast=tone;
 // The scalp follows the skull. Weight increases below the ears, and
 // completely removes neck rotation before the coat can catch the lengths.
 float weight=smoothstep(.016,.119,-p.y);
 if(cut>2.5)weight*=.28;
 vec3 hung=drape*p;
 vec3 rest=mix(p,hung,weight);
 // A linear blend of two rotations would collapse the neck silhouette.
 float r=max(length(rest),.0001);
 rest*=mix(1.,length(p)/r,weight*(1.-weight)*2.);
 axis=mix(axis,drape*axis,weight);
 NORMAL=normalize(mix(NORMAL,drape*NORMAL,weight));
 float drop=max(0.,-rest.y-.031);
 float tail=smoothstep(.0,.394,drop);
 float lag=cut*2.7+TIME*2.15-drop*8.+rest.x*5.8+rest.z*1.3;
 float wind=clamp(air,0.,1.45);
 float drift=sin(lag)*.0042+sway*.92+wind*(.014*sin(lag*1.24)+.007*sin(.57*lag+2.));
 // Nearby strands receive coherent impulses. The same field is used on
 // both sides of the separation behind the ear to keep the seam closed.
 float flutter=sin(3.76*TIME-rest.x*43.+rest.z*25.-drop*15.)*(.0014+.0036*wind);
 float flow=tail*(drift+flutter);
 rest.x+=flow;
 rest.z+=tail*(.0028+.0038*wind)*sin(lag*1.16+rest.x*17.);
 rest.y+=flow*flow*1.38;
 if(cut>2.5){
  float flick=smoothstep(.041,.121,-rest.y);
  rest.x+=flick*(drift*.16+flutter*.55);
  rest.z+=flick*.0019*sin(lag*1.4);
 }
 VERTEX=rest;
 hair_axis=normalize((MODELVIEW_MATRIX*vec4(axis,0.)).xyz);
}

void fragment(){
 vec3 dir=normalize(hair_axis);
 vec3 n=normalize(NORMAL);
 if(dot(n,VIEW)<.0)n=-n;
 float across=comb.x;
 float freq=fwidth(across);
 // The thread bands ride on the strand's transverse parameter; fine
 // bands disappear before subpixel frequencies can produce crawl.
 float weave=.98+(.105*sin(across*447.)+.068*sin(across*767.))*(1.-smoothstep(.0017,.0054,freq));
 weave+=(.174*sin(across*1490.)+.093*sin(across*2243.))*(1.-smoothstep(.00045,.0018,freq));
 float hue=sin(across*69.)*.5+.5;
 float tone=contrast*weave;
 vec3 core=pow(max(pigment*tone,vec3(.001)),vec3(2.11));
 // A wide, warm primary reflection and a dimmer displaced secondary
 // lobe follow the brush direction rather than each strand's tube normal.
 vec3 key=normalize(vec3(-.41,.69,.62));
 vec3 h=normalize(VIEW+key);
 float off=dot(dir,h)+.014*sin(216.*across);
 float c=clamp(dot(n,key)*.58+.42,.025,1.);
 float main_lobe=off+.077+.034*hue;
 float back_lobe=off-.174;
 float gleam=exp(-main_lobe*36.*main_lobe)+.40*exp(-back_lobe*35.*back_lobe);
 float rim=pow(1.-abs(clamp(dot(n,VIEW),-1.,1.)),2.55);
 vec3 reflection=vec3(.024,.0225,.022)*gleam*c+vec3(.009,.009,.013)*rim;
 ALBEDO=core*.77;
 EMISSION=core*.46+reflection*tone*tone;
 ROUGHNESS=.82;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(.0)),vec3(.62-.05*web_fill))*(.66+.15*web_fill);
#endif
}
