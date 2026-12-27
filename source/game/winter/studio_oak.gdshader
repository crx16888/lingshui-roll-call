shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D pat : repeat_enable, filter_linear_mipmap;
uniform bool carpet=false;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float box(vec2 d,vec2 size,float r){
    return 1.-smoothstep(.0,r,length(max(abs(d)-size,vec2(.0))));
}
void fragment(){
    vec2 pos=p.xz;
    vec2 u=pos*vec2(.31,3.85);
    float n=texture(pat,u*.538).r-.5;
    float grain=texture(pat,u+vec2(.0,.32*n)).r-.5;
    float wear=texture(pat,pos*3.5).g-.5;
    u.x+=mod(floor(u.y),3.)*.342;
    vec2 grid=abs(fract(u+.5)-.5);
    vec2 seams=1.-smoothstep(vec2(0.),max(fwidth(pos)*vec2(.31,3.85),vec2(.0012,.011)),grid);
    float k=max(seams.x,seams.y);
    float random=fract(sin(dot(floor(u),vec2(51.71,6.81)))*416.7);
    float dark=1.-.58*box(pos-vec2(-4.27,-.136),vec2(2.23,.658),.64);
    dark*=1.-.59*box(pos-vec2(-4.24,-5.62),vec2(1.73,.55),.66);
    dark*=1.-.69*box(pos-vec2(.35,.774),vec2(.618,.41),.39);
    dark*=1.-.51*box(pos-vec2(-8.81,-7.883),vec2(1.701,.415),.46);
    dark*=1.-.295*box(pos-vec2(6.,1.6),vec2(.31,.26),.4);
    float wall=carpet?min(6.57-abs(pos.x+4.42),3.36-abs(pos.y+5.62)):min(10.917-abs(pos.x),4.71-abs(pos.y-2.46));
    dark*=mix(.52,1.,smoothstep(-.16,.74,wall));
    vec3 tint=vec3(.201,.094,.052);
    float base=.867+n*.177+grain*.218+wear*.135+random*.22-k*.388;
    if(carpet) {
        base=1.+wear*.318+n*.146;
        tint=vec3(.05,.088,.095);
    }
    ALBEDO=tint*base*dark;
    ROUGHNESS=(carpet?.91:.438)+grain*.084;
    SPECULAR=.316;
    #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.54));
    #endif
}
