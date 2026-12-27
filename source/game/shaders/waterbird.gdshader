shader_type spatial;
render_mode blend_mix, unshaded, fog_disabled, cull_disabled, depth_draw_always;
varying float h;
varying vec3 src;
varying vec3 tint;
void vertex(){
 src=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 h=src.y-5.86;
 src.y=5.86-h;
 src.xz+=min(.12,abs(h)*.41)*vec2(.34,.26)*sin(h*57.+src.xz*.64+TIME*4.28);
 vec3 ray=src-CAMERA_POSITION_WORLD;
 float dist=max(.005,-ray.y);
 float target=(CAMERA_POSITION_WORLD.y-5.884)/dist;
 vec3 hit=CAMERA_POSITION_WORLD+ray*clamp(target,.0,1.);
 VERTEX=(inverse(MODEL_MATRIX)*vec4(hit,1.)).xyz;
 tint=CUSTOM0.rgb;
}
void fragment(){
 if(h<.0)discard;
 float ripple=sin((h+.011*sin(src.z*7.+TIME))*151.+TIME*3.);
 float band=smoothstep(-.8,.68,ripple);
 if(ripple<-.5 && h>.10)discard;
 ALBEDO=tint*tint*.265+vec3(.012,.028,.039);
 ALPHA=(.087+.18*band)*(1.-smoothstep(.21,.96,h))*(1.-smoothstep(36.,58.,length(CAMERA_POSITION_WORLD-src)));

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
