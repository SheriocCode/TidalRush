shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float clock=0.0;
uniform vec3 cab=vec3(0.,-500.,0.);

mat2 turn(float a) {
	float c=cos(a);
	float s=sin(a);
	return mat2(vec2(c,s),vec2(-s,c));
}

void vertex() {
	float seed=INSTANCE_CUSTOM.x;
	float phase=6.2831853*seed;
	vec3 p=VERTEX;
	// Use the instance centre, so both wings receive exactly the same impulse.
	vec3 delta=MODEL_MATRIX[3].xyz-cab;
	float wake=1.-smoothstep(110.,900.,dot(delta,delta));
	if (INSTANCE_CUSTOM.z>.5) {
		bool flake=COLOR.b>.83 && COLOR.g>.80 && COLOR.r<.95;
		if(flake) p*=vec3(.72,1.,.54);
		else if(COLOR.g>COLOR.r || COLOR.b<.45) p*=1.65;
		float t=fract(seed+clock*(.13+.06*INSTANCE_CUSTOM.y));
		p.xy=turn(phase+clock*3.)*p.xy;
		p.yz=turn(clock*4.6+seed)*p.yz;
		p+=wake*vec3(2.1*sin(phase),2.4+sin(phase),3.8);
		p+=vec3(-t*11.+1.45*sin(phase+clock*1.74),-t*9.,t*8.+sin(clock*2.+phase));
	} else {
		float cycle=clock*.49+INSTANCE_CUSTOM.y*.4;
		float beat=clock*9.8+phase;
		float flap=max(wake,smoothstep(.2,.75,sin(cycle*2.+phase)));
		float side=sign(p.x);
		float span=abs(p.x);
		vec2 wing=vec2(span,p.y);
		if(span>.66) {
			vec2 hinge=vec2(.68,.17);
			wing=hinge+turn(.45*flap*sin(beat-1.1))*(wing-hinge);
		}
		wing=turn(.12+.56*sin(beat)*flap*smoothstep(.24,.65,span))*wing;
		p.xy=vec2(side*wing.x,wing.y);
		p.xy=turn(-.18)*p.xy;
		p.xz=turn(cycle+1.5707963)*p.xz;
		float radius=INSTANCE_CUSTOM.w<.5 ? 2.6 : 13.;
		p+=vec3(radius*sin(cycle),1.75*sin(cycle*2.+phase),-radius*cos(cycle));
		p+=wake*vec3(INSTANCE_CUSTOM.w<.5 ? 6. : -5.,6.+seed*3.,-3.);
	}
	VERTEX=p;
}

uniform vec3 weather=vec3(0.);
void fragment() {
	ALBEDO=COLOR.rgb;
	ALBEDO*=vec3(1.)+weather.x*vec3(.13,-.19,-.18)+weather.y*vec3(-.54,-.5,-.14);
}
