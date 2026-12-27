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
float folds(vec3 p) {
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
  float bend=folds(pos);
  VERTEX.z+=bend;
  if(walking_layer==3) {
   // Let the back edge trail the hips. Keep the contrasting lining on the
   // inside of the vent, where its edge is only four millimetres deep.
   float hem=smoothstep(.089,.53,-pos.y);
   float back=smoothstep(.0,.14,pos.z)*hem;
   VERTEX.z+=back*(.024*walk_weight+.013*trail.x);
   VERTEX.y+=back*(.01*walk_weight+.007*trail.y);
   VERTEX.x+=hem*.009*trail.y;
   if(clr.r>1.74*clr.g && clr.r>1.49*clr.b) {
    VERTEX.z-=sign(pos.z)*.005*hem*walk_weight;
   }
  }
  // Inverse transpose for z'=z+d(x,y,z). Preserve the orientation of
  // both sides, even when several garment layers contact one knee.
  if(abs(bend)>.0001) {
   float dx=(folds(pos+vec3(.004,0.,0.))-folds(pos-vec3(.004,0.,0.)))/.008;
   float dy=(folds(pos+vec3(0.,.004,0.))-folds(pos-vec3(0.,.004,0.)))/.008;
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
#endif
}
