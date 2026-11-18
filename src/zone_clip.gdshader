shader_type canvas_item;

uniform vec2 clip_min = vec2(-100000.0);
uniform vec2 clip_max = vec2(100000.0);

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	if (any(lessThan(world_pos, clip_min)) || any(greaterThan(world_pos, clip_max))) {
		discard;
	}
}
