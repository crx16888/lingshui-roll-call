shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D depth_sun: repeat_disable, filter_linear;
#include "res://shaders/hours.gdshaderinc"
varying vec3 p;
varying vec3 norm;
varying vec4 code;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 norm=MODEL_NORMAL_MATRIX*(CUSTOM1.rgb*255.-127.)/127.;
 code=CUSTOM0;
}
void fragment(){
 vec3 diff=CAMERA_POSITION_WORLD-p;
 float d=length(diff);
 vec3 n=normalize(norm);
 vec3 eye=diff/d;
 vec3 r=reflect(-eye,n);
 vec3 light=normalize(vec3(-1.08,1.,.73));
 vec3 gold=normalize(vec3(-.57,.159,-.78));
 vec2 uv=(p.xz+n.xz*.072+(p.y+14.38)*vec2(1.08,-.73))/2304.+.5;
 vec3 pixel=texture(depth_sun,uv).rgb;
 float sun=1.-smoothstep(.17,1.32,dot(pixel.xy,vec2(256.,1.))*255./280.-p.y-14.);
 float shift=twilight.x+twilight.y;
 vec3 rgb=code.rgb*code.rgb;
 int k=int(round(code.a*255.));
 float gloss=pow(1.-clamp(abs(dot(n,eye)),0.,1.),3.);
 float up=clamp(n.y*.56+.44,.0,1.);
 vec3 noon=vec3(.31,.384,.468)*(.6+up*.41)+vec3(1.09,.862,.6)*sun*max(.0,dot(n,light));
 vec3 red=vec3(.219,.217,.288)*(.56+up*.48)+vec3(1.93,.587,.198)*max(.0,dot(n,gold))*(.22+.78*sun);
 vec3 blue=vec3(.058,.116,.192)*(.72+.36*up);
 vec3 ambient=noon*(1.-shift)+red*twilight.x+blue*twilight.y;
 if(shift>.0)ambient+=path_light(p)*(.21*twilight.x+.68*twilight.y);
 if(d<24. && hand_lamp+discharge>.0)ambient+=vec3(.97,.93,1.04)*handlight(p,INV_VIEW_MATRIX[2].xyz,eye,d);
 vec3 color=rgb*ambient;
 vec3 env=mix(vec3(.026,.043,.078),vec3(.47,.697,.854),smoothstep(-.22,.19,r.y));
 env*=vec3(1.-shift)+vec3(1.17,.531,.244)*twilight.x+vec3(.075,.147,.219)*twilight.y;
 float spec=(pow(max(.0,dot(light,r)),24.)*(1.-shift)+pow(max(.0,dot(gold,r)),35.)*twilight.x)*sun;
 if(k==1)color=color*.29+env*(.39+gloss*.42);
 if(k==2)color+=env*(.09+.42*gloss)+vec3(.86,.67,.41)*spec*.63;
 if(k==3)color=color*.58+env*.37+spec*vec3(.84,.731,.67)*1.56;
 if(k==4)color+=rgb*(.022+twilight.y*.087);
 if(k==5)color+=vec3(.211,.23,.255)*(.063+gloss*.11)*up*(1.-twilight.y*.73);
 if(k==6)color+=rgb*.27;
 vec3 haze=mix(vec3(.439,.58,.69),vec3(.554,.26,.136),twilight.x);
 haze=mix(haze,vec3(.057,.078,.135),twilight.y);
 ALBEDO=mix(color,haze,.22*smoothstep(53.,226.,d));

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
