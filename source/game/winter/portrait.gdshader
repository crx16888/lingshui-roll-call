shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
uniform sampler2D faces : source_color,filter_linear_mipmap,repeat_disable;
uniform float asymmetry=0.;
uniform float blink=0.;
uniform float lid_split=0.;
uniform vec3 lip_shape;
uniform float cheeks=0.;
uniform float convergence=0.;
varying vec3 unposed;
uniform float breath=0.;
uniform float smile=0.;
uniform float round_lips=0.;
uniform float brow=0.;
uniform float focus=0.;
uniform vec3 complexion : source_color = vec3(.91,.72,.60);
uniform vec4 iris_uv;
uniform float sheet=0.;
uniform vec2 glance=vec2(0.);
uniform float detail=.5;
uniform mat3 throat;
uniform float pulse;
uniform float lin;
uniform float hero;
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
#include "res://winter/scan_grin.gdshaderinc"
uniform float fitted=0.;
void vertex(){
 vec4 code=round(CUSTOM0*255.);
 atlas=(code.rg+vec2(mod(code.b,16.),floor(code.b/16.))*256.)/4095.;
 vec3 p=VERTEX*1000.;
 skinpos=p;
 unposed=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
 float x=abs(p.x);
 vec2 xy=vec2(x,p.y);
 float front=1.-smoothstep(-59.,-38.,p.z);
 float region=code.a;
 part=region>=220.?region:0.;
 float lid=(region>0.&&region<101.)?(region-1.)/99.:0.;
 if(region==240.||region==241.)lid=1.;
 float upper=region>=110.&&region<165.?(region-110.)/49.:0.;
 float lower=region>=165.&&region<220.?(region-165.)/49.:0.;
 if(region==226.)upper=atlas.y*(1.-atlas.x);
 if(region==227.)lower=atlas.y*(1.-atlas.x);
 tissue=vec2(lid,lower-upper);
 if(region==250.){
  vec3 pivot=vec3(0.,633.+17.*sheet,-18.);
  p.xz*=1.-fitted*.213*(1.-smoothstep(451.,492.,p.y));
  float w=smoothstep(490.,596.,p.y);
  p.z-=pulse*atlas.y*(1.-smoothstep(.0,28.,x))*.88;
  p=mix(p,pivot+throat*(p-pivot),w);
  NORMAL=normalize(mix(NORMAL,throat*NORMAL,w));
 }else{
 float lift=smile+.076*focus;
 float seal=clamp(blink+sign(p.x)*lid_split,0.,1.);
 seal=smoothstep(.0,.963,seal);
 float squint=cheeks*(1.+sign(p.x)*.115*asymmetry);
 float down=seal+(1.-seal)*(.089*squint+.107*focus-.067*brow);
 // Lid edges ride over the globe as they approach their common contact line.
 if(region==220.){
  // Retract the exposed patch beneath the translating lids. This also
  // prevents the temporal edge from showing through a closed eyelid.
  p.z+=3.36*seal;
  p.y=mix(p.y,4.64+.094*(x-31.)+.0062*sq(x-31.),seal);
 }

 if(region==230.)p.y+=.43*(1.-breath);
 float dy=(4.64+.094*(x-31.)+.0062*sq(x-31.)-p.y)*lid*down;
 float bow=1.-smoothstep(3.4,14.1,abs(x-32.));
 float lower_lid=(1.-smoothstep(3.45,5.9,p.y));
 dy+=lid*(1.-down)*(glance.y*mix(3.7,1.8,lower_lid)+lower_lid*(squint*(1.04+.68*smoothstep(26.,38.,x))-.19)*bow);
 dy+=lid*(1.-down)*.126*smoothstep(6.,10.,p.y);

 if(region==240.){
  float width=clamp(1.-sq((x-30.8)/15.65),0.,1.);
  dy+=down*clamp(p.y-5.58-.102*(x-30.8)-5.56*pow(width,.68),0.,2.5);
 }
 p.z+=.024*(sq(p.y+dy-6.5)-sq(p.y-6.5))-.83*abs(dy)*.18;
 p.y+=dy;
 if(region<220.||region==226.||region==227.){
  float outside=sign(p.x);
  float side_bias=outside*(asymmetry+.27*hero*max(.0,smile));
  lift*=1.+.179*side_bias;
  p.y+=front*hero*mound(xy,vec2(18.,22.),vec2(18.,11.))*.44;
  vec3 d=scan_grin(xy,lift,cheeks);
  p+=front*vec3(outside*d.x,d.y,d.z*.87);
  float low=min(lift,0.);
  // Lift and round the upper cheek under the lower eyelid on a smile.
  float cushion=(.61+.39*hero)*cheeks*front*mound(xy,vec2(37.,-21.),vec2(16.,14.));
  p.y+=1.02*cushion;
  p.z-=1.26*cushion;
  float lower_pad=mound(xy,vec2(34.,-5.),vec2(16.,5.8));
  float line_x=15.7-(p.y+36.)*.43-.006*sq(p.y+36.);
  float crease=mound(xy,vec2(line_x,-51.),vec2(4.1,12.9));
  float pad=mound(xy,vec2(line_x+8.,-42.),vec2(11.,16.));
  float arch=mound(xy,vec2(29.,25.),vec2(23.,10.));
  float corner=mound(xy,vec2(24.,-61.),vec2(14.9,13.7));
  // Keep the corner seal continuous while each smile settles into
  // the cheek. Asymmetry peaks briefly just before full contraction.
  p.y+=front*outside*asymmetry*corner*max(0.,lift)*1.08;
  float chin=(1.-smoothstep(-81.,-60.,skinpos.y))*(1.-smoothstep(24.,53.,x));
  float mouth=mound(xy,vec2(0.,-63.),vec2(25.,12.));
  p.y+=front*(4.5*low*corner+.63*lower_pad*cheeks+1.53*pad*low+arch*(.46*side_bias+4.14*brow-.54*focus+outside*1.38*brow+focus*(33.-x)*.23));
  p.z+=front*(-.89*lower_pad*cheeks-.74*pad*low+.64*crease*lift+2.58*low*corner-.73*arch*brow);
  p.x+=front*outside*(4.95*low*corner-.87*focus*arch);
  // Independent mandible, lip seal, bilabial rounding and smiling commissures.
  p.y+=breath*((1.45+.09*side_bias)*upper-(6.48-.32*side_bias)*lower-4.78*front*chin);
  p.x+=breath*.62*asymmetry*front*chin;
  p.x+=front*outside*mound(xy,vec2(12.,-32.),vec2(8.3,6.8))*(.261*breath+.24*lift);
  p.y+=front*max(0.,lift)*mound(xy,vec2(4.,-60.),vec2(18.,8.))*upper*1.23*smoothstep(.03,.32,breath);
  p.z+=front*.63*low*mouth;
  p.y+=mouth*(upper*lip_shape.x*1.2-lower*lip_shape.y*1.66)*breath;
  p.z+=mouth*.78*lip_shape.z;
  p.z+=breath*(1.88*lower+front*1.15*chin)-2.48*round_lips*mouth*front;
  p.x-=round_lips*front*(.158*mouth+.135*corner)*p.x;
  // In rounded vowels gather the corners and keep a small central opening.
  float purse=hero*front*max(0.,round_lips)*mound(xy,vec2(0.,-62.),vec2(28.,12.));
  p.x-=.362*purse*p.x;
  p.z-=1.86*purse;
  p.y+=breath*purse*mix(1.52*upper-2.19*lower,4.92*lower-1.12*upper,smoothstep(4.,16.,x));
 }
 }
 // Neutral mouth-to-nose spacing and mass of the lower jaw.
 float subnasal=mound(vec2(x,skinpos.y),vec2(0.,-62.),vec2(44.,17.));
 p.y+=front*detail*(2.82-.62*hero)*subnasal;
 p.y+=hero*smoothstep(81.,107.,-skinpos.y)*1.05;
 p.x+=hero*front*sign(p.x)*mound(xy,vec2(16.,-96.),vec2(9.,12.))*.46;
 // Slight eversion of the upper lip and the soft ridge of the philtrum above it.
 p.y+=hero*front*max(smile,0.)*(.317*mound(xy,vec2(1.,-63.),vec2(12.,7.7))-.305*mound(xy,vec2(13.,-60.),vec2(6.,5.9)));
 p.z+=hero*front*max(smile,0.)*.74*mound(xy,vec2(11.,-60.),vec2(11.,7.4));
 p.y+=hero*front*max(smile,0.)*mound(xy,vec2(10.,-35.),vec2(6.,5.))*.82;
 p.y+=hero*front*max(smile,0.)*mound(xy,vec2(32.,-55.),vec2(14.,13.))*.99;
 // Smile corners pull diagonally towards the cheekbone. Keep the contact
 // between upper and lower lips all the way to the ends of the lip seam.
 float grin=max(.0,smile);
 float lip_end=mound(xy,vec2(22.6,-61.),vec2(12.4,11.8));
 p.y+=hero*front*((-.32+(1.20+.54*sign(p.x))*grin)*lip_end-.23*grin*mound(xy,vec2(0.,-61.),vec2(11.,10.)));
 p.z+=front*hero*grin*(1.34*lip_end-.95*mound(xy,vec2(32.,-43.),vec2(12.,12.)));
 p.x+=front*hero*grin*sign(p.x)*.65*lip_end;
 // Ease the narrow jawline into the lower curve, avoiding a pinched chin.
 p.x+=hero*sign(p.x)*smoothstep(14.,37.,x)*(.37*mound(xy,vec2(36.,-89.),vec2(17.,10.))-.64*mound(xy,vec2(53.,-65.),vec2(18.,18.)));
 // Round the menton in close frontal views.
 p.y+=hero*front*.26*mound(xy,vec2(.0,-103.),vec2(10.8,5.2));
 VERTEX=p*.001;
}
void fragment(){
 vec2 q=vec2(abs(skinpos.x),skinpos.y);
 float a=q.x;
 float plane=1.-smoothstep(-65.,-27.,skinpos.z);
 float mask=plane*(1.-smoothstep(50.,69.5,a))*(1.-smoothstep(61.,88.,q.y))*smoothstep(-108.,-97.,q.y);
 // The reference portraits include hair on the forehead. Restrict the
 // top of the skin lookup to clear skin between the brows and hairline.
 float forehead=smoothstep(28.5,57.,q.y);
 vec2 skin_uv=atlas;
 // The flat capture projects the throat behind the curved edge of
 // the chin. Roll the last rows toward the same patch of chin skin.
 skin_uv.y-=(.039-.019*sheet)*smoothstep(76.,106.,-q.y);
 skin_uv.x=mix(atlas.x,(iris_uv.x+iris_uv.z)*.5,forehead*.54);
 skin_uv.y+=.093*(1.-.49*sheet)*smoothstep(43.,87.,q.y);
 vec3 photo=texture(faces,skin_uv).rgb;
 vec3 base=complexion;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 photo=pow(max(photo,vec3(0.)),vec3(2.2));
 base=pow(base,vec3(2.2));
#endif
 vec3 n=normalize(NORMAL);
 vec3 h0=cross(dFdx(unposed),dFdy(unposed));
 vec3 h1=cross(dFdx(VERTEX),dFdy(VERTEX));
 if(part==0. && dot(h0,h0)>1.e-21 && dot(h1,h1)>1.e-21){
  h0=normalize(h0);h1=normalize(h1);
  vec3 delta=(h1-h0)*sign(dot(h0,n));
  float area=plane*mound(q,vec2(30.,-28.),vec2(36.,56.));
  n=normalize(n+delta*area*.82/(1.+length(delta)));
  NORMAL=n;
 }
 vec3 key=normalize((VIEW_MATRIX*vec4(-.77,.69,.49,0.)).xyz);
 float incidence=dot(key,n);
 float rim=sq(1.-clamp(dot(n,VIEW),0.,1.));
 vec3 catchlight=vec3(0.);
 vec3 c=base;
 float gloss=.65;

 if(part==220.){
  // Refraction over the curved cornea, with an iris independent of
  // the sclera. Two eyes converge slightly when addressed up close.
  vec2 gaze=glance*vec2(12.6,11.5);
  float side=sign(skinpos.x);
  vec2 p=vec2(skinpos.x-side*30.46,skinpos.y-7.12)-gaze;
  p.x+=side*(12.56*convergence-.16*hero);
  p.y+=.54+hero*.09;
  vec2 arc=p;
  arc.x*=1.+.5*sq(glance.x);
  // Project a foreshortened limbus onto the curved cap. The incident
  // catchlights remain in the corneal frame, independent of pupil scale.
  float r=length(arc)*(.96-.015*hero);
  float phi=atan(p.y,p.x+.000001);
  float edge=abs(a-31.);
  float aperture=5.37+.117*(a-31.)+5.94*sqrt(max(0.,1.-sq(edge/15.55)));
  aperture-=(.12+.43*cheeks+.038*(a-31.));
  float occlusion=smoothstep(.14,6.57,aperture-q.y);
  float soft_edge=1.-smoothstep(.03,1.36,min(aperture-q.y,q.y-1.6-.069*(a-31.)-.015*sq(a-31.)));
  float canthus=(1.-smoothstep(16.45,20.52,a))+.41*smoothstep(41.,45.,a);
  vec3 white=mix(vec3(.41,.374,.361),vec3(.231,.097,.091),clamp(canthus,0.,1.));
  white*=mix(.26,.885,occlusion)*(1.-.529*smoothstep(3.,15.,edge));
  // Reflected light from the inner lid tints the peripheral sclera.
  white*=mix(vec3(1.),vec3(.831,.736,.711),hero);
  vec2 center=side<.0?iris_uv.xy:iris_uv.zw;
  vec2 radial=vec2(p.x,clamp(p.y,-4.29,3.45));
  vec3 source=texture(faces,center+radial*mix(vec2(.00488,-.00476),vec2(.00224,-.00224),sheet)).rgb;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
  source=pow(max(source,vec3(.0)),vec3(2.2));
#endif
  float detail_ring=.84+.131*sin(phi*53.+r*.43)+.062*sin(phi*113.-r*1.07);
  vec3 iris=mix(vec3(.026,.011,.008),vec3(.102,.053,.029),smoothstep(2.,5.,r)*detail_ring);
  iris=mix(iris,min(source,vec3(.088,.058,.05)),.52*step(.01,center.x));
  iris=mix(iris,vec3(.017,.011,.009),smoothstep(4.67,5.88,r));
  iris=mix(vec3(.009,.007,.007),iris,smoothstep(2.28,2.84,r));
  iris*=mix(.44,.94,occlusion);
  float amber=smoothstep(2.3,3.9,r)*(1.-smoothstep(4.62,5.99,r))*smoothstep(.79,3.92,-p.y);
  iris+=vec3(.088,.044,.022)*(1.-.33*hero)*amber*detail_ring;
  c=mix(iris,white,smoothstep(5.68,6.53,r-.07*hero));
  c*=1.-.34*soft_edge;
  c+=vec3(.041,.012,.012)*canthus;
  vec2 reflection=p+vec2(.96,-1.18)+.59*gaze+1.15*n.xy;
  float sparkle=1.61*mound(reflection,vec2(0.),vec2(.742,.529));
  sparkle+=.34*mound(reflection,vec2(-1.13,-.12),vec2(.36,.55));
  sparkle+=.14*mound(reflection,vec2(1.88,-.89),vec2(.33,.36));
  float sky=mound(p,vec2(.4,1.94),vec2(5.88,2.26));
  float water=mound(p,vec2(-.27,-3.81),vec2(4.82,.79));
  catchlight=(sparkle*(1.-.123*hero)*vec3(1.,.953,.887)+sky*(1.-.53*hero)*vec3(.057,.061,.069)+water*vec3(.043,.026,.014))*smoothstep(.0,.76,occlusion);
  // A broad grey sky reflected in the tear film, and light passing
  // laterally through the iris below the pupil. Preserve the limbal ring.
  float sclera=smoothstep(5.47,6.42,r)*smoothstep(15.8,23.1,a)*(1.-smoothstep(39.,46.,a));
  float tear=exp(-sq((q.y-2.03-.013*sq(a-31.)-.061*(a-31.))/.42));
  float open_sky=smoothstep(.1,5.3,aperture-q.y);
  catchlight+=hero*(vec3(.043,.033,.028)*sclera*(.18+.82*open_sky)
   +vec3(.071,.034,.019)*detail_ring*amber+vec3(.049,.043,.039)*tear);
  gloss=.48;
 }else if(part==241.){
  c=vec3(.143,.041,.032)*(1.-.69*atlas.x);gloss=.56;
 }else if(part==226.||part==227.){
  c=mix(vec3(.098,.018,.013),vec3(.046,.009,.011),smoothstep(.0,.35,atlas.x));
  gloss=.76;
 }else if(part==240.){
  c=mix(vec3(.023,.009,.007),vec3(.079,.032,.018),smoothstep(39.,47.,a));
 }else if(part==250.){
  float contact=(1.-smoothstep(498.,516.,q.y))*.17+.475*smoothstep(503.,544.,q.y)*(.54+.46*atlas.y);
  contact+=.059*mound(q,vec2(23.,523.),vec2(8.,26.));
  c=mix(base*vec3(.818,.783,.741)*atlas.x*(1.-contact),vec3(.69,.64,.577)*atlas.x,clay);
  // The scanned collar and the moving throat share diffuse radiance
  // across the joint, independent of the original capture lighting.
  gloss=.762;
 }else if(part==245.){
  c=base*mix(vec3(.44,.278,.28),vec3(.99,.92,.89),atlas.x);
  gloss=.74;
 }else if(part==225.){
  float tongue=smoothstep(65.4,73.,-q.y);
  c=mix(vec3(.048,.011,.011),vec3(.188,.045,.052),tongue);
  c+=vec3(.033,.008,.007)*smoothstep(9.,19.,a);

 }else if(part==230.){
  float seam=smoothstep(.389,.524,abs(atlas.x-.5));
  float centerline=1.-smoothstep(1.,19.,a);
  float shade_tooth=(.862-.204*seam-.3*atlas.y-.24*(1.-centerline))*(1.-.88*smoothstep(10.,22.,a));
  c=vec3(.593,.505,.423)*shade_tooth+vec3(.026,.017,.012)*exp(-sq((atlas.y-.24)/.115))*centerline;
  c*=mix(vec3(.124,.047,.039),vec3(.94,.96,1.),smoothstep(.115,.712,breath+.202*smile));
  c*=mix(vec3(1.),vec3(.785,.731,.707),hero);
  c*=1.-.548*hero*smoothstep(.114,.74,round_lips);
  gloss=.56;
 }else{
  // The neutral complexion follows the skin, including the mobile lid and lip loops.
  float socket=plane*(1.-smoothstep(13.6,21.,abs(a-30.8)))*(1.-smoothstep(7.,11.8,abs(q.y-6.)));
  float muzzle=plane*(1.-smoothstep(20.,31.,a))*(1.-smoothstep(9.,15.,abs(q.y+62.)));
  float nostril=plane*mound(q,vec2(8.,-36.),vec2(8.6,3.2));
  float eyebrow=mound(q,vec2(32.,25.),vec2(33.,9.));
  float fade=min(1.,max(socket,muzzle)+nostril*.96)*(1.-.97*detail);
  c=mix(base,photo,mask*mix(.944,1.,max(eyebrow,detail*.74))*(1.-fade));
  c=mix(c,base,.022*hero*plane*(1.-eyebrow)*(1.-socket)*(1.-muzzle));
  float valley=mound(q,vec2(25.,-60.),vec2(7.,9.));
  float corner_falloff=smoothstep(20.4,26.,a);
  c=mix(c,base,(1.-.54*max(smile,.0))*(.091+.52*corner_falloff)*valley*plane);
  float dimple=mound(q,vec2(26.,-59.),vec2(8.,9.));
  float fold=mound(q,vec2(19.,-42.),vec2(6.4,15.));
  c=mix(c,base,.085*lin*plane*(.18*dimple+.97*fold)*(1.-.63*max(smile,.0)));
  float submental=plane*mound(q,vec2(0.,-85.),vec2(52.,25.));
  c*=1.-hero*(.012+.061*max(smile,.0))*plane*mound(q,vec2(20.,-55.),vec2(7.,12.));
  c*=vec3(1.)+vec3(.024,.027,.026)*submental;
  float under_eye=plane*mound(q,vec2(32.,-3.),vec2(23.,6.));
  c*=1.+.109*under_eye*hero;
  c*=mix(vec3(1.),vec3(.974,1.013,1.051),hero);
  vec3 blush=vec3(1.02,.933,.921);
  c*=mix(vec3(1.),blush,plane*mound(q,vec2(41.,-20.),vec2(23.,16.)));
  float cavity=plane*mound(q,vec2(31.,8.),vec2(24.,12.));
  c*=1.-.038*cavity;
  float crease=exp(-sq((tissue.x-.61)/.068))*smoothstep(6.5,10.8,q.y);
  c*=mix(vec3(1.),vec3(.46,.285,.239),crease*.117);
  float liner=smoothstep(.708,.977,tissue.x);
  float contour=plane*mound(q,vec2(31.,9.),vec2(17.8,6.9));
  float corners=plane*mound(q,vec2(46.,7.7),vec2(4.65,2.95));
  c*=mix(vec3(1.),vec3(.53,.326,.291),contour*.145+corners*.085);
  c*=mix(vec3(1.),vec3(.474,.289,.237),smoothstep(.52,.95,tissue.x)*.107);
  float lash_top=smoothstep(4.5,7.45,q.y-.095*(a-31.));
  c*=mix(vec3(1.),vec3(.137,.043,.028),liner*mix(.16,.357,lash_top));
  // Shadow below the upper lid and a narrow moist tear duct.
  // A narrow, curved lower lid fold. It fades into the inner corner.
  float fold_y=q.y+1.42-.0131*sq(a-31.)-.055*(a-31.);
  float fold_w=hero*(.69+.39*cheeks)*plane*mound(q,vec2(32.,-1.),vec2(15.,6.))*(1.-blink);
  c*=1.+fold_w*(.102*exp(-sq((fold_y-1.16)/1.34))-.138*exp(-sq((fold_y+.52)/.91)));
  float inner=plane*mound(q,vec2(16.1,4.11),vec2(2.79,2.56));
  c*=mix(vec3(1.),vec3(.826,.62,.616),inner);
  c*=1.-.132*smoothstep(.26,.79,tissue.x)*lash_top;
  // A smile lifts the fat pad under the orbit and deepens the
  // commissure. Use two broad ramps, kept in the face rest space.
  float warmth=clamp(smile+.16,.0,1.)*hero*plane;
  float furrow=(q.x-17.+.418*(q.y+37.)+.0048*sq(q.y+35.));
  float jaw_lift=exp(-sq((q.y+57.)/15.));
  c*=1.-warmth*jaw_lift*(.21*exp(-sq(furrow/3.48))-.091*exp(-sq((furrow-5.)/5.5)));
  c*=1.-(.011+.112*warmth)*mound(q,vec2(22.8,-63.),vec2(3.7,3.4))*plane*hero;
  c*=1.-.093*hero*plane*mound(q,vec2(1.,-73.9),vec2(10.,3.4));
  float alar=mound(q,vec2(7.7,-36.1+.16*(a-8.)),vec2(3.84,1.69))*plane;
  c=mix(c,vec3(.093,.021,.014),smoothstep(.15,.93,alar)*(1.-.83*detail+.189*hero));
  c*=1.-.096*mound(q,vec2(2.,-40.),vec2(15.,4.1))*plane;
  float s=a/mix(22.85,22.72,hero);
  float mid=-63.+mix(1.99,-1.1,hero)*s*s-.58*exp(-sq(s/.19))+.62*exp(-sq((s-.35)/.23));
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
  c*=mix(vec3(1.),vec3(.996,.969,.965),pigment*hero);
  float lip_moisture=plane*mound(q,vec2(4.,-67.8),vec2(13.6,1.53));
  catchlight+=lip_moisture*vec3(.063,.034,.029)*(.58+.21*sin(8.4*a)+.155*sin(4.53*a));
  float waterline=plane*exp(-sq((tissue.x-.965)/.029))*(1.-smoothstep(4.55,6.,q.y));
  catchlight+=waterline*vec3(.083,.069,.063);
  float nose=plane*mound(q,vec2(0.,-23.),vec2(11.,18.));
  gloss=.597-.168*pigment-.097*nose;

  float ao=.711+.289*smoothstep(-102.,-75.,q.y);
  ao*=1.-.094*(1.-smoothstep(-76.,-54.,q.y))*(1.-smoothstep(-.65,.25,n.y));
  float shadow=mound(q,vec2(56.,23.),vec2(10.,55.))*plane;
  ao*=1.-.115*shadow;
  float jaw=(1.-plane)*(1.-smoothstep(-86.,-31.,q.y));
  ao*=1.-.24*jaw;
  c*=mix(vec3(1.),vec3(.94,.841,.805),1.-mask);
  ao*=1.-.12*smoothstep(55.,85.,q.y);
  // Soft contact from the swept edge. Evaluate it in the skull's rest
  // frame so it follows the part even when the actor turns towards a lamp.
  float sweep=max(hero,step(.38,iris_uv.x));
  float curve=75.4-.0035*a*a-9.*smoothstep(34.,57.,a);
  float falloff=smoothstep(-17.,54.,-skinpos.x);
  curve-=sweep*(7.6+17.8*falloff-7.1*smoothstep(4.,31.,skinpos.x));
  float forehead_ao=smoothstep(-21.,5.,q.y-curve);
  float temple_ao=smoothstep(37.,61.,a)*smoothstep(4.,43.,q.y);
  float thin_shade=max(forehead_ao,temple_ao*.63);
  c*=vec3(1.)-vec3(.391,.452,.484)*thin_shade*(1.-sheet)*plane;
  c*=mix(ao,1.,.16*hero);
  c*=1.-.025*hero*plane*mound(q,vec2(21.,-62.),vec2(6.,4.));
  float lucent=plane*mound(q,vec2(41.,-17.),vec2(21.,13.));
  c*=mix(vec3(1.),vec3(1.028,.984,.982),lucent);
  // Fine skin contrast follows the same UVs through the expression.
  vec3 broad=textureLod(faces,skin_uv,2.8).rgb;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
  broad=pow(max(broad,vec3(.0)),vec3(2.2));
#endif
  float pores=dot(photo-broad,vec3(.27,.54,.19));
  c*=1.+clamp(pores*1.68,-.125,.128)*mask*(1.-max(socket,muzzle));
  gloss+=clamp(pores*.92,-.073,.083)*mask;
  c=mix(c,vec3(.44,.415,.38),clay);
  float soft=pow(max(0.,dot(n,normalize(key+VIEW))),21.);
  float sebum=pow(max(0.,dot(n,normalize(vec3(.71,.79,.41)+VIEW))),27.);
  catchlight+=sebum*vec3(.036,.031,.028)*(.38+.56*nose+pigment+.34*lucent);
  catchlight+=soft*vec3(.034,.028,.025)*(.42+.48*nose+.84*pigment);
 }
 // Broad off-axis key and a cool reflected fill, plus the actual scene lights.
 vec3 fill=mix(vec3(.62,.597,.61),vec3(1.119,1.1,1.076),smoothstep(-.66,.84,incidence));
 vec3 hair_light=vec3(.0);
 if(part==.0||part==245.||part==250.){
  float bounce=smoothstep(.0,.95,dot(n,normalize(vec3(.97,.45,-.35))));
  hair_light=(1.-.42*hero)*vec3(.123,.071,.042)*bounce*(.24+rim)*detail*smoothstep(-84.,-24.,q.y);
 }
 // Warm diffusion in skin shadows leaves pigment readable around
 // the jaw. Preserve the eye's independent optical response.
 if(part==.0||part==245.||part==250.){
  float halo=1.-smoothstep(-.58,.27,incidence);
  c*=1.+vec3(.053,.017,.0)*halo;
 }
 // Thin cheek and chin skin scatters incident light, even away
 // from the key light. Attenuate the synthetic rim on these planes.
 float soft_skin=(1.-sheet)*(part==0.?1.:0.)*smoothstep(56.,92.,-q.y);
 rim*=1.-soft_skin*.79;
 fill=mix(fill,vec3(.927,.909,.912),.37*soft_skin);
 c*=shade*fill;
 if(part==250.){
  float blend=fitted*(1.-smoothstep(489.,517.,q.y));
  c=mix(c,vec3(.457,.240,.157),blend);
  rim*=1.-blend;
  hair_light*=1.-blend;
 }
 ALBEDO=c*.753;

 ROUGHNESS=gloss;
 EMISSION=c*(.289+.107*rim*smoothstep(-86.,-43.,q.y))+vec3(.024,.014,.011)*rim*smoothstep(-85.,-42.,q.y)+catchlight+hair_light;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 // WebGL combines lights in sRGB. A larger diffuse fill keeps the
 // eyelid shadow and the corneal highlight separate even at sunset.
 vec3 complexion_fill=pow(max(c,vec3(.0)),vec3(.441));
 vec3 response=pow(max(catchlight+hair_light,vec3(.0)),vec3(.69));
 ALBEDO=complexion_fill*.478;
 EMISSION=complexion_fill*vec3(.679,.691,.702)+response*(part==220. ? 1.33 : .68);
#endif
}
