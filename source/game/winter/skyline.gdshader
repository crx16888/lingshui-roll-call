shader_type sky;
uniform bool midnight=false;
uniform sampler2D cloud : filter_linear_mipmap, repeat_enable;
void sky(){
 vec3 p=normalize(EYEDIR);
 float t=pow(clamp(p.y,.0,1.),.58);
 vec2 uv=p.xz/max(p.y+.27,.17);
 vec3 bottom=midnight?vec3(.19,.274,.385):vec3(.95,.746,.546);
 vec3 top=midnight?vec3(.022,.05,.098):vec3(.128,.276,.464);
 float layers=texture(cloud,uv*.048).g*.43+texture(cloud,uv*.12).r*.16;
 vec3 c=mix(bottom,top,t);
 c+=vec3(.9,1.,1.)*(layers-.29)*(midnight?.29:.63);
 float d=max(.0,dot(p,normalize(vec3(-.46,.158,.83))));
 c+=pow(d,14.)*(midnight?vec3(.019,.043,.07):vec3(1.1,.46,.23));
 c+=smoothstep(.99949,.99965,d)*(midnight?vec3(1.4,1.65,1.85):vec3(4.,2.5,1.1));
 if(p.y<.0)c=mix(bottom,top,smoothstep(.0,.53,-p.y));
 COLOR=max(c,vec3(.002));
}
