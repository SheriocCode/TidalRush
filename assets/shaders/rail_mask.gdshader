shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 along;
uniform float clearance = 1.0;
varying float ahead;

void vertex() {
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	ahead=dot(world,along.xyz)-along.w;
}

void fragment() {
	// Blend the complete cross-section along the route, never across screen X.
	ALBEDO=COLOR.rgb;
	ALPHA=mix(clearance,1.0,smoothstep(5.0,16.0,ahead));
}
