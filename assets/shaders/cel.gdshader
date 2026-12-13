shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/paint.gdshaderinc"

// Cool distant solids toward the sky palette without changing their opacity.
varying float distance_ink;
void vertex(){
	float d=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	distance_ink=.14*smoothstep(70.,175.,d)+.18*smoothstep(205.,395.,d);
}

void fragment() {
	vec3 c=paint(COLOR.rgb,VERTEX,mat3(INV_VIEW_MATRIX));
	ALBEDO=mix(c,vec3(.35,.66,.94),distance_ink);
}
