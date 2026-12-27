shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D pat : repeat_enable,filter_linear_mipmap;
uniform bool desk = false;
uniform bool night = false;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }

float square(vec2 d,vec2 extent,float r){
    return 1.-smoothstep(.0,r,length(max(abs(d)-extent,vec2(0.))));
}
float desk_ao(vec2 p){
    bool study=p.x<0.;
    float wall=min(7.34-abs(abs(p.x)-18.36),4.78-abs(p.y+6.12));
    vec2 step_grid=study?vec2(3.783,4.136):vec2(1.90,2.863);
    vec2 g=(vec2(abs(p.x),-p.y)-(study?vec2(14.612,3.8):vec2(14.64,3.325)));
    vec2 off=abs(g-clamp(round(g/step_grid),vec2(0.),study?vec2(2.,1.):vec2(4.,2.))*step_grid);
    vec2 ext=study?vec2(.514,1.149):vec2(.237,.915);
    vec2 chair=off-(study?vec2(.927,.593):vec2(.611,.495));
    if(!study){
        float n=clamp(round((g.x+.611)/1.90),.0,4.);
        chair.x=g.x+.611-n*1.90;
    }
    float top=square(off,ext,.68)*.38;
    float legs=square(chair,vec2(.183,.182),.385)*.35;
    vec2 feet=abs(off-ext);
    if(!study){feet.y=abs(abs(off.y-.495)-.418);}
    float dark=min(length(feet),length(abs(chair)-vec2(.164,.214)));
    float light=1.-smoothstep(.01,.14,dark);
    float edge=max(.0,1.-smoothstep(.0,.72,wall));
    float platform=study?.0:square(p-vec2(24.212,-6.193),vec2(.273,1.264),.56);
    return (1.-max(top,legs))*(1.-edge*.52)*(1.-light*.39)*(1.-platform*.6);
}
void fragment(){
    vec2 p=wp.xz;
    vec2 grain=desk?p.yx:p.xy;
    vec2 uv=grain*vec2(.62,6.85);
    float g=texture(pat,uv*.41).r-.5;
    uv.y+=g*.8;
    float f=texture(pat,uv).g-.5;
    float detail=texture(pat,uv*3.67).r-.5;
    float ring=sin(uv.y*15.+f*8.)*.058;
    vec3 pigment=desk?vec3(.287,.111,.044):vec3(.179,.136,.092);
    float base=1.+f*.211+detail*.188+g*.192+ring;
    if(!desk) {
        // Staggered long planks with filtered 6mm joints.
        vec2 u=p*vec2(.271,3.02);
        u.x+=mod(floor(u.y),2.)*.337;
        float color=fract(sin(dot(floor(u),vec2(27.173,51.3)))*527.741);
        vec2 dist=abs(fract(u+.5)-.5);
        vec2 texel=fwidth(p)*vec2(.271,3.02);
        vec2 seams=1.-smoothstep(vec2(0.),max(texel,vec2(.0015,.013)),dist);
        float k=max(seams.x,seams.y);
        base*=1.+color*.16-k*.41;
        base*=desk_ao(p);
    } else {
        vec2 edge=abs(p-vec2(16.54,-3.325));
        float inner=abs(edge.y-.495);
        float rim=max(edge.x/.3325,inner/.49);
        base*=1.+smoothstep(.938,1.,rim+detail*.096)*.36;
        base*=1.-square(p-vec2(16.553,-3.779),vec2(.155,.216),.067)*.68;
        base*=1.-square(p-vec2(16.725,-3.434),vec2(.047,.13),.04)*.44;
    }
    ALBEDO=pigment*base;
    ROUGHNESS=(desk?.425:.499)+g*.095;
    SPECULAR=.268;
    #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.54));
    #endif
}
