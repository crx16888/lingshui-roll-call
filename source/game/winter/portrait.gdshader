shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D faces : source_color,filter_linear_mipmap,repeat_disable;
uniform float blink=0.0;
uniform float breath=0.0;
uniform float smile=0.0;
uniform vec3 complexion : source_color = vec3(.91,.72,.60);
uniform vec2 glance=vec2(0.);
uniform float detail=.5;
uniform float shade=1.;
varying vec3 skinpos;
varying vec2 atlas;
void vertex(){
 vec4 code=round(CUSTOM0*255.0);
 atlas=vec2(dot(code.rg,vec2(1.,256.)),dot(code.ba,vec2(1.,256.)))/65535.;
 vec3 p=VERTEX*1000.;
 float x=abs(p.x);
 float front=1.-smoothstep(-58.,-42.,p.z);
 // Contract both lids towards the eyelash line, keeping the eyebrows stationary.
 float lid=front*(1.-smoothstep(14.,23.,abs(x-31.)))*(1.-smoothstep(6.2,13.6,abs(p.y-7.)));
 float pull=(5.5+.085*(x-31.)-p.y)*lid*blink;
 float near_mouth=front*(1.-smoothstep(12.,25.,x));
 float jaw=near_mouth*(1.-smoothstep(-63.4,-62.6,p.y))*smoothstep(-103.,-69.,p.y);
 p.y+=pull + smile*1.63*front*exp(-.008*pow(abs(x-21.),2.)-.006*pow(abs(p.y+63.),2.)) - 3.1*breath*jaw;
 p.z-=.07*abs(pull)-.67*jaw*breath;
 VERTEX=p*.001;
 skinpos=p;
}
void fragment(){
 float a=abs(skinpos.x);
 float plane=1.-smoothstep(-55.,-14.,skinpos.z);
 float mask=plane*(1.-smoothstep(64.,71.,a))*(1.-smoothstep(87.,101.,skinpos.y))*smoothstep(-106.,-103.,skinpos.y);
 float iris=(1.-smoothstep(5.,12.,abs(skinpos.y-7.)))*(1.-smoothstep(6.,17.,abs(a-30.)))*plane;
 vec2 offset=glance*vec2(.018,-.014)*detail*iris;
 vec3 c=texture(faces,atlas-offset).rgb, side=complexion;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 c=pow(max(c,vec3(0.)),vec3(2.2));
 side=pow(side,vec3(2.2));
#endif
 c=mix(side,c,mask);
 float eyes=(1.-smoothstep(4.,8.,abs(skinpos.y-7.)))*(1.-smoothstep(12.,17.,abs(a-31.)))*plane;
 float inside=(1.-smoothstep(12.,21.,a))*(1.-smoothstep(.35,1.35,abs(skinpos.y+63.+1.7*breath)))*plane*breath;
 c=mix(c,vec3(.082,.009,.013),inside);
 float fres=pow(max(0.,1.-abs(dot(VIEW,NORMAL))),2.);
 float bounce=clamp(.55+.39*NORMAL.x+.08*NORMAL.y,.0,1.);
 float warm=.5+.5*sin(skinpos.x*.24+skinpos.y*.33);
 float cheek=exp(-.002*pow(abs(a-42.),2.)-.002*pow(abs(skinpos.y+20.),2.))*plane;
 vec3 tint=mix(vec3(.90,.873,.887),vec3(1.03,.972,.923),bounce)*shade;
 c*=mix(vec3(1.),vec3(1.028,.927,.926),cheek*.55);
 float shade_chin=mix(.73,1.,smoothstep(-103.,-78.,skinpos.y));
 c*=shade_chin*(.993+.014*warm);
 c=mix(c,c*vec3(.91,.9,.93),smoothstep(79.,90.,skinpos.y)*.8);

 ALBEDO=c*.594*tint;
 ROUGHNESS=mix(.69,.28,eyes);
 SPECULAR=.24+eyes*.14;
 EMISSION=c*tint*(.407+fres*.084)+fres*.011*vec3(1.,.5,.28);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.71))*.73;
#endif
}
