shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float cutoff = 0.22;
uniform float roughness_value = 0.74;
uniform vec4 tint : source_color = vec4(1.0);

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	float cover = max(tex.a, max(tex.r, max(tex.g, tex.b)));
	if (cover < cutoff) {
		discard;
	}
	ALBEDO = tex.rgb * tint.rgb;
	ROUGHNESS = roughness_value;
	METALLIC = 0.06;
	SPECULAR = 0.18;
}
