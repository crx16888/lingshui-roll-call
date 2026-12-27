shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D faces : source_color,filter_linear_mipmap,repeat_disable;
uniform float blink=0.;
uniform float breath=0.;
uniform float smile=0.;
uniform float round_lips=0.;
uniform float brow=0.;
uniform float focus=0.;
uniform vec3 complexion : source_color = vec3(.91,.72,.60);
uniform vec2 glance=vec2(0.);
uniform float detail=.5;
uniform float shade=1.;
uniform float clay=0.;
varying vec3 skinpos;
varying vec2 atlas;
varying vec2 tissue;
varying flat float part;
float sq(float x){return x*x;}
float mound(vec2 p,vec2 center,vec2 width){
 vec2 v=(p-center)/width;
 return exp(-dot(v,v));
}
void vertex(){
 vec4 code=round(CUSTOM0*255.);
 atlas=(code.rg+vec2(mod(code.b,16.),floor(code.b/16.))*256.)/4095.;
 vec3 p=VERTEX*1000.;
 skinpos=p;
 float x=abs(p.x);
 vec2 xy=vec2(x,p.y);
 float front=1.-smoothstep(-59.,-38.,p.z);
 float region=code.a;
 part=region>=220.?region:0.;
 float lid=(region>0.&&region<101.)?(region-1.)/99.:0.;
 if(region==240.)lid=1.;
 float upper=region>=110.&&region<165.?(region-110.)/49.:0.;
 float lower=region>=165.&&region<220.?(region-165.)/49.:0.;
 tissue=vec2(lid,lower-upper);
 float lift=smile+.115*focus;
 float down=blink+(1.-blink)*(.125*max(lift,0.)+.13*focus-.086*brow);
 // Lid edges ride over the globe as they approach their common contact line.
 if(region==220.){
  // Retract the exposed patch beneath the translating lids. This also
  // prevents the temporal edge from showing through a closed eyelid.
  p.z+=2.4*blink;
  p.y=mix(p.y,4.73+.101*(x-31.),blink);
 }

 if(region==230.)p.y+=.43*(1.-breath);
 float dy=(4.64+.094*(x-31.)+.0062*sq(x-31.)-p.y)*lid*down;
 if(region==240.){
  float width=clamp(1.-sq((x-30.8)/15.65),0.,1.);
  dy+=down*clamp(p.y-5.58-.102*(x-30.8)-5.56*pow(width,.68),0.,2.5);
 }
 p.z+=.024*(sq(p.y+dy-6.5)-sq(p.y-6.5))-.83*abs(dy)*.18;
 p.y+=dy;
 if(region<220.){
  float outside=sign(p.x);
  float cheek=mound(xy,vec2(42.,-25.),vec2(20.,18.));
  float arch=mound(xy,vec2(29.,25.),vec2(23.,10.));
  float corner=mound(xy,vec2(22.,-61.),vec2(10.,8.));
  float chin=(1.-smoothstep(-81.,-60.,skinpos.y))*(1.-smoothstep(24.,53.,x));
  float mouth=mound(xy,vec2(0.,-63.),vec2(25.,12.));
  p.y+=front*((lift>.0?2.44:5.4)*lift*corner+2.17*cheek*lift+arch*(4.14*brow-.54*focus+outside*1.38*brow+focus*(33.-x)*.23));
  p.z+=front*(-1.76*cheek*lift+1.25*lift*corner-.73*arch*brow);
  p.x+=front*outside*(1.37*lift*corner-.87*focus*arch);
  // Independent mandible, lip seal, bilabial rounding and smiling commissures.
  p.y+=breath*(1.13*upper-6.85*lower-4.3*front*chin);
  p.z+=breath*(1.88*lower+front*1.15*chin)-2.48*round_lips*mouth*front;
  p.x-=round_lips*front*(.158*mouth+.135*corner)*p.x;
 }
 VERTEX=p*.001;
}
void fragment(){
 vec2 q=vec2(abs(skinpos.x),skinpos.y);
 float a=q.x;
 float plane=1.-smoothstep(-65.,-27.,skinpos.z);
 float mask=plane*(1.-smoothstep(50.,69.5,a))*(1.-smoothstep(61.,88.,q.y))*smoothstep(-108.,-97.,q.y);
 vec3 photo=texture(faces,atlas).rgb;
 vec3 base=complexion;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 photo=pow(max(photo,vec3(0.)),vec3(2.2));
 base=pow(base,vec3(2.2));
#endif
 vec3 n=normalize(NORMAL);
 vec3 key=normalize((VIEW_MATRIX*vec4(-.77,.69,.49,0.)).xyz);
 float incidence=dot(key,n);
 float rim=sq(1.-clamp(dot(n,VIEW),0.,1.));
 vec3 catchlight=vec3(0.);
 vec3 c=base;
 float gloss=.65;
 float spec=.22;
 if(part==220.){
  // Optical centre moves over a curved cap. The catchlight stays with the light.
  vec2 gaze=glance*vec2(12.45,11.7);
  vec2 p=vec2(skinpos.x-sign(skinpos.x)*30.4,skinpos.y-7.19)-gaze;
  float r=length(p);
  float phi=atan(p.y,p.x);
  float spokes=.76+.135*sin(phi*47.+r*.55)+.085*sin(109.*phi-r*1.84);
  float edge=abs(a-31.);
  float aperture=5.52+.108*(a-31.)+(5.93*sqrt(max(0.,1.-sq(edge/15.6))));
  float ao=smoothstep(-.8,4.1,aperture-q.y);
  c=mix(vec3(.281,.104,.076),vec3(.434,.398,.391),1.-smoothstep(6.,15.5,edge));
  vec3 iris=mix(vec3(.035,.016,.012),vec3(.113,.060,.041),smoothstep(1.,6.,r)*spokes);
  iris=mix(iris,vec3(.024,.012,.01),smoothstep(4.5,6.18,r));
  iris=mix(vec3(.004,.003,.004),iris,smoothstep(2.53,3.14,r));
  c=mix(iris,c,smoothstep(6.08,6.7,r));
  c*=mix(.18,.81,ao)*(1.-.37*smoothstep(6.,15.,edge));
  vec2 reflection=p+vec2(-1.61,-1.93)+.27*gaze;
  float sparkle=mound(reflection,vec2(0.),vec2(.65,.59));
  sparkle+=.51*mound(reflection,vec2(-1.56,.21),vec2(.38,.58));
  catchlight=(sparkle*.72+.073*mound(p,vec2(-1.3,-3.4),vec2(3.,.72)))*vec3(1.,.94,.87);
  gloss=.19;spec=.22;
 }else if(part==240.){
  c=vec3(.017,.006,.005);spec=.08;
 }else if(part==245.){
  c=base*mix(vec3(.44,.278,.28),vec3(.99,.92,.89),atlas.x);
  gloss=.74;spec=.14;
 }else if(part==225.){
  c=mix(vec3(.037,.004,.005),vec3(.177,.03,.043),smoothstep(65.,73.,-q.y));spec=.06;
 }else if(part==230.){
  c=vec3(.667,.595,.529)*(.34+.39*smoothstep(60.,65.,-q.y))*(1.-.73*smoothstep(7.,23.,a));
  c*=.96+.04*cos(a*.92);
  gloss=.43;spec=.15;
 }else{
  // Retain the brow design and diffuse skin variation. No eye, nostril
  // or lip image is mapped onto the moving tissue.
  float socket=plane*(1.-smoothstep(13.6,21.,abs(a-30.8)))*(1.-smoothstep(7.,11.8,abs(q.y-6.)));
  float muzzle=plane*(1.-smoothstep(20.,31.,a))*(1.-smoothstep(9.,15.,abs(q.y+62.)));
  float nostril=plane*mound(q,vec2(8.,-36.),vec2(8.6,3.2));
  float eyebrow=mound(q,vec2(32.,25.),vec2(33.,9.));
  float fade=min(1.,max(socket,muzzle)+nostril*.96)*(1.-.97*detail);
  c=mix(base,photo,mask*mix(.89,1.,max(eyebrow,detail*.64))*(1.-fade));
  vec3 blush=vec3(1.02,.933,.921);
  c*=mix(vec3(1.),blush,plane*mound(q,vec2(41.,-20.),vec2(23.,16.)));
  float cavity=plane*mound(q,vec2(31.,8.),vec2(24.,12.));
  c*=1.-.038*cavity;
  float crease=exp(-sq((tissue.x-.61)/.075))*smoothstep(6.5,10.8,q.y);
  c*=mix(vec3(1.),vec3(.46,.285,.239),crease*.27);
  float liner=smoothstep(.708,.977,tissue.x);
  float contour=plane*mound(q,vec2(31.,9.),vec2(17.8,6.9));
  float corners=plane*mound(q,vec2(46.,7.7),vec2(4.65,2.95));
  c*=mix(vec3(1.),vec3(.53,.326,.291),contour*.23+corners*.14);
  c*=mix(vec3(1.),vec3(.474,.289,.237),smoothstep(.52,.95,tissue.x)*.19);
  c*=mix(vec3(1.),vec3(.206,.079,.055),liner*(1.-.43*detail)*(q.y>5.5+.111*(a-31.)?.915:.6));
  float alar=mound(q,vec2(7.7,-36.1+.16*(a-8.)),vec2(3.84,1.69))*plane;
  c=mix(c,vec3(.093,.021,.014),smoothstep(.15,.93,alar)*(1.-.83*detail));
  c*=1.-.15*mound(q,vec2(2.,-40.),vec2(15.,4.1))*plane;
  float s=a/22.85;
  float mid=-63.+1.99*s*s-.58*exp(-sq(s/.19))+.62*exp(-sq((s-.35)/.23));
  float offset=q.y-mid;
  float border=offset>0.?5.85+1.56*exp(-sq((s-.235)/.16)):7.04;
  float lip=sqrt(s*s+sq(offset/border));
  float pigment=plane*(1.-smoothstep(.72,1.19,lip));
  vec3 rose=mix(vec3(.419,.139,.105),vec3(.502,.114,.125),detail);
  rose*=mix(.79,1.17,smoothstep(-.2,2.8,-offset));
  rose*=1.-.29*smoothstep(.54,1.,s);
  rose*=.971+.029*sin(skinpos.x*3.3+offset*.47);
  float seal=(1.-smoothstep(.28,1.58,abs(offset)))*(1.-smoothstep(.94,1.08,s));
  rose=mix(rose,vec3(.098,.018,.019),seal*.805);
  c=mix(c,rose,pigment*(1.-.976*detail));
  float nose=plane*mound(q,vec2(0.,-23.),vec2(11.,18.));
  gloss=.63-.194*pigment-.104*nose;
  spec=.157+.086*pigment;
  float ao=.67+.33*smoothstep(-108.,-72.,q.y);
  float jaw=(1.-plane)*(1.-smoothstep(-86.,-31.,q.y));
  ao*=1.-.24*jaw;
  c*=mix(vec3(1.),vec3(.94,.841,.805),1.-mask);
  ao*=1.-.12*smoothstep(55.,85.,q.y);
  c*=ao;
  c=mix(c,vec3(.69,.64,.577),clay);
  float soft=pow(max(0.,dot(n,normalize(key+VIEW))),21.);
  catchlight+=soft*vec3(.039,.031,.026)*(.54+.59*nose+.57*pigment);
 }
 // Broad off-axis key and a cool reflected fill, plus the actual scene lights.
 vec3 fill=mix(vec3(.521,.523,.568),vec3(1.17,1.11,1.069),smoothstep(-.66,.84,incidence));
 c*=shade*fill;
 ALBEDO=c*.753;
 SPECULAR=spec;
 ROUGHNESS=gloss;
 EMISSION=c*(.292+.107*rim)+vec3(.024,.014,.011)*rim+catchlight;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.71))*.73;
#endif
}
