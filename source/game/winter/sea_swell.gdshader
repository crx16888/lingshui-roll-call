shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec3 wp;
varying vec2 slope;
varying float crest;
const vec3 orb=vec3(.531,.151,-1.);
const vec2 wind=vec2(.21,.95);

void vertex(){
 // Exponential spacing spends the most vertices on the first metres of water.
 vec2 grid=VERTEX.xz;
 float dist=(exp(((1.-grid.y)*.5)*7.25)-1.)*1.68;
 float x=grid.x*(1.+grid.x*grid.x*2.3)*(54.+dist*.74);
 vec2 p=vec2(x,.02-dist);
 float t=TIME;
 vec4 phase=vec4(dot(p,vec2(.23,1.05)),dot(p,vec2(-1.41,2.12)),dot(p,vec2(.78,.47)),dot(p,vec2(-.094,.43)))-t*vec4(2.43,3.67,1.837,1.5);
 vec4 w=sin(phase);
 vec4 d=cos(phase);
 float fade=1.-smoothstep(53.,247.,dist);
 float y=dot(w,vec4(.078,.032,.026,.097));
 VERTEX=vec3(x-.035*d.y*fade,-1.65+y*fade,p.y-.088*d.x*fade);
 wp=VERTEX;
 slope=vec2(dot(d,vec4(.018,-.045,.020,-.009)),dot(d,vec4(.081,.068,.012,.042)))*fade;
 crest=w.x*.54+w.y*.33+w.w*.13;
}

float width_mask(float x,float w,float sigma){
 return 1.-smoothstep(w,w+sigma,abs(x));
}
float coastline(vec2 p){
 float d=-p.y;
 float shoal=min(length((p-vec2(-14.1,-2.6))*vec2(.61,.88))-1.42,length((p-vec2(9.5,-5.7))*vec2(.62,.86))-1.78);
 shoal=min(shoal,length((p-vec2(21.1,-3.35))*vec2(.68,.82))-1.78);
 shoal=min(shoal,length((p-vec2(-2.83,-1.32))*vec2(.78,1.08))-.86);
 return min(d-1.2,shoal);
}
void fragment(){
 vec2 p=wp.xz;
 vec3 V=normalize(CAMERA_POSITION_WORLD-wp);
 float t=TIME;
 float dist=distance(wp,CAMERA_POSITION_WORLD);
 float far=1./(1.+.016*dist);
 float lod=1.97*smoothstep(1.,44.,dist)+1.98*smoothstep(44.,250.,dist);
 vec4 a=textureLod(grain,(p-t*wind)*vec2(.021,.052),lod*.89);
 vec4 b=textureLod(grain,(p+vec2(-.512,.25)*t)*vec2(.061,.162)+.023*a.ra,lod+.44);
 vec4 d=textureLod(grain,(p.yx-t*vec2(.21,-.075))*vec2(.34,.116)+.055*b.rg,lod+1.36);
 vec4 e=textureLod(grain,p*vec2(.0023,.0099)-vec2(.005,.011)*t,lod*.48);
 vec2 n=slope*vec2(.51,.36)+(a.ag-.5)*vec2(.124,.133)+(b.ga-.5)*vec2(.128,.117)+(d.rg-.5)*vec2(.055,.099);
 n*=.41+.58*far;
 n+=(e.ga-.5)*.067;
 vec3 N=normalize(vec3(-n.x,1.,-n.y));
 vec3 R=reflect(-V,N);
 vec3 sun=normalize(orb);
 float cosang=clamp(dot(-V,sun),.001,.999);
 float fres=pow(clamp(1.-dot(N,V),.0,1.),3.6);
 float f=clamp(R.y*.8+.1,.0,1.);
 float warm=pow(cosang,9.);
 float streak=pow(cosang,55.);
 vec3 blue=mix(vec3(.012,.103,.131),vec3(.019,.057,.094),smoothstep(.05,.52,f));
 vec3 peach=mix(vec3(.98,.417,.191),vec3(.124,.166,.269),smoothstep(.062,.527,f));
 vec3 east=mix(vec3(.233,.269,.38),vec3(.047,.103,.191),smoothstep(.0,.411,f));
 vec3 sky=mix(east,peach,.088+.912*warm);
 sky+=vec3(.5,.249,.07)*streak*(1.-smoothstep(.06,.347,f));
 vec3 colour=mix(blue,sky,.116+fres*.86);
 colour+=vec3(.018,.05,.051)*(e.r*.73+crest*.24)*(1.-fres);
 // The broken, perspective-correct reflection of the bridge meets the feet
 // of the piers. Light strips stretch across each moving wave face.
 float ray=max(.04,-R.z);
 vec2 section=wp.xy+R.xy*(645.+wp.z)/ray;
 float x=abs(section.x);
 float h=section.y;
 float band=width_mask(h-33.35,6.56,4.3);
 float tower=width_mask(x-230.,7.8,5.9)*step(h,114.);
 float pier=width_mask(mod(x-410.+22.5,45.)-22.5,3.,1.3)*step(409.,x)*step(h,30.);
 float anchorage=width_mask(x-410.,12.,1.6)*step(h,47.);
 float bridge=max(max(tower,pier),max(band,anchorage))*step(.01,R.z*-.998)*step(-2.,h)*step(-645.,wp.z);
 colour=mix(colour,vec3(.036,.054,.089),bridge*.62);
 colour+=vec3(.95,.381,.14)*bridge*width_mask(h-40.,1.2,3.6)*.61;
 colour+=vec3(.058,.194,.237)*bridge*width_mask(h-26.,1.3,3.4);
 // Sun glitter, from broad bronze ripples to pinpoints of light.
 float glint=max(.0,dot(R,sun));
 float disk=pow(glint,3700.);
 float gold=pow(glint,338.)*.65+disk*7.;
 gold*=1.-.947*bridge;
 colour+=vec3(1.4,.727,.279)*gold;
 colour+=vec3(.39,.159,.061)*pow(max(0.,dot(normalize(-V.xz),normalize(orb.xz))),106.)*far*(1.29+2.*n.y);
 float glitter=gold*1.28+fres;
 colour+=vec3(.11,.132,.139)*glitter*smoothstep(.41,.76,b.g)*smoothstep(.3,.9,d.a);
 // Catch water between stones, with moving tongues of foam. Turquoise
 // undertow is a little brighter than the open water.
 float shore=coastline(p)+.86*(a.r-.41)+.57*(e.a-.46);
 float rim=sin(4.81*shore+t*2.11+b.a*3.);
 float shore_hot=1.-smoothstep(-.32,1.48,shore+.37*rim);
 float breaking=shore_hot*.71+smoothstep(.74,.96,crest+.14*(a.r-.45))*.32;
 float bubbles=smoothstep(.49,.76,breaking+.49*b.g+.32*d.a+.216*a.a-.531);
 colour+=vec3(.0,.116,.088)*shore_hot;
 colour=mix(colour,vec3(.566,.65,.693)*(.69+.29*e.r+.27*b.a),bubbles);
 // Wake and broken reflection beneath the small harbour ferry.
 vec2 track=p-vec2(261.-mod(302.+t*1.28,522.),-107.);
 float shade=width_mask(track.x+2.32*(d.r-.5),5.1,2.37)*width_mask(track.y-4.,3.,5.8);
 float wake=width_mask(abs(track.y)-track.x*.275+.85*(b.r-.4),.6,1.13)*smoothstep(2.,7.,track.x)*(1.-smoothstep(8.,31.,track.x));
 colour*=1.-shade*.63;
 colour+=vec3(.41,.361,.311)*wake*.84;
 colour=mix(colour,vec3(.788,.439,.368),smoothstep(85.,1830.,dist)*.35);
 ALBEDO=OUTPUT_IS_SRGB?sqrt(clamp(colour,vec3(.0),vec3(1.))):colour;
}
