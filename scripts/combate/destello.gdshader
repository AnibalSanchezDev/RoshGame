shader_type canvas_item;
// Pinta el dibujo de un color liso durante un instante al recibir un golpe.
uniform vec4 color : source_color = vec4(0.89, 0.91, 0.96, 1.0);
uniform float cantidad : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, color.rgb, cantidad);
}
