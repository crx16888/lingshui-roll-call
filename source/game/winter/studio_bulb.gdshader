shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled, blend_add;
varying vec4 tint;
void vertex(){
    vec3 right=INV_VIEW_MATRIX[0].xyz;
    vec3 up=INV_VIEW_MATRIX[1].xyz;
    vec3 p=MODEL_MATRIX[3].xyz;
    float size=length(MODEL_MATRIX[0].xyz);
    p+=(right*VERTEX.x+up*VERTEX.y)*size;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
    tint=COLOR;
}
void fragment(){
    float d=length(UV-.5)*2.;
    float a=(1.-smoothstep(.77,.99,d))*(.127*exp(-4.5*d)+.55*exp(-14.*d));
    ALBEDO=tint.rgb*2.4;
    ALPHA=a;
}
