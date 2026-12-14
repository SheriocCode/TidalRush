shader_type sky;
uniform vec3 weather=vec3(0.);
uniform int disaster=0;

vec3 palette(vec3 day,vec3 dusk,vec3 midnight,vec3 wet){
	return day+(dusk-day)*weather.x+(midnight-day)*weather.y+(wet-day)*weather.z;
}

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
	vec3 low=palette(vec3(.06,.64,1.),vec3(1.,.46,.26),vec3(.18,.10,.42),vec3(.35,.75,.9));
	vec3 high=palette(vec3(.015,.38,1.),vec3(.80,.19,.36),vec3(.055,.055,.235),vec3(.12,.42,.68));
	vec3 zenith=palette(vec3(.035,.19,.78),vec3(.32,.12,.46),vec3(.015,.02,.11),vec3(.09,.28,.48));
	vec3 col=mix(mix(low,high,step(.19,y)),zenith,step(.47,y));
	if(weather.y>0. && y>.09){
		vec2 grid=vec2(a*52.,y*63.);
		float value=fract(sin(dot(floor(grid),vec2(41.3,17.1)))*4312.64);
		vec2 st=abs(fract(grid)-.5);
		float star=step(.94,value)*step(st.x+st.y,.14);
		col=mix(col,vec3(.85,.92,1.),star*weather.y);
	}
	float sun=dot(ray,normalize(vec3(-.46,.31,-1.)));
	float sunset=dot(ray,normalize(vec3(-.27,.18,1.)));
	float moon=dot(ray,normalize(vec3(.75,.26,.68)));
	float day=1.-weather.x-weather.y-weather.z;
	col+=vec3(.13,.08,.0)*step(.973,sun)*day;
	col=mix(col,vec3(1.,.96,.56),step(.993,sun)*day);
	col=mix(col,vec3(1.,1.,.93),step(.995,sun)*day);
	col=mix(col,vec3(1.,.68,.25),weather.x*step(.976,sunset));
	col=mix(col,vec3(1.,.95,.65),weather.x*step(.99,sunset));
	col=mix(col,vec3(.52,.58,1.),weather.y*step(.992,moon));
	col=mix(col,vec3(.95,.99,1.),weather.y*step(.994,moon));
	if(weather.z>0. && disaster==0){
		float arc=dot(ray,normalize(vec3(-.15,-.19,-1.)));
		vec3 band=arc<.777 ? vec3(1.,.54,.58) : arc<.786 ? vec3(1.,.86,.46) : arc<.795 ? vec3(.33,1.,.78) : vec3(.5,.54,1.);
		col=mix(col,band,.78*weather.z*step(.768,arc)*step(arc,.804));
	}
	if(y<.52) {
		float u=a*1.90985932+.33;
		float k=floor(u);
		float variation=cos(k*2.61799388);
		vec2 p=vec2((fract(u)-.5)*.72,(y-.042-.018*variation)/(.73+.31*variation));
		// Break the cloud edge into smaller sunlit lobes, retaining the ink rim.
		p.y+=.008*sin(48.*p.x+variation)+.005*sin(97.*p.x-variation);
		float cloud=cumulus(p);
		vec3 under=palette(vec3(.51,.74,1.),vec3(.62,.19,.42),vec3(.105,.085,.28),vec3(.31,.49,.68));
		vec3 top=palette(vec3(1.,.998,.93),vec3(1.,.78,.49),vec3(.28,.24,.57),vec3(.85,.99,1.));
		if(cloud<.00042) {
			col=zenith*.75;
			if(cloud<0.) {
				col=under;
				if(cumulus(p+vec2(-.048,.064))>0. || p.y>.065+.16*p.x) {col=top;}
				if(p.y<.023-.07*p.x) {col=under;}
			}
		}
		float streak=y-.28-.055*sin(3.*a);
		if(abs(streak)<.006*max(0.,sin(8.*a)) || abs(streak-.024)<.0025*max(0.,sin(7.*a))) {col=top;}
		float ridge=.031+.025*abs(sin(13.*a))+.016*sin(31.*a)+.009*cos(63.*a);
		if(y<ridge) {
			col=mix(under,high,.48);
			if(y>ridge*.75+.008*sin(38.*a)) {col=mix(top,under,.66);}
		}
		if(y<.014+.018*sin(21.*a)+.012*cos(42.*a)) {col=mix(under,zenith,.52);}
		if(y<-.012) {col=low;}
	}
	if (disaster==8 || disaster==9 || disaster==11) {
		// Low, torn cloud ceiling. No TIME dependency: pause freezes the sky.
		float bank=y+.071*sin(5.*a)+.023*sin(13.*a)+.013*cos(37.*a);
		vec3 rim=disaster==9 ? vec3(1.,.42,.08) : vec3(.28,.66,.86);
		vec3 cloud=disaster==9 ? vec3(.22,.075,.15) : vec3(.065,.10,.22);
		if(disaster==11) {rim=vec3(.84,.97,1.);cloud=vec3(.28,.44,.67);}
		vec3 layer=mix(rim,cloud,.48*step(.05,bank)+.32*step(.12,bank)+.2*step(.22,bank));
		col=mix(col,layer,.86);
	}
	COLOR=col;
}
