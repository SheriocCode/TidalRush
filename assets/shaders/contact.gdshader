shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

// Track-local receiver. The contact patch and directional silhouette share a quad.
uniform mat3 footprint;
uniform vec2 cast_to=vec2(.5,1.);
uniform vec2 bounds=vec2(-6.,6.);
uniform float contact=1.;
uniform float daylight=1.;
varying vec2 plane;

void vertex(){
	plane=VERTEX.xz;
}

float hull(vec2 p){
	vec3 edge=abs(footprint*vec3(p,0.));
	return max(max(edge.x,edge.y),edge.z)-1.;
}

void fragment(){
	if(plane.x<bounds.x || plane.x>bounds.y) discard;
	float body=hull(plane);
	float shade=hull(plane-cast_to);
	float mid=hull(plane-cast_to*.5);
	float opacity=(1.-step(0.,min(shade,mid)))*.48*daylight;
	opacity=max(opacity,(1.-step(0.,body))*.73*contact);
	if(opacity<.02) discard;
	ALBEDO=vec3(.055,.065,.205);
	ALPHA=opacity;
}