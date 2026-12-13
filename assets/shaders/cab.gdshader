shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/paint.gdshaderinc"

uniform float brake = 0.0;
uniform float thrust = 0.0;
uniform float cover = 0.0;
varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	vec3 ink = paint(COLOR.rgb,VERTEX,mat3(INV_VIEW_MATRIX));
	vec3 p = abs(local_pos);
	// Coloured reflected skylight moves over the end glazing when the cab turns.
	if (p.z>3.54 && p.y>1.72 && p.y<2.46 && p.x<1.19 && COLOR.b>COLOR.r*1.4) {
		float ray = local_pos.x + .61*local_pos.y + MODEL_MATRIX[2].x*1.7;
		ink += vec3(.12,.22,.21)*step(.83,fract(ray*.55));
	}
	ink *= mix(vec3(1.),vec3(.51,.62,.89),cover);
	if (p.z>3.815 && p.y>.898 && p.y<1.22 && p.x>.64) {
		ink=mix(ink,vec3(1.,.055,.018),brake);
		if(p.x>1.12) ink=vec3(1.,.95,.59);
	}
	if(p.z>3.65 && p.y>.49 && p.y<.63 && p.x>.42 && p.x<.93)
		ink=mix(ink,vec3(.08,1.,.94),thrust);
	ALBEDO=ink;
}
