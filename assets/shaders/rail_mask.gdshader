shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/paint.gdshaderinc"
uniform vec4 cut_plane;
uniform float floor_y = 2.0;
varying float behind;
varying float altitude;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	altitude = world.y;
	behind = cut_plane.w - dot(world, cut_plane.xyz);
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, step(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	vec3 pigment=paint(COLOR.rgb,VERTEX,mat3(INV_VIEW_MATRIX));
	// Only cut the foreground around the cab. Keep the running surface visible.
	if (altitude > floor_y && behind > 0.0 && abs(VERTEX.x) < 3.2) {
		discard;
	}
	ALBEDO = pigment;
}
