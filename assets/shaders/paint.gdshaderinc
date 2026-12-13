// Existing baked meshes carry flat vertex pigments, but no normals.
vec3 paint(vec3 rgb, vec3 pos, mat3 to_world) {
	vec3 n=normalize(cross(dFdx(pos),dFdy(pos)));
	if(dot(n,pos)>0.) {n=-n;}
	n=to_world*n;
	float light=dot(n,normalize(vec3(-.46,.78,-1.)));
	float gray=dot(rgb,vec3(.25,.60,.15));
	vec3 ink=mix(vec3(gray),rgb,1.26);
	vec3 shade=vec3(.55,.60,.91);
	if(light>-.16) {shade=vec3(.90,.94,1.03);}
	if(light>.36) {shade=vec3(1.15,1.075,.96);}
	vec3 c=ink*shade;
	if(gray<.26) {c=mix(rgb,c,.42);}
	return clamp(c,vec3(.027,.038,.115),vec3(1.));
}
