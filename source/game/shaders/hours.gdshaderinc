// Noon, low sun and evening use a shared baked occlusion atlas.
// Light heads are a separate instanced level. This is their indirect falloff.
uniform vec2 twilight=vec2(0.);
uniform sampler2D lumen : repeat_disable,filter_linear_mipmap;
uniform float hand_lamp=0.;
uniform float discharge=0.;

vec3 path_light(vec3 p){
 vec3 l=texture(lumen,p.xz/2048.+.5).rgb;
 return (vec3(.94,.462,.154)*l.r+vec3(.56,.723,.831)*l.g+.22*l.b)*1.39;
}
float handlight(vec3 pos,vec3 center,vec3 to_camera,float dist) {
 float axis=max(0.,dot(to_camera,center));
 float f=smoothstep(.92,.978,axis);
 float range=1.-smoothstep(3.4,23.,dist);
 return ((.26+.43*pow(axis,82.))*f*hand_lamp+discharge*max(0.,1.-dist*.16)*2.52)*range;
}
float window_id(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1623,.1811,.1017));
 a+=dot(a,a.zyx+23.72);
 return fract((a.x+a.y)*a.z);
}
vec3 after_dark(vec3 p,vec3 n,vec3 eye,float d){
 float end=1.-smoothstep(570.,1370.,d);
 vec2 cell=vec2(dot(p.xz,vec2(abs(n.z),abs(n.x))+.022)+.49,p.y+.47)/vec2(3.16,3.34);
 float r=window_id(floor(cell)+floor(p.x*.02+p.z*.01));
 float lit=smoothstep(.46,.57,r);
 float vinyl=fract(cell.y);
 float blinds=.84+.07*sin(p.y*31.)*(1.-smoothstep(18.,90.,d))+.10*smoothstep(.47,.68,vinyl);
 vec3 col=mix(vec3(1.,.515,.237),vec3(.41,.668,.836),smoothstep(.8,.9,r));
 return col*(1.05*r+.086)*blinds*lit*end*(.67+.37*clamp(dot(n,eye),.0,1.));
}
