shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never;
uniform sampler2D pat : repeat_enable,filter_linear_mipmap;
uniform bool night=false;
uniform bool clue=false;
uniform float trace=0.0;
void fragment(){
    vec2 p=(UV-vec2(.5))*vec2(1.61,2.46);
    vec3 noise=texture(pat,p*1.38).rgb;
    vec3 scratch=texture(pat,p*vec2(3.1,.68)).rgb;
    vec3 grain=texture(pat,p*16.32).rgb;
    float frame=max(abs(p.x)*1.44,abs(p.y)*.96);
    float frozen=smoothstep(.55,1.07,frame+noise.r*.37+grain.b*.17-.19);
    float breath=.0;
    float ink=.0;
    if(clue) {
       // Condensation is on the lower half of the central panes.
       vec2 q=p-vec2(.38,.36);
       q.x+=(grain.r-.5)*.005;
       float l=length(q);
       breath=1.-smoothstep(.11,.44,l+(scratch.r-.5)*.08);
       float face=abs(l-.224);
       float mouth=max(abs(length(q+vec2(.0,.012))-.139),.074-q.y);
       float dots=length(vec2(abs(q.x)-.079,q.y+.052));
       float edge=min(min(face,dots-.006),mouth);
       float wipe=smoothstep(-.53,.58,trace*1.6-.76-q.x);
       ink=(1.-smoothstep(.006,.019,edge))*(.14+wipe);}
    float alpha=.105+frozen*.31+scratch.x*.047+noise.g*.039+breath*.53;
    vec3 c=mix(vec3(.27,.435,.56),vec3(.51,.685,.87),grain.g)*(night?.47:1.);
    c=mix(c,vec3(.023,.061,.092),clamp(ink,0.,1.));
    ALBEDO=c; ALPHA=clamp(alpha+ink*.27,.0,.97);
}
