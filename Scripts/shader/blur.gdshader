shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur : hint_range(0.0, 5.0) = 0.0;
uniform vec4 tint : source_color = vec4(0.0, 0.0, 0.0, 0.35);

void fragment() {
	vec4 c = textureLod(screen_tex, SCREEN_UV, blur);
	COLOR = vec4(mix(c.rgb, tint.rgb, tint.a), 1.0);
}