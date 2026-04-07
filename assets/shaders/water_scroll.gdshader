shader_type canvas_item;

uniform float scroll_speed = 0.05;
uniform vec4 water_color : source_color = vec4(0.2, 0.4, 0.8, 1.0);
uniform vec4 water_highlight : source_color = vec4(0.3, 0.5, 0.9, 1.0);
uniform float wave_scale = 8.0;

void fragment() {
	vec2 uv = UV;
	uv.y += TIME * scroll_speed;
	float wave = sin(uv.x * wave_scale + TIME * 2.0) * 0.5 + 0.5;
	float ripple = sin(uv.y * wave_scale * 2.0 + TIME * 3.0) * 0.5 + 0.5;
	float pattern = wave * 0.5 + ripple * 0.5;
	COLOR = mix(water_color, water_highlight, pattern * 0.3);
}
