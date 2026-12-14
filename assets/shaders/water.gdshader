shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 weather=vec3(0.);
uniform float clock=0.;
uniform bool economy=false;
varying vec3 ocean;
void vertex(){
	ocean=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec2 p=ocean.xz;
	float dist=length(CAMERA_POSITION_WORLD.xz-p);
	// Suppress unresolved wave bands at grazing angles, keeping the ocean blue.
	float detail=(1.-smoothstep(75.,210.,dist))*(1.-smoothstep(1.5,6.,length(fwidth(p))));
	float ripple=0.;
	if(!economy && detail>0.) ripple=sin(p.y*2.7+sin(p.x*.5+clock)+clock*1.3)+sin(p.y*1.6+p.x*.27-clock);
	float swell=sin(p.x*.095+p.y*.19+clock*.45)+.5*sin(p.y*.62+p.x*.14);
	vec3 sea=mix(vec3(.015,.48,.88),vec3(.025,.82,.88),.55*step(-.55,swell)+.45*step(.69,swell));
	sea+=vec3(.11,.09,.08)*step(1.49,ripple);
	sea=mix(sea,vec3(.91,1.,.96),step(1.86,ripple)*step(-.26,swell));
	vec2 sight=normalize(p-CAMERA_POSITION_WORLD.xz+vec2(.001));
	float glint=dot(sight,normalize(vec2(-.46,-1.)));
	float path=step(.96,glint+.027*ripple)*step(.58,swell);
	sea=mix(sea,vec3(1.,.975,.79),path*step(12.,dist)*(.8-.5*step(170.,dist)));
	// Narrow broken crests move across the swell, with a turquoise shadow edge.
	if(!economy && dist<132.){
		float ridge=p.x*.18+p.y*.49+1.16*clock+1.55*swell;
		float shape=sin(ridge)+.13*ripple;
		float crest=smoothstep(.48,.87,swell)*(1.-smoothstep(85.,132.,dist));
		sea=mix(sea,vec3(.01,.46,.82),step(.87,shape)*crest);
		sea=mix(sea,vec3(.46,1.,.96),step(.985,shape)*crest);
		sea=mix(sea,vec3(.99,1.,.96),step(1.075,shape)*crest);
	}
	float gold=step(.944,dot(sight,normalize(vec2(-.27,1.)))+.032*ripple);
	float silver=step(.96,dot(sight,normalize(vec2(.75,.68)))+.026*ripple);
	vec3 dusk=vec3(.26,.075,.31)+sea*vec3(.62,.34,.28);
	dusk=mix(dusk,vec3(1.,.76,.35),gold*step(.16,swell));
	vec3 night=vec3(.026,.018,.14)+sea*vec3(.24,.22,.36);
	night=mix(night,vec3(.37,.91,1.),silver*step(.29,swell));
	night=mix(night,vec3(.97,.28,.69),step(1.84,ripple)*step(.22,swell));
	sea+=weather.x*(dusk-sea)+weather.y*(night-sea)+weather.z*(vec3(.04,.14,.17)-sea*.29);
	vec3 blue=vec3(.02,.68,.89);
	blue+=weather.x*(vec3(.27,.30,.56)-blue)+weather.y*(vec3(.03,.17,.46)-blue)+weather.z*(vec3(.04,.14,.17)-blue*.29);
	ALBEDO=mix(blue,sea,detail);
}
