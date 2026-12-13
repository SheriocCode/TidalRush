shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/paint.gdshaderinc"

uniform vec2 fan=vec2(1.,0.);
uniform int service = 1;
uniform float charge_steps = 0.0;
uniform float brake = 0.0;
uniform float thrust = 0.0;
uniform float cover = 0.0;
varying vec3 local_pos;

void vertex() {
	if(abs(VERTEX.y-3.36)<.002 && abs(VERTEX.x)<.55 && abs(VERTEX.z-1.13)<.55){
		vec2 hub=vec2(0.,1.13);
		VERTEX.xz=hub+mat2(fan,vec2(-fan.y,fan.x))*(VERTEX.xz-hub);
	}
	local_pos = VERTEX;
}

// Seven-segment mask, computed on the destination panel only.
float destination(vec2 uv,int digit) {
	int bits=126;
	if(digit==1) bits=48;
	if(digit==2) bits=109;
	if(digit==3) bits=121;
	if(digit==4) bits=51;
	if(digit==5) bits=91;
	if(digit==6) bits=95;
	if(digit==7) bits=112;
	if(digit==8) bits=127;
	if(digit==9) bits=123;
	vec2 p=abs(uv);
	int segment=uv.y>.48 ? 64 : (uv.y<-.48 ? 8 : 1);
	if(p.x>.62 && p.y<.86 && p.y>.045) {
		segment=uv.x>0. ? (uv.y>0. ? 32 : 16) : (uv.y>0. ? 2 : 4);
	} else if(p.x>.76 || min(p.y,abs(p.y-.8))>.15) {
		return 0.;
	}
	return (bits & segment)!=0 ? 1. : 0.;
}

uniform vec3 weather=vec3(0.);
void fragment() {
	vec3 ink = paint(COLOR.rgb,VERTEX,mat3(INV_VIEW_MATRIX));
	vec3 p = abs(local_pos);
	// Coloured reflected skylight moves over the end glazing when the cab turns.
	if (p.z>3.54 && p.y>1.72 && p.y<2.46 && p.x<1.19 && COLOR.b>COLOR.r*1.4) {
		float ray = local_pos.x + .61*local_pos.y + MODEL_MATRIX[2].x*1.7;
		ink += vec3(.12,.22,.21)*step(.83,fract(ray*.55));
	}
	ink*=vec3(1.)+weather.x*vec3(.13,-.19,-.18)+weather.y*vec3(-.25,-.26,-.04)+weather.z*vec3(-.12,-.03,.05);
	if(p.z>3.82 && p.y>.97 && p.y<1.14 && p.x>.72 && p.x<1.14) ink=mix(ink,vec3(1.,.96,.69),weather.y);
	ink *= mix(vec3(1.),vec3(.51,.62,.89),cover);
	if (p.z>3.815 && p.y>.898 && p.y<1.22 && p.x>.64) {
		ink=mix(ink,vec3(1.,.055,.018),brake);
		if(p.x>1.12) ink=vec3(1.,.95,.59);
	}
	if(p.z>3.65 && p.y>.49 && p.y<.63 && p.x>.42 && p.x<.93)
		ink=mix(ink,vec3(.08,1.,.94),thrust);
	if(p.z>3.68 && p.z<3.69 && p.y>2.53 && p.y<2.78) {
		float x=local_pos.x*sign(local_pos.z);
		if(x<-.17) {
			ink=vec3(.16,1.,.81);
		} else {
			bool units=x>.16;
			vec2 uv=vec2((x-(units ? .32 : 0.))/.125,(local_pos.y-2.655)/.12);
			ink=mix(vec3(.025,.045,.12),vec3(1.,.88,.24),destination(uv,units ? service%10 : service/10));
		}
	}
	// Alpha is an opaque per-vertex lamp ID. No transparency or bloom.
	if (COLOR.a<.75) {
		float level=floor(COLOR.a*5.+.5);
		vec3 on_color=charge_steps>2.5 ? vec3(1.,.19,.46) : vec3(1.,.82,.09);
		ink=level<=charge_steps ? on_color : vec3(.08,.16,.28);
		if(thrust>.5 && charge_steps<.5) ink=vec3(.11,1.,.94);
		if(brake>.5 && charge_steps<.5) ink=vec3(1.,.08,.035);
	}
	ALBEDO=ink;
}
