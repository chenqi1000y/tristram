shader_type canvas_item;
render_mode blend_add;

uniform sampler2D fog : repeat_enable;
uniform vec2 fog_speed = vec2(0.1, 0.2);
uniform vec2 fog_scale = vec2(1.0);
uniform float flicker_strength = 0.1;
uniform float flicker_speed = 1.0;

varying flat vec4 modulate;
void vertex() {
	modulate = COLOR;
}
void fragment() {
	vec4 col = texture(TEXTURE,UV);

	vec2 uv3 = fog_scale*UV*0.3 - fog_speed*0.2 * TIME;
	float noise_detail2 = texture(fog, uv3).g*0.05;
	vec2 uv2 = fog_scale*UV + fog_speed*0.2 * TIME;
	float noise_detail = texture(fog, uv2+noise_detail2).g*0.02;

	float fog_m = texture(fog, (fog_scale*1.2*UV) + TIME*fog_speed*0.4).r;
	float fog_mm = texture(fog, ((fog_scale*UV) + TIME * fog_speed) + fog_m).r;
	float flicker = (sin(TIME*1.5*flicker_speed)*flicker_strength + (1.0-flicker_strength)) * (sin(TIME*flicker_speed)*flicker_strength + (1.0-flicker_strength));
	COLOR.rgb = col.rgb * fog_m * flicker * modulate.rgb;
}