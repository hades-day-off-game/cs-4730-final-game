shader_type canvas_item;

// World y where the desk begins.
uniform float desk_y = -100000.0;
// false: draw only on the desk (at or below desk_y). true: draw only above it.
uniform bool invert = false;

varying float world_y;

void vertex() {
	world_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}

void fragment() {
	if ((world_y >= desk_y) == invert) {
		discard;
	}
}
