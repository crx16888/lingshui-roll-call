shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pat : repeat_enable, filter_linear_mipmap;
uniform bool night = false;
varying vec3 wp;
varying vec3 nrm;
varying vec4 tint;
void vertex() {
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    nrm=MODEL_NORMAL_MATRIX*NORMAL;
    tint=CUSTOM0;
}
float noise21(vec2 u) {
    vec3 t=fract(u.xyx*vec3(.1031,.1030,.0973));
    t+=dot(t,t.yzx+33.33);
    return fract((t.x+t.y)*t.z);
}
void fragment() {
    vec3 p=wp;
    float kind=round(tint.a*255.);
    vec3 n=normalize(nrm);
    vec2 uv=p.xy+vec2(.47,.85)*p.z;
    vec3 grain=texture(pat,uv*.052).rgb;
    vec3 fine=texture(pat,uv*1.56).rgb;
    vec3 base=pow(tint.rgb,vec3(2.14))*(.74+grain.r*.29+fine.y*.20);
    float rough=.84;
    vec3 glow=vec3(0.);
    float snowy=smoothstep(.49,.92,n.y);
    if (kind==3.) { snowy=smoothstep(.34,.8,n.y+grain.y*.52+fine.y*.73); }
    if (kind==2.) { rough=.38; }
    if (kind==1.) {
        rough=.29;
        vec3 reflected=reflect(normalize(p-CAMERA_POSITION_WORLD),n);
        float skylight=smoothstep(.02,.61,reflected.y);
        vec2 bay=floor(vec2((p.x+1.5)/3.,(p.y+.44)/4.24));
        float t=noise21(bay);
        float lamp=step(night?.87:.51,t);
        vec3 sky=mix(vec3(.032,.062,.13),vec3(.21,.38,.67),skylight)*(night?.27:.79);
        vec3 room=vec3(1.,.58,.265)*(.47+t*.44)*(night?.74:1.);
        float shade=.84+sin(uv.y*48.)*.045+grain.r*.22;
        float frame=smoothstep(1.,2.56,p.y);
        glow=(sky*.53+lamp*room*shade*(1.-skylight*.36))*(.55+frame*.45);
    }
    float weather=1.-smoothstep(-.4,.46,p.y);
    base*=1.-weather*.28;
    base=mix(base,vec3(.77,.84,.9),snowy*.89);
    ALBEDO=base; ROUGHNESS=rough; EMISSION=glow;
    #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    ALBEDO=pow(max(base,vec3(.0)),vec3(.54)); EMISSION=pow(max(glow,vec3(.0)),vec3(.58));
    #endif
}
