shader_type spatial;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec3 pos;
varying vec3 norm;
void vertex(){
 pos=VERTEX;
 norm=NORMAL;
}
void fragment(){
 vec2 uv=(abs(norm.x)>.58?pos.zy:pos.xy)*vec2(2.1,.35);
 float rough=texture(grain,uv).r-.5;
 float fine=texture(grain,uv*4.).g-.5;
 float moss=texture(grain,pos.xz*.45+pos.y*.23).r;
 vec3 col=mix(vec3(.062,.035,.02),vec3(.196,.132,.09),moss);
 float paint=1.-smoothstep(.985,1.026,pos.y+rough*.077);
 col=mix(col,vec3(.49,.454,.388),paint*(.59+moss*.4));
 col*=.61+.39*smoothstep(.0,.5,pos.y);
 ALBEDO=col*.52*max(.31,1.+rough*1.2+fine*.57);
 ROUGHNESS=.97;
}
