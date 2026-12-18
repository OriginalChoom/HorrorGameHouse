shader_type canvas_item;

uniform float feather : hint_range(0.01, 0.5) = 0.2;
uniform float opacity : hint_range(0.0, 1.0) = 0.9;

void fragment() {
	float edge_x = min(UV.x, 1.0 - UV.x);
	float edge_y = min(UV.y, 1.0 - UV.y);
	float fade = smoothstep(0.0, feather, edge_x) * smoothstep(0.0, feather, edge_y);
	COLOR = vec4(0.0, 0.0, 0.0, fade * opacity);
}