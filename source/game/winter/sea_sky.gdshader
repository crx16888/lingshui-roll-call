shader_type sky;
uniform bool legacy=false;
uniform sampler2D grain: repeat_enable,filter_linear_mipmap;

// A low winter sunset over the western approach. Cloud density and colour
// are shared with the ocean's reflected horizon. Keep the sun above the deck.
void sky(){
 vec3 ray=normalize(EYEDIR);
 vec3 sun=normalize(vec3(.531,.151,-1.));
 float up=max(ray.y,.0);
 float alignment=clamp(dot(sun,ray),.0,1.);
 float dst=distance(ray,sun);
 vec3 east=vec3(.707,.418,.354);
 vec3 west=vec3(1.041,.405,.202);
 vec3 horizon=mix(east,west,pow(alignment,3.7));
 vec3 middle=mix(vec3(.219,.256,.403),vec3(.337,.261,.356),pow(alignment,5.));
 vec3 air=mix(horizon,middle,smoothstep(-.043,.34,up));
 air=mix(air,vec3(.022,.083,.211),smoothstep(.15,.81,up));
 vec2 uv=ray.xz/(.102+up);
 vec2 offset=vec2(-.00029,.0);
 vec4 warp=texture(grain,uv*.034+offset);
 vec4 layers=texture(grain,uv*vec2(.057,.137)+warp.rr*.047+offset+vec2(.39,.281));
 float base=layers.r*.638+layers.a*.257+layers.g*.105;
 float clouds=smoothstep(.37,.599,base)*smoothstep(.022,.15,up);
 float beams=pow(alignment,14.);
 vec3 highlight=mix(vec3(.864,.554,.503),vec3(1.30,.449,.179),beams);
 vec3 shadow=mix(vec3(.118,.121,.22),vec3(.258,.168,.204),beams);
 air=mix(air,mix(highlight,shadow,smoothstep(.396,.731,base+up*.165)),clouds*.783);
 float bank=smoothstep(.55,.74,texture(grain,ray.xz*vec2(.42,.65)+vec2(ray.y*1.22,ray.y*6.1)+offset*.4).r);
 air=mix(air,vec3(.309,.173,.244),bank*.48*(1.-smoothstep(.028,.153,up)));
 air+=vec3(.559,.187,.033)*beams+vec3(.862,.342,.041)*exp(-dst*17.);
 air+=vec3(.43,.198,.123)*exp(-abs(up)*38.);
 air+=vec3(4.39,2.77,1.17)*(1.-smoothstep(.021,.023,dst));
 air+=vec3(1.18,.52,.22)*exp(-abs(dst-.021)*110.);
 vec3 final_tint=max(air*.66,vec3(.002));
 COLOR=legacy ? pow(final_tint,vec3(.458)) : final_tint;
}
