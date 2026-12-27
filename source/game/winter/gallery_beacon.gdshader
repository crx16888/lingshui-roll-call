shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
varying float glow;
varying vec3 axis;
void vertex(){
 float t=TIME*.642;
 vec3 q=VERTEX;
 mat2 turn=mat2(vec2(cos(t),sin(t)),vec2(-sin(t),cos(t)));
 vec3 radial=normalize(vec3(0.,q.yz));
 radial.xz=turn*radial.xz;
 q.xz=turn*q.xz;
 VERTEX=q;
 // Rotate smooth radial normals with the lens. Feather the beam silhouette.
 NORMAL=radial;
 axis=mat3(MODELVIEW_MATRIX)*vec3(cos(t),.0,sin(t));
 glow=.47+.48*pow(max(.0,sin(t)),4.);
}
void fragment(){
 float falloff=pow(max(0.,1.-UV.x),2.);
 float axial=abs(dot(VIEW,axis));
 float body=abs(dot(NORMAL,VIEW));
 float density=.057+.943*smoothstep(.035,.787,body/max(.1,length(cross(VIEW,axis))));
 ALBEDO=vec3(1.62,.982,.603);
 ALPHA=glow*falloff*.175*mix(density,.58,smoothstep(.94,1.,axial));
}
