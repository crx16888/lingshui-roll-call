shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform bool night;
varying vec2 world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float fill(float p,float e){return 1.-smoothstep(e,e+max(fwidth(p),.008),abs(p));}
float along(float p,float spacing,float width){return fill((fract(p/spacing)-.5)*spacing,width);}
void fragment(){
 vec2 p=UV;
 float x=abs(p.x),s=p.y;
 vec4 fleck=texture(grain,world*.49)-.5;
 vec4 haze=texture(grain,world*.038)-.5;
 float grit=fleck.g*.46+.4*haze.r+haze.b*.55+.24*fleck.b;
 float irregular=haze.b+.6*haze.g+fleck.a*.35;
 float clear=fill(x,4.36);
 float gutter=fill(x-4.29,.19);
 float near=1.-smoothstep(16.,61.,length(VERTEX));
 float road=step(32.,s);
 float line=fill(x,.052)*.88;
 float white=fill(x-3.76,.066);
 float cross=max(max(fill(s-42.,2.3),fill(s-141.,2.5)),max(fill(s-201.,2.1),fill(s-314.,2.3)));
 white+=cross*along(p.x+.235,.96,.25)*fill(x,3.72);
 vec3 lane=mix(vec3(.058,.076,.096),vec3(.71,.44,.12),line*road);
 lane=mix(lane,vec3(.75,.75,.65),clamp(white*road,0.,1.)*clamp(.52+1.13*grit,.16,.84));
 float tile=min(1.,along(s,.8,.013)+along(x,.55,.014));
 vec3 pavement=mix(vec3(.24,.22,.202),vec3(.128,.14,.143),tile*near);
 float tactile=fill(x-6.48,.21);
 pavement=mix(pavement,vec3(.68,.401,.139),tactile*(.74-.31*along(x,.064,.012)*near));
 float pp=x+irregular*.28;
 float slush=max(max(fill(pp-4.86,.58),fill(pp-4.3,.3)),fill(pp-9.5,.94));
 float trail=max(fill(pp-1.25,.22),fill(pp-2.7,.20));
 float road_snow=(1.-clear)*(1.-.92*fill(pp-6.88,1.46));
 float snow=smoothstep(.43,.94,slush*.84+road_snow*.61+max(0.,irregular)*.32+(.34+grit*.75)*clear-.45*trail);
 float ice=smoothstep(.18,.78,.29-haze.r*1.16+.41*grit+.31*trail);
 float wear=.17*trail+.3*gutter+.11*along(s,1.1,.05)*gutter;
 vec3 raw=mix(pavement,lane,clear);
 raw*=clamp(1.+grit*.66-wear-.2*ice,.32,1.41);
 ALBEDO=mix(raw,vec3(.68,.775,.86)*(.93+.34*grit),snow);
 ROUGHNESS=mix(.78-.46*ice,.92,snow);
 METALLIC=.09*ice;
 NORMAL_MAP=vec3(.5+vec2(fleck.b,fleck.a)*.10,.98);
 float glow=fill(p.x-3.56,1.9)*along(s+1.4,18.,1.9);
 EMISSION=vec3(.94,.48,.21)*(.013*glow+.006*ice);
}
