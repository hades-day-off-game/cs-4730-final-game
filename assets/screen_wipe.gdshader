shader_type canvas_item;

// Both edges sweep diagonally from the top-left corner (0) to the bottom-right corner (1).
// Black fills the band between them: cover_edge leads, reveal_edge trails behind.
uniform float cover_edge : hint_range(0.0, 1.0) = 0.0;
uniform float reveal_edge : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float diagonal = (UV.x + UV.y) * 0.5;
	COLOR = vec4(0.0, 0.0, 0.0, step(diagonal, cover_edge) * step(reveal_edge, diagonal));
}
