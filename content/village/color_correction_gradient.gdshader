shader_type canvas_item;

uniform sampler2D color_gradient : source_color;
uniform float color_gradient_amount = 0.5;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;

void fragment() {
	vec4 tex_color = texture(SCREEN_TEXTURE, SCREEN_UV);
	vec3 desaturated = vec3(dot(tex_color.rgb, vec3(0.299, 0.587, 0.114)));
	COLOR.rgb = mix(tex_color.rgb, texture(color_gradient, vec2(desaturated.r, 0.0)).rgb, color_gradient_amount);
	COLOR.a = tex_color.a;
}