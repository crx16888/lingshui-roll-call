shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 roof[12];
uniform int covers;
uniform vec3 foot;
uniform float clock;
varying float strength;
void vertex(){
 vec3 s=INSTANCE_CUSTOM.xyz;
 float r=INSTANCE_CUSTOM.w;
 vec3 base=vec3((s.x-.5)*39.,s.y*12.,(s.z-.5)*39.);
 vec3 pos=base+vec3(clock*.73+sin(clock*1.02+s.x*43.)*.51,-clock*(r*.71+.67),sin(s.z*18.+clock*.92+r*10.)*.56);
 vec2 rel=mod(pos.xz-foot.xz+19.5,vec2(39.))-19.5;
 pos.xz=foot.xz+rel;
 pos.y=mod(pos.y,12.)-.14;
 float d=length(rel);
 float fade=smoothstep(.5,2.4,d)*(1.-smoothstep(14.,19.3,d))*smoothstep(.0,.32,pos.y);
 for(int j=0;j<12;j++){
  if(j>=covers)break;
  vec4 rect=roof[j];
  if(all(lessThan(abs(pos.xz-rect.xy),rect.zw)))fade=0.;
 }
 float sze=.014+.032*r;
 vec3 right=INV_VIEW_MATRIX[0].xyz;
 vec3 up=INV_VIEW_MATRIX[1].xyz;
 vec3 p=pos+right*(VERTEX.x+.22*VERTEX.y)*sze+up*VERTEX.y*sze*1.44;
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
 strength=fade*(.27+.54*r);
}
void fragment(){
 float opacity=strength*(1.-smoothstep(.19,.5,length(UV-.5)));
 ALBEDO=vec3(.9,.965,1.);
 ALPHA=opacity;
}
