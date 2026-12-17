shader_type canvas_item;
// Mistura a cor do desenho com flash_color (0 = normal, 1 = tudo branco).
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0);

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, amount);
}
