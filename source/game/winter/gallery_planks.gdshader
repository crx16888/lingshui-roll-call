shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec2 p;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float seed(vec2 id){
 vec3 k=fract(id.xyx*vec3(.132,.178,.171));
 k+=dot(k,k.yxz+28.883);
 return fract(k.x*(k.z+k.y));
}
void fragment(){
 vec2 uv=p;
 float edge=abs(uv.x)-20.25;
 if(edge>.0||uv.y<.43||uv.y>15.4)uv=uv.yx;
 vec2 board=uv*vec2(.387,4.9);
 board.x+=floor(board.y)*.47;
 vec2 id=floor(board);
 float dice=seed(id);
 vec2 v=fract(board);
 vec2 screen=max(fwidth(board),vec2(.00001));
 vec2 separation=min(v,1.-v);
 vec2 line=smoothstep(vec2(.0),max(vec2(.0013,.013),screen*1.16),separation);
 float joint=min(line.x,line.y);
 vec2 q=uv*vec2(.033,.281)+vec2(.63,.037)*dice;
 vec2 offset=vec2(.0,texture(grain,q*.56).r*.033);
 vec4 veins=texture(grain,q+offset);
 vec4 thin=texture(grain,q*vec2(1.93,1.657)+offset);
 vec3 oak=mix(vec3(.125,.052,.039),vec3(.339,.176,.102),dice*.59+.22);
 oak*=.62+.377*veins.r+.28*veins.a+.16*thin.g;
 oak*=.464+.536*joint;
 vec2 pin=(separation-vec2(.02,.211))*vec2(2.586,.204);
 float bolt=1.-smoothstep(.004,.008+min(.003,screen.y*.032),length(pin));
 oak=mix(oak,vec3(.039,.021,.035),bolt);
 float wax=clamp(.35+veins.r*.475+.11*thin.a,.0,1.);
 oak*=.77+.23*min(1.,length(vec2(edge,-min(p.y,16.-p.y))));
 ALBEDO=OUTPUT_IS_SRGB?sqrt(oak):oak;
 ROUGHNESS=.33+wax*.37+.16*(1.-joint);
 METALLIC=bolt*.81;
 SPECULAR=.377;
}
