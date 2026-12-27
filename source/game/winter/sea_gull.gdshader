shader_type spatial;
render_mode unshaded,cull_disabled;
varying float sunlit;

void vertex(){
 vec3 q=VERTEX;
 vec4 spec=INSTANCE_CUSTOM;
 float t=TIME;
 float phase=spec.r*6.2831853;
 float distance0=spec.g*59.+15.;
 float radius=spec.b*46.+12.;
 float path=phase+t*(3.6+spec.a*2.4)/radius;
 float tailbeat=t*(11.1+spec.r*3.9)+phase;
 float flapping=smoothstep(.31,.811,sin(path*3.+phase));
 float x=abs(q.x);
 float upper=max(.0,min(x,.388)-.064);
 float lower=max(.0,x-.388);
 float arm=sin(tailbeat)*.774*flapping+.247;
 float feather=sin(tailbeat-.661)*.984*flapping-.133;
 q.x=sign(q.x)*(min(x,.064)+upper*cos(arm)+lower*cos(feather));
 q.y+=upper*sin(arm)+lower*sin(feather);
 float bank=.32*(sin(path+.3*phase)*.65+.32)-.085;
 q.xy=mat2(vec2(cos(bank),sin(bank)),vec2(-sin(bank),cos(bank)))*q.xy;
 sunlit=.68+sin(path+phase)*.266+.29*arm;
 vec2 head=normalize(vec2(cos(path),-.502*sin(path)));
 q*=.857+spec.a*.671;
 q.xz=mat2(vec2(head.y,-head.x),head)*q.xz;
 q.x+=radius*sin(path);
 q.y+=spec.a*distance0*.206 +2.87+sin(path*2.+phase)*1.4+.049*sin(tailbeat)*flapping;
 q.z+=radius*.502*(cos(path)-1.)-distance0;
 VERTEX=q;
}
void fragment(){
 vec3 col=COLOR.rgb*sunlit;
 ALBEDO=OUTPUT_IS_SRGB?sqrt(col):col;
}
