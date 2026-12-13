shader_type sky;

// A continuous ring of clustered cumulus with a flat, cool underside.
float puff(vec2 p, vec2 c, float r) {
	vec2 d=p-c;
	return dot(d,d)-r*r;
}

float cumulus(vec2 p) {
	float d=puff(p,vec2(-.19,.012),.085);
	d=min(d,puff(p,vec2(-.093,.042),.117));
	d=min(d,puff(p,vec2(.018,.088),.135));
	d=min(d,puff(p,vec2(.134,.057),.084));
	d=min(d,puff(p,vec2(.197,.018),.064));
	return max(d,(-p.y-.006)*.2);
}

void sky() {
	vec3 ray=EYEDIR;
	float y=ray.y;
	float a=atan(ray.x,-ray.z);
	vec3 col=mix(vec3(.53,.94,1.),vec3(.025,.48,1.),smoothstep(.0,.36,y));
	col=mix(col,vec3(.035,.19,.78),smoothstep(.35,.9,y));
	float sun=dot(ray,normalize(vec3(-.46,.31,-1.)));
	if(sun>.973) {col+=vec3(.13,.08,.0);}
	if(sun>.993) {col=vec3(1.,.96,.56);}
	if(sun>.995) {col=vec3(1.,1.,.93);}
	if(y<.52) {
		float u=a*1.90985932+.33;
		float k=floor(u);
		float variation=cos(k*2.61799388);
		vec2 p=vec2((fract(u)-.5)*.63,(y-.046-.023*variation)/(.95+.45*variation));
		float cloud=cumulus(p);
		if(cloud<.00042) {
			col=vec3(.27,.57,.97);
			if(cloud<0.) {
				col=vec3(.68,.87,1.);
				if(cumulus(p+vec2(-.028,.042))>0. || p.y>.119+.16*p.x) {col=vec3(1.,.998,.93);}
				if(p.y<.023-.07*p.x) {col=vec3(.52,.77,1.);}
			}
		}
		float streak=y-.28-.055*sin(3.*a);
		if(abs(streak)<.006*max(0.,sin(8.*a)) || abs(streak-.024)<.0025*max(0.,sin(7.*a))) {col=vec3(.88,.99,1.);}
		float ridge=.031+.025*abs(sin(13.*a))+.016*sin(31.*a)+.009*cos(63.*a);
		if(y<ridge) {col=vec3(.31,.64,.9);}
		if(y<.014+.018*sin(21.*a)+.012*cos(42.*a)) {col=vec3(.15,.49,.74);}
		if(y<-.012) {col=vec3(.1,.73,.9);}
	}
	COLOR=col;
}
