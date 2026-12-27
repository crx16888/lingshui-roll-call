shader_type spatial;
// Rough granite setts and dry leaves swept toward both kerbs.
uniform sampler2D foliage : repeat_enable,filter_linear_mipmap;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec2 xz;
void vertex(){xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=xz;
 float n=texture(grain,p*.11).r-.5;
 float m=texture(grain,p*.71).g-.5;
 vec3 grit=texture(grain,p*3.6).rgb-.5;
 float edge=abs(p.x);
 vec2 tile=p*vec2(2.18,3.8);
 bool trim=edge>3.06;
 if(trim)tile=p*vec2(8.819,2.72);
 tile.x+=.5*mod(floor(tile.y),2.);
 vec2 f=fract(tile)-.5;
 vec2 line=(.5-abs(f))/max(fwidth(tile),vec2(.0001));
 float joint=1.-smoothstep(.03,1.23,min(line.x,line.y));
 float salt=fract(sin(dot(floor(tile),vec2(12.9898,78.233)))*43758.541);
 vec3 stone=mix(vec3(.221,.218,.198),vec3(.321,.297,.251),salt);
 if(trim) stone=mix(vec3(.17,.101,.074),vec3(.314,.195,.141),salt);
 if(edge>3.402)stone=mix(vec3(.082,.102,.032),vec3(.135,.154,.049),.5+2.*m);
 stone*=1.+grit.r*.24+m*.284+n*.26-joint*.32;
 vec3 mask=texture(foliage,p*.385).rgb;
 vec3 dense=texture(foliage,p.yx*vec2(.387,-.417)+vec2(.322,.188)).rgb;
 float kerb=1.-smoothstep(3.8,5.31,edge);
 float amount=smoothstep(.7,3.58,edge+.21+n*2.8+m*1.41)*(.14+.86*kerb);
 float weight=amount+m*.15+n*.16;
 float paint=step(.58,mask.r)*step(1.,weight+mask.g*.48+mask.b*.25);
 if(dense.r>.57&&weight+dense.b*.24>1.001){
  mask=dense;
  paint=1.;
 }
 vec3 leaf=mix(vec3(.386,.084,.013),vec3(.97,.61,.09),mask.g)*(.56+.5*mask.b);
 float contact=1.-.32*exp(-abs(edge-3.4)*4.1);
 vec2 left=abs(p-vec2(-2.1,9.8))-vec2(.32,1.);
 vec2 right=abs(p-vec2(2.85,3.6))-vec2(.68,.93);
 float shade=1.-.77*exp(-4.*min(length(max(left,vec2(0.))),length(max(right,vec2(0.)))));
 shade*=1.-.63*exp(-2.9*distance(p,vec2(0.,-1.247)));
 vec2 bike1=abs(p-vec2(2.85,11.24))-vec2(.063,.733);
 vec2 bike2=abs(p-vec2(-2.82,-1.23))-vec2(.063,.733);
 shade*=1.-.44*exp(-4.9*min(length(max(bike1,vec2(0.))),length(max(bike2,vec2(0.)))));
 vec2 shadow=p+vec2(sin(TIME*.71+p.x*.35)*.036,0.);
 float dapple=texture(grain,shadow*vec2(.198,.158)).a;
 float patches=texture(grain,shadow*vec2(.11,.046)).r;
 vec3 tint=mix(vec3(.333,.378,.58),vec3(1.11,1.05,.92),smoothstep(.429,.649,patches*.65+dapple*.34+.147*m));
 vec3 surface=mix(stone,leaf,paint);
 ALBEDO=surface*contact*tint*shade*(.925-.476*smoothstep(3.84,5.2,edge));
 ROUGHNESS=.82-.18*paint;
 SPECULAR=.28;
}
