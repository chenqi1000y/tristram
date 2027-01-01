shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D noise_texture: repeat_enable, filter_linear;
uniform sampler2D noise_mask: filter_nearest;
uniform vec2 speed = vec2(0.02, 0.01);
uniform vec2 speed2 = vec2(0.02, 0.01);
uniform float speed_multi = 0.3;
uniform float displace_amount = 1.0;

void fragment() {
	float size_x = float(textureSize(TEXTURE, 0).x);
	float size_y = float(textureSize(TEXTURE, 0).y);
	vec2 grid_uv = vec2(floor(UV.x*size_x)/size_x, floor(UV.y*size_y)/size_y);
	vec2 uv3 = grid_uv*0.3 - speed*0.2*speed_multi * TIME;
	float noise_detail2 = texture(noise_texture, uv3).g*0.05;
	vec2 uv2 = grid_uv + speed*0.2*speed_multi * TIME;
	float noise_detail = texture(noise_texture, uv2+noise_detail2).g*0.02;

	vec2 uv = grid_uv + speed * TIME * speed_multi;
	float noise = (texture(noise_texture, uv+noise_detail).r*0.5 -0.5)*texture(noise_mask, UV).r * displace_amount;
	COLOR = texture(TEXTURE, grid_uv+noise*0.01);
}