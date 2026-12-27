shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D pat: repeat_enable,filter_linear_mipmap;
void fragment(){
 vec2 p=UV * vec2(6.184,1.756);
 vec2 wobble=texture(pat,p*.71).rb-.5;
 vec2 lift=p+vec2(.06,.055)*wobble;
 float fibre=texture(pat,lift*vec2(.65,10.7)).r;
 float chalk=texture(pat,lift*vec2(3.42,1.49)).g;
 float dust=texture(pat,p*22.).b;
 float sweep=pow(abs(sin(p.x*1.53+p.y*3.87+wobble.x*.79)),8.);
 float marks=sweep*.022 + fibre*.014 + chalk*.013;
 float rim=1.-smoothstep(.0,.24,abs(UV.y-1.));
 ALBEDO=vec3(.011,.038,.035)+vec3(.74,.83,.77)*((marks + rim*.016)*(.45+dust));
 ROUGHNESS=.87;
 SPECULAR=.16;
}
