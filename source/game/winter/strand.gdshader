shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform mat3 drape;
uniform float sway=0.;
uniform float air=0.;
uniform vec2 arm_lift=vec2(.0);
uniform float web_fill=0.;

varying vec3 fibre;
varying vec3 pigment;
varying vec2 comb;
varying float contrast;
varying float sheen;
varying vec2 lobes;
varying vec3 root_light;

// Tangent in a downward-oriented octahedral frame. Each guide owns its
// transverse coordinate so the grain follows the curl through a head turn.
vec3 decode_axis(vec2 enc){
 vec2 v=enc*2.-1.;
 float h=abs(v.x)+abs(v.y)-1.;
 if(h>0.)v=(1.-abs(v.yx))*sign(v);
 return normalize(vec3(v.x,h,v.y));
}

void vertex(){
 float cell=round(CUSTOM0.a*255.);
 float cut=floor(cell/64.);
 vec3 axis=vec3(.0,-1.,.0);
 vec3 p=VERTEX;
 root_light=vec3(.0);
 if(cut>.5){
  axis=decode_axis(CUSTOM0.rg);
  float tone=mod(cell,64.);
  contrast=.32+tone/37.;
  float sparse=max(.0,(tone-51.)/12.);
  if(sparse>.0)contrast=.93;
  float deep=cut<1.5?1.:(cut<2.5?.82:0.);
  float crown=smoothstep(.055,.128,p.y)*(1.-smoothstep(.04,.106,p.z));
  float part_x=(cut<1.5?.0027:(cut<2.5?.014:.0178))*(1.-smoothstep(-.071,.074,p.z)*.81);
  float centre=1.-smoothstep(.0025,.0145,abs(p.x-part_x));
  root_light=vec3(deep,crown*centre,sparse);
  pigment=cut<1.5?vec3(.137,.126,.13):(cut<2.5?vec3(.133,.113,.115):vec3(.269,.19,.154));
  // Ends are less dense and catch a little more warm light.
  pigment*=mix(vec3(.97),vec3(1.102,1.048,1.012),smoothstep(.085,.42,-p.y));
  comb=vec2(CUSTOM0.b,VERTEX.y);
 }else{
  contrast=.95;
  pigment=CUSTOM0.rgb;
  comb=vec2(VERTEX.x*4.,VERTEX.y);
 }
 // Hold the roots on the skull. The rest pose gradually takes over above
 // the shoulder seam, keeping the falls against the coat on a head turn.
 float weight=smoothstep(.016,.124,-p.y);
 if(cut>2.5)weight*=.33;
 vec3 hung=drape*p;
 vec3 rest=mix(p,hung,weight);
 float r=max(length(rest),.0001);
 rest*=mix(1.,length(p)/r,weight*(1.-weight)*2.4);
 axis=mix(axis,drape*axis,weight);
 NORMAL=normalize(mix(NORMAL,drape*NORMAL,weight));
 float drop=max(0.,-rest.y-.031);
 float tail=smoothstep(.0,.402,drop);
 float wind=clamp(air,0.,1.45);
 float lag=cut*2.7+TIME*2.12-drop*9.2+rest.x*5.8+rest.z*1.3;
 float drift=.0038*sin(lag)+sway*.84+wind*(.012*sin(lag*1.24)+.006*sin(.57*lag+2.));
 float flutter=sin(3.76*TIME-rest.x*39.+rest.z*25.-drop*15.)*(.0012+.003*wind);
 float flow=tail*(drift+flutter);
 // Contract the fall on the raised-arm side. The opposite fall and rear
 // curtain remain free. A shallow forward roll clears the jacket lapel.
 float lift=mix(arm_lift.x,arm_lift.y,smoothstep(-.018,.018,rest.x));
 float front=1.-smoothstep(-.085,-.012,rest.z);
 float brush=clamp(lift,0.,1.)*front*smoothstep(.078,.211,-rest.y);
 float edge=smoothstep(.043,.133,abs(rest.x));
 float avoid=-sign(rest.x)*brush*edge*.024;
 rest.x+=flow*(1.-brush*.63)+avoid;
 rest.z+=tail*(.0028+.0038*wind)*sin(lag*1.16+rest.x*17.)-.011*brush;
 rest.y+=flow*flow*1.38+.007*brush;
 axis.x+=flow*4.1+avoid*3.4;
 if(cut>2.5){
  float flick=smoothstep(.041,.121,-rest.y);
  rest.x+=flick*(drift*.16+flutter*.55);
  rest.z+=flick*.0019*sin(lag*1.4);
 }
 VERTEX=rest;
 fibre=normalize((MODELVIEW_MATRIX*vec4(axis,0.)).xyz);
}

// A filtered sum of bands gives each bundle its own grain without generating
// crawling one-pixel highlights when the camera pulls out.
void fragment(){
 NORMAL=dot(NORMAL,VIEW)<0.?-NORMAL:NORMAL;
 float u=comb.x;
 float px=fwidth(u);
 float fine=1.-smoothstep(.001,.00295,px);
 float coarse=1.-smoothstep(.003,.0068,px);
 float bands=.08*sin(u*261.)+.065*sin(u*463.3);
 float grain=.126*sin(u*918.1)+.098*sin(u*1407.);
 float weave=1.+coarse*bands+fine*grain;
 float seed=.5+.5*sin(u*56.+comb.y*2.6);
 float black=root_light.x;
 float night=1.-step(.05,abs(black-.82));
 float part=root_light.y;
 float sparse=root_light.z;
 // A large number of fine fibres overlap beneath the ear. Their
 // specular lobe widens as neighbouring strands fan over the shoulder.
 float bend=1.-smoothstep(.026,.122,abs(comb.y+.069));
 float tone=(.19+.81*contrast)*mix(weave,1.,bend*.21);
 tone=mix(tone,1.+.71*(tone-1.),night);
 vec3 core=pow(max(pigment*tone,vec3(.001)),vec3(2.12));
 // Two lobes follow the cortex. Fine strands shift the reflection angles.
 lobes=vec2(.057+.053*seed,-.133-.045*seed)+fine*grain*.12;
 sheen=clamp(.19+.8*tone*tone,.51,1.71)*mix(.91,1.02,smoothstep(.14,.24,pigment.r));
 sheen*=(1.-.81*part)*(1.-sparse)*(1.-.12*bend);
 // A broad lobe follows each lock. Narrower highlights break into
 // fine strokes only when the projected width supports them.
 lobes+=night*(.036*sin(u*44.+comb.y*11.)+.015*seed+fine*grain*.18);
 sheen*=1.-night*(.26-.12*seed);
 float rim=pow(1.-abs(clamp(dot(NORMAL,VIEW),-1.,1.)),2.65);
 // Fine, loosely packed roots pick up light reflected by the forehead.
 // Modulate the tiny hairs locally without enabling alpha sorting.
 vec3 through=mix(vec3(.17,.093,.063),vec3(.096,.065,.056),black)*sparse*(.83+.17*weave);
 through+=night*sparse*vec3(.079,.033,.024);
 core+=through;
 ALBEDO=core*mix(.8,.51,night);
 EMISSION=core*(.363+.277*black)+vec3(.008,.007,.008)*rim*sheen;
 // The broad warm sky reflection follows the tangent as the head turns.
 vec3 sky=normalize(VIEW+normalize(vec3(.89,.51,.28)));
 float stripe=(dot(normalize(fibre),sky)+lobes.x*.85)*(1.-.183*bend);
 float shine=(.51*exp(-48.*stripe*stripe)+.49*exp(-14.*stripe*stripe))*sheen;
 vec3 sun=mix(vec3(.129,.081,.047),vec3(.058,.050,.050),black);
 sun=mix(sun,vec3(.070,.064,.069),night);
 // Low sun grazes the free edges. Let the nape stay in shade.
 float west=smoothstep(.04,.75,-NORMAL.x+.23*NORMAL.y);
 float scatter=pow(1.-clamp(dot(NORMAL,VIEW),.0,1.),1.57);
 EMISSION+=night*scatter*vec3(.113,.058,.028)*sheen*west;
 EMISSION+=sun*shine*smoothstep(.022,.72,dot(NORMAL,sky));
 vec3 fill=normalize(VIEW+normalize(vec3(-.76,.84,.21)));
 float spread=dot(normalize(fibre),fill)-.048;
 EMISSION+=vec3(.019,.017,.02)*exp(-13.*spread*spread)*sheen*smoothstep(.05,.8,dot(NORMAL,fill));
 ROUGHNESS=.69;
 SPECULAR=.0;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(.0)),vec3(.553-.027*web_fill))*(.822+.07*web_fill);
 // The sunset in the compatibility renderer has a stronger red bias.
 EMISSION+=web_fill*vec3(.007,.022,.036)*smoothstep(.04,.24,pigment.r);
 EMISSION+=web_fill*black*vec3(.004,.012,.022);
#endif
}

// A Kajiya-Kay strand model with a narrower surface lobe and a second,
// pigmented transmission lobe. Use the actual light and its attenuation.
void light(){
 vec3 t=normalize(fibre);
 vec3 n=dot(NORMAL,VIEW)<0.?-NORMAL:NORMAL;
 vec3 h=normalize(VIEW+LIGHT);
 float nv=clamp(dot(n,VIEW),.0,1.);
 float nl=dot(LIGHT,n);
 float lt=dot(LIGHT,t);
 float sin_t=sqrt(max(0.,1.-lt*lt));
 vec2 x=dot(t,h)+lobes*dot(n,h);
 float breadth=1.-.383*(1.-smoothstep(.032,.137,abs(comb.y+.065)));
 vec2 glint=exp(-x*x*vec2(58.,23.)*breadth);
 vec3 tint=mix(vec3(.77,.75,.82),vec3(1.,.645,.435),smoothstep(.095,.23,pigment.r));
 float night=1.-step(.05,abs(root_light.x-.82));
 float diffuse=max(nl,0.)*.73+.195*sin_t;
 vec3 radial=mix(vec3(.88),tint,.48)*glint.x+tint*glint.y*.52;
 vec3 reflected=radial*(.095*sheen*clamp(.28+.74*nl,.0,1.)*(.73+.27*nv));
 reflected+=tint*pow(1.-nv,3.)*max(-nl,.0)*.026*sheen;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 reflected=pow(max(reflected,vec3(.0)),vec3(.69))*.515;
#endif
 reflected*=1.-.46*night;
 DIFFUSE_LIGHT+=LIGHT_COLOR*ATTENUATION*diffuse*.31831;
 SPECULAR_LIGHT+=LIGHT_COLOR*ATTENUATION*reflected*.31831;
}
