shader_type canvas_item;
render_mode unshaded;

uniform float focus : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = (UV - vec2(0.50, 0.53)) * vec2(2.6, 2.1);
	float radius = length(p);
	float heart = 1.0 - smoothstep(0.28, 0.68, radius);
	float halo = (1.0 - smoothstep(0.28, 1.00, radius)) * (0.32 + focus * 0.23);
	float wave = sin(13.0 * p.y + 2.5 * cos(p.x * 5.0 + TIME) + TIME * 2.0);
	float stream = 0.48 + 0.12 * wave;
	float ring = smoothstep(0.52, 0.60, radius) * (1.0 - smoothstep(0.62, 0.72, radius));
	vec3 color = mix(vec3(0.16, 0.62, 0.68), vec3(0.87, 0.97, 0.73), heart * stream + ring * 0.48);
	COLOR = vec4(color, clamp(halo + heart * 0.76 + ring * 0.22, 0.0, 0.96));
}
