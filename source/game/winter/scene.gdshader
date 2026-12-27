shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool glass=false;
uniform bool night=false;
varying vec3 wp;
varying vec3 wn;
varying vec4 info;
varying vec4 tint;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 info=INSTANCE_CUSTOM;
 tint=COLOR;
}
void fragment(){
 vec3 n=abs(normalize(wn));
 vec2 p=n.y>.65?wp.xz:(n.x>.65?wp.zy:wp.xy);
 vec3 c=tint.rgb;
 float k=floor(info.x*16.+.25);
 float g=texture(grain,p*.67).r-.49;
 float f=texture(grain,p*3.92).g-.49;
 float a=clamp(wp.y*2.5,0.,1.);
 float r=.8;
 float metal=0.;
 float em=0.;
 float noise=.06*g+.085*f;
 if(k==1.){
  float w=texture(grain,p*vec2(.34,4.3)+g*.045).r;
  noise+=(w-.5)*.33+.027*sin(p.y*125.+w*6.);
  r=.48;
 }else if(k==2.){r=.355;metal=.57;noise+=.07*f;}
 else if(k==3.){r=.29;}
 else if(k==4.){r=.16;metal=.18;}
 else if(k==5.){r=.83;}
 else if(k==6.){
  noise+=clamp(g,-.41,.43)*.21;
  c*=vec3(.91,.964,1.08);r=.76;
 }else if(k==7.){em=night?1.64:1.12;r=.52;}
 else if(k==8.||k==12.){
  vec2 grid=p*(k==8.?vec2(1.25):vec2(3.33,7.6));
  if(k==12.)grid.x+=mod(floor(grid.y),2.)*.5;
  vec2 q=abs(fract(grid+.5)-.5)/max(fwidth(grid),vec2(.00001));
  float joint=1.-smoothstep(.0,k==8.?1.3:1.85,min(q.x,q.y));
  noise+=.069*fract(sin(dot(floor(grid),vec2(82.,47.)))*381.4)-joint*(k==8.?.33:.48);
  r=k==8.?.38:.89;
 }else if(k==9.){noise+=.13*g+.045*f;}
 else if(k==10.){noise+=.2*f+.17*g;r=.56;}
 else if(k==11.){noise+=.19*f;r=.95;}
 c*=max(.33,1.+noise);
 float ao=mix(.64,1.,a);
 if(n.y>.66)ao=1.;
 ALBEDO=c*ao;
 ROUGHNESS=r;
 METALLIC=metal;
 SPECULAR=.33;
 EMISSION=c*em;
}
