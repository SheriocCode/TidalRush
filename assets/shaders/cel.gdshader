shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/shaders/paint.gdshaderinc"

void fragment() {
	ALBEDO=paint(COLOR.rgb,VERTEX,mat3(INV_VIEW_MATRIX));
}
