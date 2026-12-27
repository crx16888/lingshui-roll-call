shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// Each twig carries a handful of gently swaying, sunlit Ginkgo leaves.
// Mask R is the leaf silhouette, G/B variation across and between leaves.
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform sampler2D foliage : repeat_enable,filter_linear_mipmap;
varying vec3 tonality;
varying vec3 wp;
varying float tint;
void vertex(){
 float k=COLOR.r;
 vec3 p=VERTEX;
 float breeze=sin(.89*p.x+.37*p.z+TIME*.87);
 float gust=sin(.37*p.x-.24*p.y+TIME*1.65);
 p.x+=breeze*min(.079,p.y*.007);
 p.z+=(breeze+gust)*min(.045,p.y*.003);
 p.y+=.026*gust*UV.x;
 VERTEX=p;wp=p;
 float warm=COLOR.g;
 vec3 leaf=mix(vec3(.78,.248,.016),vec3(1.,.81,.118),warm);
 if(k>.34) leaf=mix(vec3(.29,.024,.007),vec3(.98,.14,.013),warm);
 if(k>.67) leaf=mix(vec3(.055,.096,.037),vec3(.38,.385,.06),warm);
 tonality=leaf*(.22+COLOR.b*.74);
 tint=COLOR.a;
}
void fragment(){
 vec2 offset=vec2(tint,.73*tint+.131);
 float direct=textureLod(grain,wp.xy*.16+wp.zz*.112,1.22).g;
 vec3 m=texture(foliage,UV*.44+offset).rgb;
 vec2 v=UV*2.-1.;
 float edge=dot(v,v)+.28*m.b-.047;
 if(m.r<.438||edge>1.)discard;
 vec3 leaf=tonality*(.67+m.g*.51);
 leaf.g*=.92+.27*m.b;
 if(!FRONT_FACING)NORMAL=-NORMAL;
 float shine=smoothstep(.31,.79,direct+wp.y*.025-.136);
 float cover=.421+.579*smoothstep(.0,1.67,wp.y);
 leaf*=mix(vec3(.51,.52,.58),vec3(.997,.99,.96),shine)*cover;
 ALBEDO=leaf;
 EMISSION=leaf*(.11+.39*shine);
 ROUGHNESS=.99;
}
