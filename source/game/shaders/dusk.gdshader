shader_type sky;
uniform sampler2D pattern : repeat_enable, filter_linear_mipmap;
uniform float flash=0.0;
uniform float daytime=0.0;
uniform float air=0.;
uniform vec2 twilight=vec2(0.);
uniform float stadium=0.;
uniform float bridge=0.;
void sky(){
 vec3 d=EYEDIR;
 float alt=max(d.y,0.001);
 vec3 sun=normalize(mix(vec3(-.76,.105,-.51),vec3(-.176,.131,-.97),bridge));
 float facing=max(dot(sun,d),0.);
 float warmth=pow(facing,7.);
 float y=pow(alt,.54);
 vec3 zen=mix(vec3(.021,.048,.099),vec3(.115,.36,.73),daytime);
 vec3 horizon=mix(vec3(.405,.516,.58),vec3(.58,.79,1.),daytime);
 vec3 amber=mix(vec3(1.15,.486,.254),vec3(.65,.81,.85),daytime);
 vec3 skycolor=mix(mix(horizon,amber,warmth),zen,smoothstep(.0,.89,y));
 vec2 p=d.xz/(alt+.055)*vec2(.064,.053);
 vec4 c=texture(pattern,p);
 float formation=smoothstep(.25,.72,c.r*.77+c.g*.17+texture(pattern,p*3.69).a*.13);
 float cloud=smoothstep(.012,.22,alt)*formation;
 vec3 shade=mix(vec3(.042,.075,.111),vec3(.29,.38,.53),daytime)+(.11+.135*daytime)*c.g;
 shade+=pow(facing,8.)*vec3(.57,.26,.15)*(.24+.8*(1.-formation));
 vec3 color=mix(skycolor,shade,.89*cloud);
 color+=vec3(1.,.58,.25)*(.61*pow(facing,46.)+8.*pow(facing,2210.))*(1.-cloud*.89);
 color+=vec3(.36,.53,.85)*flash*(.4+formation);
 color*=mix(vec3(.29,.43,.55),vec3(1.),daytime);
 if (bridge>.5 && daytime<.5){
  vec3 glow=mix(vec3(.83,.4,.21),vec3(.157,.241,.339),smoothstep(.02,.56,alt));
  glow+=vec3(.76,.39,.117)*pow(facing,9.)+vec3(4.3,2.36,1.37)*smoothstep(.9994,.9996,facing);
  color=mix(glow,glow*vec3(.51,.48,.57)+vec3(.036,.089,.17),cloud*.81);
 }
 if(stadium>.5 && daytime<.5) {
  vec3 moon=normalize(vec3(.416,.36,-.88));
  float dotm=max(.0,dot(moon,d));
  vec3 horizon2=mix(vec3(.147,.078,.167),vec3(.003,.008,.029),smoothstep(.01,.464,alt));
  color=mix(horizon2,vec3(.043,.078,.124)*(.46+formation*.37),cloud*.86);
  color+=vec3(.76,.873,1.)*(.29*pow(dotm,55.)+2.7*smoothstep(.99966,.9998,dotm))*(1.-.8*cloud);
  color+=vec3(.04,.077,.12)*(.6+formation)*(1.-smoothstep(.0,.45,alt));
 }
 vec3 base=mix(vec3(.06,.085,.116),vec3(.42,.58,.714),air);
 if (air>.5 && dot(twilight,vec2(1.))>.0001) {
  vec3 star=normalize(vec3(-.57,.159,-.78));
  float gl=max(.0,dot(star,d));
  vec3 edge=mix(vec3(.9,.341,.163),vec3(1.3,.623,.206),pow(gl,4.));
  vec3 amber_sky=mix(edge,vec3(.067,.157,.338),smoothstep(-.02,.59,alt));
  vec3 lit=mix(vec3(.329,.198,.278),vec3(.931,.33,.087),pow(gl,3.));
  amber_sky=mix(amber_sky,lit*(.44+.84*formation),.82*cloud);
  amber_sky+=vec3(1.,.416,.14)*(.8*pow(gl,39.)+6.6*smoothstep(.99963,.99978,gl))*(1.-cloud*.65);
  vec3 moon=normalize(vec3(.387,.431,-.88));
  float moonlight=max(.0,dot(moon,d));
  vec3 blue_sky=mix(vec3(.091,.104,.169),vec3(.002,.009,.036),smoothstep(.0,.56,alt));
  blue_sky=mix(blue_sky,vec3(.058,.087,.176)*(.18+.71*formation),cloud*.84);
  blue_sky+=vec3(.75,.91,1.)*(.212*pow(moonlight,41.)+3.2*smoothstep(.999812,.999868,moonlight))*(1.-cloud*.67);
  vec2 starcell=d.xz/(.24+alt)*612.;
  vec2 rc=floor(starcell);
  float strength=fract(47.314*fract(dot(rc,vec2(0.06711056,.00583715))));
  float scint=.59*step(.995,strength)*(1.-smoothstep(.051,.39,length(fract(starcell)-.5)));
  blue_sky+=scint*(1.-cloud)*smoothstep(.09,.44,alt);
  float day=1.-twilight.x-twilight.y;
  base=base*day+vec3(.531,.281,.154)*twilight.x+vec3(.032,.063,.111)*twilight.y;
  color=color*day+amber_sky*twilight.x+blue_sky*twilight.y;
 }
 COLOR=mix(base,color,smoothstep(-.21,.03,d.y));

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 COLOR=pow(max(COLOR,vec3(0.0)),vec3(0.58));
#endif
}
