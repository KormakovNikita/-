shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float cutoff = 0.22;
uniform float roughness_value = 0.74;
uniform vec4 tint : source_color = vec4(1.0);

void fragment() {
	vec4 tex = texture(albedo_tex, UV, 2.4);
	float cover = max(tex.a, max(tex.r, max(tex.g, tex.b)));
	if (cover < cutoff) {
		discard;
	}
	vec3 col = tex.rgb * tint.rgb;
	float luma = dot(col, vec3(0.30, 0.50, 0.20));
	col = vec3(0.40, 0.34, 0.24) * mix(0.70, 1.18, luma);
	col = mix(col, vec3(luma), 0.08);
	ALBEDO = col;
	ROUGHNESS = 0.97;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
