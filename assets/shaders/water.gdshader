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
	vec3 sea=mix(vec3(.05,.61,.82),vec3(.12,.86,.84),smoothstep(-1.7,1.8,swell));
	sea+=vec3(.11,.09,.08)*step(1.49,ripple);
	sea=mix(sea,vec3(.91,1.,.96),smoothstep(1.88,1.98,ripple)*smoothstep(-.7,1.,swell));
	ALBEDO=mix(sea,vec3(.49,.84,.94),smoothstep(45.,235.,dist));
}
