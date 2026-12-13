shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 ocean;
void vertex(){
	ocean=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec2 p=ocean.xz;
	float dist=length(CAMERA_POSITION_WORLD.xz-p);
	float ripple=sin(p.y*2.7+sin(p.x*.5+TIME)+TIME*1.3)+sin(p.y*1.6+p.x*.27-TIME);
	float swell=sin(p.x*.095+p.y*.19+TIME*.45)+.5*sin(p.y*.62+p.x*.14);
	vec3 sea=mix(vec3(.015,.48,.88),vec3(.025,.82,.88),.55*step(-.55,swell)+.45*step(.69,swell));
	sea+=vec3(.11,.09,.08)*step(1.49,ripple);
	sea=mix(sea,vec3(.91,1.,.96),step(1.86,ripple)*step(-.26,swell));
	vec2 sight=normalize(p-CAMERA_POSITION_WORLD.xz+vec2(.001));
	float glint=dot(sight,normalize(vec2(-.46,-1.)));
	float path=step(.96,glint+.027*ripple)*step(.58,swell);
	sea=mix(sea,vec3(.13,.71,.9),smoothstep(65.,260.,dist));
	sea=mix(sea,vec3(1.,.975,.79),path*step(12.,dist)*(.8-.5*step(170.,dist)));
	ALBEDO=sea;
}
