shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/paint.gdshaderinc"

// Cool distant solids toward the sky palette without changing their opacity.
uniform vec3 weather=vec3(0.);
uniform float washout=0.;
uniform vec3 wash_origin;
uniform vec3 wash_forward;
uniform float local_time=0.;
uniform vec3 lift_axis=vec3(1.,0.,0.);
varying vec3 world;
varying float distance_ink;
void vertex(){
	if(COLOR.a>.76 && COLOR.a<.96){
		if(COLOR.a<.83){
			VERTEX.y+=.62*sin(local_time*3.141593+VERTEX.y*.48);
			VERTEX.x+=.27*sin(local_time*1.570796+VERTEX.z*.21);
		}else{
			VERTEX+=lift_axis*(COLOR.a<.89?1.:-1.)*14.*sin(local_time*.3926991);
		}
	}
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(washout>0.){
		vec3 delta=world-wash_origin;
		if(dot(delta,delta)<4900.){
			float cut=1.-smoothstep(3.,8.,abs(dot(delta,wash_forward)));
			VERTEX.y-=washout*cut*5.;
		}
	}
	float d=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	distance_ink=.14*smoothstep(70.,175.,d)+.18*smoothstep(205.,395.,d);
}

void fragment() {
	vec3 c=paint(COLOR.rgb,VERTEX,mat3(INV_VIEW_MATRIX));
	vec3 daylight=c;
	float tag=COLOR.a;
	vec3 night=c*vec3(.31,.34,.64)+vec3(.018,.012,.055);
	if(tag<.1){
		// Warm apartment windows, with an occasional unlit floor.
		float row=fract(floor(world.y/2.8)*.618);
		night=row<.27 ? vec3(.09,.13,.32) : (row<.66 ? vec3(1.,.79,.36) : vec3(.29,.85,1.));
	} else if(tag<.38){
		if(weather.z>0. && distance_ink<.14){
			float pool=sin(world.x*1.42+world.z*.72)+sin(world.z*2.16-world.x*.43);
			c=mix(c,vec3(.57,.84,.95),weather.z*.53*step(1.1,pool));
		}
	} else if(tag<.62){
		night=vec3(.48,.84,1.);
	} else if(tag>.66 && tag<.74){
		float stream=fract(world.y*.105+local_time*1.25+floor(world.x*1.75+world.z*.3)*.323);
		c=mix(c,vec3(.8,1.,1.),step(.79,stream)*.78);
	} else {
		// Preserve coloured route markers and gate strips against the darker deck.
		float chroma=max(max(daylight.r,daylight.g),daylight.b)-min(min(daylight.r,daylight.g),daylight.b);
		night=mix(night,daylight,step(.55,chroma)*.94);
	}
	c=mix(c,c*vec3(1.18,.74,.77)+vec3(.055,.012,.048),weather.x);
	c=mix(c,night,weather.y);
	vec3 haze=mix(vec3(.35,.66,.94),vec3(.99,.44,.47),weather.x);
	haze=mix(haze,vec3(.16,.13,.4),weather.y);
	ALBEDO=mix(c,haze,distance_ink);
}
