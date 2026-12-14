shader_type spatial;
render_mode unshaded, cull_disabled;

// Keep the cab readable when the chase camera enters spray or an avalanche.
void fragment() {
	float screen = smoothstep(.07,.34,length(SCREEN_UV-vec2(.5,.53)));
	float opacity = max(screen,smoothstep(9.,19.,-VERTEX.z));
	float grain = fract(dot(floor(FRAGCOORD.xy*.5),vec2(.75487766,.56984029)));
	if (grain > opacity) discard;
	ALBEDO=COLOR.rgb;
}
