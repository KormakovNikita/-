shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 albedo_tint : source_color = vec4(1.0);
uniform float use_tex = 0.0;
uniform float use_alpha = 0.0;
uniform float alpha_cutoff = 0.38;
uniform vec2 uv_scale = vec2(1.0);
uniform float clay_mix = 0.72;

void fragment() {
	vec3 tex = albedo_tint.rgb;
	float alpha = 1.0;
	if (use_tex > 0.5) {
		vec4 sampled = texture(albedo_tex, UV * uv_scale, 3.2);
		tex *= sampled.rgb;
		alpha = sampled.a;
	}
	if (use_alpha > 0.5 && alpha < alpha_cutoff) {
		discard;
	}
	float luma = dot(tex, vec3(0.30, 0.50, 0.20));
	luma = mix(0.52, luma, 0.42);
	vec3 clay = vec3(0.58, 0.44, 0.33) * mix(0.78, 1.16, luma);
	clay = mix(clay, tex, 0.04);
	clay = mix(clay, clay * clay * (3.0 - 2.0 * clay), 0.16);
	ALBEDO = clay;
	ROUGHNESS = 0.98;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
