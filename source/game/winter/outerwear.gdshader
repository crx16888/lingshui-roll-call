shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pattern : filter_linear_mipmap,repeat_enable;
// The walking animator assigns a private material to each moving piece.
// 0 rest, 1 shin and shoe, 2 lining/skirt, 3 outer tails.
uniform int walking_layer=0;
uniform bool plain_cloth=false;
uniform float walk_weight=0.;
uniform vec2 trail=vec2(0.);
uniform mat3 ankle_pose;
uniform float toe_flex=0.;
uniform mat3 leg_pos;
uniform mat3 leg_neg;
varying vec4 clr;
varying vec3 pos;
// Distance to a smooth envelope over thigh, knee and calf in garment space.
// The inner skirt and outer coat follow the same joints at different radii.
float knee_pressure(vec3 p, mat3 joints, float margin) {
 vec3 a=joints[0];
 vec3 b=joints[1];
 vec3 c=joints[2];
 float u=clamp((a.y-p.y)/max(.08,a.y-b.y),0.,1.);
 float v=clamp((b.y-p.y)/max(.07,b.y-c.y),0.,1.);
 vec3 leg=mix(mix(a,b,u),c,v);
 float radius=mix(.099,.076,u)+margin;
 float lateral=(p.x-leg.x)*.70;
 float depth=sqrt(max(.0,radius*radius-.48*lateral*lateral));
 float wrap=1.-smoothstep(radius*.69,radius*1.44,abs(lateral));
 float extent=sign(p.z)*leg.z+depth;
 // Offset both faces equally so the red lining never z-fights the shell.
 float ref=walking_layer==3?.155:.109;
 float panel=ref*sqrt(max(.32,1.-.59*pow(abs(p.x)/.18,2.)));
 return (extent-panel)*wrap;
}
// The short closed hem ends above the knees. Use a separate envelope for
// each upper leg to keep the whole side seam on the moving thigh.
float thigh_clearance(vec3 p,mat3 joints){
 vec3 hip=joints[0];
 vec3 knee=joints[1];
 float t=clamp((hip.y-p.y)/max(.12,hip.y-knee.y),0.,1.);
 vec3 axis=mix(hip,knee,t);
 float r=.088-.014*t+.018*abs(knee.z-hip.z);
 float d=(axis.x-p.x)/(r*1.57);
 float extent=r*sqrt(max(.0,1.-d*d*.69));
 float width=mix(.164,.185,smoothstep(.028,.158,-p.y));
 float depth=mix(.118,.15,smoothstep(.028,.264,-p.y));
 float panel=depth*sqrt(max(.12,1.-.94*p.x*p.x/(width*width)));
 return (sign(p.z)*(axis.z-.005)+extent-panel+.008)*(1.-smoothstep(.59,1.23,abs(d)));
}
// On a tight turn the outside knee travels sideways, so a forward-only
// offset would let the leg pass through the side seam.
float side_seam(vec3 p, mat3 joints, float side) {
 float t=clamp((joints[0].y-p.y)/max(.12,joints[0].y-joints[1].y),0.,1.);
 float axis=mix(joints[0].x,joints[1].x,t);
 float spread=max(.0,side*axis-.092);
 return walk_weight*side*spread*smoothstep(.0,.144,p.x*side)*smoothstep(.073,.219,-p.y);
}
float folds(vec3 p, float tag) {
 if(walking_layer==3 && tag>.041 && tag<.046) {
  float room=max(thigh_clearance(p,leg_pos),thigh_clearance(p,leg_neg));
  float strength=smoothstep(.067,.171,-p.y)*smoothstep(.012,.071,abs(p.z));
  return sign(p.z)*max(.0,room)*strength*walk_weight;
 }
 bool coat=walking_layer==3;
 float room=coat?.052:.005;
 float amount=max(knee_pressure(p,leg_pos,room),knee_pressure(p,leg_neg,room));
 float ease=smoothstep(.01,.102,-p.y-(coat?.074:0.))*smoothstep(.02,.087,abs(p.z));
 return sign(p.z)*max(0.,amount)*ease*walk_weight;
}
void vertex(){
 clr=CUSTOM0;
 pos=VERTEX;
 if(walking_layer==1 && pos.y<-.295) {
  // Flex the front of the outsole about the ball. Then articulate the
  // entire boot around the ankle, feathering into the lower calf.
  float a=toe_flex*smoothstep(.108,.155,-pos.z);
  mat2 flex=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
  vec2 ball=vec2(-.485,-.15);
  VERTEX.yz=ball+flex*(VERTEX.yz-ball);
  NORMAL.yz=flex*NORMAL.yz;
  float w=smoothstep(.296,.411,-pos.y);
  vec3 joint=vec3(0.,-.37,0.);
  VERTEX=mix(VERTEX,joint+ankle_pose*(VERTEX-joint),w);
  NORMAL=normalize(mix(NORMAL,ankle_pose*NORMAL,w));
 }else if(walking_layer>=2 && pos.y<-.009 && walk_weight>.0) {
  float bend=folds(pos,clr.a);
  VERTEX.z+=bend;
  if(walking_layer==3) {
   // Let the back edge trail the hips. Keep the contrasting lining on the
   // inside of the vent, where its edge is only four millimetres deep.
   float hem=smoothstep(.089,.53,-pos.y);
   float back=smoothstep(.0,.14,pos.z)*hem;
   VERTEX.z+=back*(.024*walk_weight+.013*trail.x);
   VERTEX.y+=back*(.01*walk_weight+.007*trail.y);
   VERTEX.x+=hem*.009*trail.y;
   if(clr.a>.041 && clr.a<.046) {
    VERTEX.x+=side_seam(pos,leg_pos,1.)+side_seam(pos,leg_neg,-1.);
   }
   if(clr.r>1.74*clr.g && clr.r>1.49*clr.b) {
    VERTEX.z-=sign(pos.z)*.005*hem*walk_weight;
   }
  }
  // Inverse transpose for z'=z+d(x,y,z). Preserve the orientation of
  // both sides, even when several garment layers contact one knee.
  if(abs(bend)>.0001) {
   float dx=(folds(pos+vec3(.004,0.,0.),clr.a)-folds(pos-vec3(.004,0.,0.),clr.a))/.008;
   float dy=(folds(pos+vec3(0.,.004,0.),clr.a)-folds(pos-vec3(0.,.004,0.),clr.a))/.008;
   NORMAL=normalize(NORMAL-vec3(clamp(vec2(dx,dy),vec2(-1.1),vec2(1.1)),0.)*NORMAL.z);
  }
 }
}
void fragment(){
 int kind=int(round(255.*clr.a));
 vec3 rgb=pow(clr.rgb,vec3(2.13));
 vec2 uv=pos.xy+pos.z*vec2(.69,.45);
 vec4 tex=texture(pattern,uv*1.8);
 float nap=(tex.g-.5)*.3+(tex.b-.5)*.27;
 float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.8);
 float soft=kind==4?1.:0.;
 float hide=kind==6?1.:0.;
 float trim=kind==1?1.:0.;
 float weave=.017*sin(uv.y*1090.)*sin(uv.x*870.)*(1.-smoothstep(.001,.004,length(fwidth(uv))));
 vec3 base=rgb*(.99+nap*(.54+.25*soft)+weave);
 float sheen=pow(max(0.,abs(dot(NORMAL,normalize(vec3(.42,.51,.84))))),12.);
 vec3 glint=vec3(.84,.91,1.)*((.024*soft+.072*hide+.107*trim)*rim+(.044*hide+.14*trim)*sheen);
 ALBEDO=base*.81;
 EMISSION=base*.32+glint;
 METALLIC=.55*trim+.09*hide;
 ROUGHNESS=clamp(.59+.22*soft-.27*trim-.22*hide+nap*.38,.22,.98);
 SPECULAR=.32+.15*hide+.24*trim;
 if(kind==8){
  // Diffuse bounce below the chin. No fabric pattern on the neck.
  float occlusion=1.-.31*smoothstep(.497,.566,pos.y);
  float light=dot(normalize(NORMAL),normalize((VIEW_MATRIX*vec4(-.77,.69,.49,0.)).xyz));
  float edge=1.-smoothstep(.493,.523,pos.y);
  float tendon=exp(-pow(abs((abs(pos.x)-.019-.38*(pos.y-.518))/.008),2.));
  vec3 neck=rgb*(occlusion-.125*edge+.057*tendon)*(.752+.32*smoothstep(-.66,.84,light));
  ALBEDO=neck*.71;
  EMISSION=neck*.30;
  SPECULAR=.155;
  ROUGHNESS=.72;
 }
 if(kind>=11 && kind<=15) {
  vec3 N=normalize(NORMAL);
  vec3 R=normalize((INV_VIEW_MATRIX*vec4(reflect(-VIEW,N),0.)).xyz);
  float softbox=pow(clamp(dot(R,normalize(vec3(.78,.46,.12))),0.,1.),4.);
  float diffuse_edge=pow(1.-clamp(abs(dot(VIEW,N)),.0,1.),2.6);
  vec3 ink=pow(clr.rgb,vec3(2.22));
  if(kind==11) {
   // Low sheen wool serge, with a diagonal weave fading at a distance.
   float twill=1.-smoothstep(.0008,.00337,length(fwidth(uv)));
   float threads=sin(dot(uv,vec2(1632.,943.)))*.049*twill;
   // Preserve blue-black mids across the coat. Soft directional fill gives
   // low-contrast darts and pressed seams a readable edge against the sleeve.
   vec3 cloth_n=normalize((INV_VIEW_MATRIX*vec4(N,0.)).xyz);
   float facing=smoothstep(-.65,.85,dot(cloth_n,normalize(vec3(.85,.59,.64))));
   float nap_sheen=pow(max(.0,dot(cloth_n,normalize(vec3(-.85,.53,.16)))),3.);
   float shadow=.74+.54*facing;
   ALBEDO=ink*(.93+nap*.56+threads)*shadow;
   EMISSION=ink*(.64*shadow+.43*nap_sheen)+vec3(.022,.024,.031)*diffuse_edge+
    vec3(.009,.009,.011)*softbox;
   METALLIC=.0;
   SPECULAR=.223;
   ROUGHNESS=.73+nap*.229;
  }else if(kind==15) {
   ALBEDO=ink*.71;
   EMISSION=ink*.215;
   METALLIC=.0;SPECULAR=.17;ROUGHNESS=.70;
  }else {
   // Soft environment streaks in the curved boot. These also work on
   // mobile without reflection probes, and track the ankle in motion.
   // Curved reflections follow the world rather than the camera. Preserve
   // a warm sunset, cooler sky and dark waterline even without a cubemap.
   float sky=smoothstep(-.19,.57,R.y);
   float strip=pow(max(.0,dot(R,normalize(vec3(.74,.22,.81)))),15.);
   float second=pow(max(.0,dot(R,normalize(vec3(-.82,.16,.29)))),34.);
   float horizon=exp(-pow(abs(R.y-.109)*6.9,2.));
   float crown=smoothstep(.47,.94,R.y);
   vec3 sunset=vec3(1.,.748,.531)*second;
   vec3 window=vec3(.747,.798,.983)*strip;
   float grain=(texture(pattern,uv*6.2).b-.5)*.136;
   if(kind==13) {
    // Brushed champagne brass with a narrow reflection on rounded rims.
    vec3 gleam=vec3(.939,.743,.513);
    ALBEDO=ink*.797;
    EMISSION=ink*(.219+.24*sky+.28*softbox+grain)+
     gleam*(.23*diffuse_edge+.121*horizon+.385*second+.289*crown);
    ROUGHNESS=clamp(.32+nap*.18+grain,.204,.52);
    METALLIC=.72;SPECULAR=.53;
   }else {
    // The toe is burnished, whereas the shaft is softer calfskin. Avoid
    // repeated vertical white lines along the shaft when turning.
    float toe=smoothstep(.057,.178,-pos.z)*smoothstep(.344,.431,-pos.y);
    float polish=kind==14?.78+.29*toe:.33;
    float edging=pow(1.-clamp(abs(dot(VIEW,N)),.0,1.),3.8);
    vec3 gloss=vec3(.017,.019,.024)*sky+vec3(.017,.016,.017)*horizon+
     vec3(.632,.711,.879)*(.121*edging+.047*crown)+.112*window+.153*sunset;
    ALBEDO=ink*.82;
    EMISSION=ink*.338+gloss*polish*(.917+nap*.206+grain);
    ROUGHNESS=clamp((kind==14?.313-.063*toe:.397)+nap*.16+grain,.197,.556);
    METALLIC=.046;SPECULAR=.403;
   }
  }
 }
 if(plain_cloth) {
  vec2 p=(pos.xy+pos.z*vec2(.712,.61))*1.8;
  vec4 noise=texture(pattern,p*.25);
  vec4 fine=texture(pattern,p*1.47);
  float g=(fine.g-.5)*.26+(noise.a-.5)*.43+(noise.b-.5)*.23;
  ALBEDO=pow(clr.rgb,vec3(2.1))*(1.+g)*(1.+.63*g*trim);
  EMISSION=ALBEDO*.054;
  METALLIC=.03+.45*trim;
  ROUGHNESS=.57+trim*(-.27+g*.32);
  SPECULAR=.5;
 }
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.55));
 EMISSION=pow(max(EMISSION,vec3(.0)),vec3(.59))*.69;
 // Keep fine dark seams visible in the strongly backlit sunset.
 if(kind==11 || kind==12 || kind==14) {
  EMISSION=EMISSION*1.16+pow(clr.rgb,vec3(.89))*.208;
 }else if(kind==13) {
  EMISSION*=1.19;
 }
#endif
}
