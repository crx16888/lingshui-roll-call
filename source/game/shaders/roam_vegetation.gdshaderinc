vec3 foliage_material(vec3 base, vec2 uv, vec3 p, float dist, vec4 noise1, vec4 grain) {
 vec4 twig=texture(detail,uv*.99);
 float freckle=smoothstep(.23,.74,.58*twig.r+.395*twig.g+.104*noise1.a);
 float vein=smoothstep(.51,.63,twig.a*.58+grain.g*.37+noise1.r*.151);
 return base*(.46+.84*freckle+.15*vein)*(.54+.47*smoothstep(.0,5.,p.y));
}
