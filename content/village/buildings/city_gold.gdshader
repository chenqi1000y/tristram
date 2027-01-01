shader_type canvas_item;

uniform vec4 back_color : source_color = vec4(1.0);
uniform vec4 shine_color : source_color = vec4(1.0);
uniform float shine_speed : hint_range(0.0, 10.0, 0.1) = 1.0;
uniform float shine_size : hint_range(0.01, 1.0, 0.01) = 0.01;

varying flat vec4 modulate;
void vertex() {
	modulate = COLOR;
}
//COLOR.r*10.0+
void fragment() {
	float shine = smoothstep(0.95,1.0 - shine_size * 0.5, 0.5 + 0.5 * sin((COLOR.r*2.0) + (modulate.r*10.0) + UV.x - UV.y + TIME * shine_speed));
	COLOR = texture(TEXTURE, UV);
	COLOR.rgb = mix(COLOR.rgb * mix(back_color.rgb, vec3(1.0), modulate.g), COLOR.rgb+shine_color.rgb, shine * shine_color.a);
}