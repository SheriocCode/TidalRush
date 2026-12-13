shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

// Track-local receiver. The contact patch and directional silhouette share a quad.
uniform vec2 axis=vec2(1.,0.);
uniform vec2 cast_to=vec2(.5,1.);
uniform vec2 bounds=vec2(-6.,6.);
uniform float contact=1.;
uniform float daylight=1.;
varying vec2 plane;

void vertex(){
	plane=VERTEX.xz;
}

float hull(vec2 p,vec2 half_size){
	vec2 q=abs(p)-half_size;
	return max(max(q.x,q.y),q.x+q.y+.34);
}

void fragment(){
	if(plane.x<bounds.x || plane.x>bounds.y) discard;
	vec2 p=vec2(dot(plane,axis),dot(plane,vec2(-axis.y,axis.x)));
	vec2 delta=vec2(dot(cast_to,axis),dot(cast_to,vec2(-axis.y,axis.x)));
	float body=hull(p,vec2(1.51,3.48));
	float shade=hull(p-delta,vec2(1.48,3.56));
	float mid=hull(p-delta*.5,vec2(1.5,3.54));
	float opacity=(1.-step(0.,min(shade,mid)))*.48*daylight;
	opacity=max(opacity,(1.-step(0.,body))*.73*contact);
	if(opacity<.02) discard;
	ALBEDO=vec3(.055,.065,.205);
	ALPHA=opacity;
}