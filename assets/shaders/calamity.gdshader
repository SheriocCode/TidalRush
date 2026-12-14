shader_type spatial;
render_mode unshaded, cull_disabled;

uniform int stage;
uniform float clock;
uniform float front = -500.0;
uniform float shock;
uniform float flood;
varying vec3 local;

void vertex() {
	local = VERTEX;
	if (COLOR.a < .75 && stage == 8) {
		VERTEX.y += 1.45*sin(local.x*.17 + clock*2.8 + local.z*.09)
			+ .72*sin(local.z*.34 - clock*3.5);
	}
	if (COLOR.a < .75 && stage == 9) {
		VERTEX.y += flood;
	}
}
void fragment() {
	vec3 col = COLOR.rgb;
	float d = -local.z;
	float influence = 1.0-smoothstep(0.,125.,abs(d-front));
	if (stage == 16) {
		// The outage propagates down the whole block, including the tower lights.
		float dark = smoothstep(-5.,6.,front-d);
		col = mix(col, col*vec3(.12,.15,.35),dark);
		col += vec3(.38,.48,.7)*shock*influence;
	} else if (stage == 11) {
		col = mix(col,vec3(.71,.87,1.),influence*.22);
	} else if (COLOR.a < .75) {
		vec2 p=local.xz;
		if (stage == 8) {
			float foam=sin(p.x*.17+clock*2.8+p.y*.09)+.28*sin(p.y*.68-clock*4.+sin(p.x));
			col=mix(vec3(.018,.14,.28),vec3(.06,.54,.65),smoothstep(-.8,1.,foam));
			col=mix(col,vec3(.78,.96,1.),smoothstep(1.06,1.16,foam));
		} else {
			float crust=sin(p.x*.68+sin(p.y*.57-clock))+sin(p.y*.43+clock*1.4+sin(p.x*.37));
			col=mix(vec3(.25,.03,.05),vec3(1.,.19,.015),smoothstep(-1.28,-1.,crust));
			col=mix(col,vec3(1.,.8,.09),smoothstep(.7,1.,crust));
		}
	} else if (stage == 9) {
		col += vec3(1.,.22,.03)*(influence*(.16+shock*.5)+.12*flood);
	} else {
		col += vec3(.44,.58,.8)*shock;
	}
	ALBEDO=col;
}
