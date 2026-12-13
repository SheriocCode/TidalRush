shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float clock=0.;
varying float kind;

void vertex(){
	float seed=INSTANCE_CUSTOM.y;
	if(INSTANCE_CUSTOM.x<.25){
		float theta=seed*6.2831853+clock*(.56+.32*seed);
		vec2 u=vec2(cos(theta),sin(theta));
		VERTEX.xy=mat2(u,vec2(-u.y,u.x))*VERTEX.xy;
	} else if(INSTANCE_CUSTOM.x<.75){
		// Hoist, travel, lower, return. Cable tops remain attached to the trolley.
		float phase=fract(clock/18.+seed);
		float across=smoothstep(.18,.4,phase)-smoothstep(.68,.90,phase);
		float lift=smoothstep(0.,.18,phase)-smoothstep(.4,.55,phase)
			+smoothstep(.55,.68,phase)-smoothstep(.90,1.,phase);
		VERTEX.x+=11.*across;
		VERTEX.y+=step(2.,-VERTEX.y)*(4.2*lift-1.2*(1.-across));
	}
	kind=INSTANCE_CUSTOM.x;
}
uniform vec3 weather=vec3(0.);
void fragment(){
	ALBEDO=COLOR.rgb;
	if(kind>.75 && COLOR.r<.17) ALBEDO=vec3(.055,.18,.39);
	ALBEDO*=vec3(1.)+weather.x*vec3(.13,-.19,-.18)+weather.y*vec3(-.54,-.5,-.14);
}
