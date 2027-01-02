shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, depth_draw_opaque;

uniform sampler2D asphalt_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D asphalt_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D asphalt_rough : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D mud_tex : source_color, filter_linear_mipmap, repeat_enable;

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 warp = vec2(noise(world_pos.xz * 0.03), noise(world_pos.xz * 0.03 + 8.0)) * 1.8;
	vec2 uv_a = (world_pos.xz + warp) * 0.16;
	vec2 uv_b = vec2(world_pos.x * 0.11 - world_pos.z * 0.14, world_pos.x * 0.14 + world_pos.z * 0.11) + vec2(0.4, 0.2);
	vec3 tex = mix(texture(asphalt_tex, uv_a).rgb, texture(asphalt_tex, uv_b).rgb, 0.46);
	float luma = dot(tex, vec3(0.3, 0.5, 0.2));
	tex = mix(vec3(luma), tex, 0.22);
	vec3 asphalt = tex * vec3(0.42, 0.40, 0.36);
	float luma_asphalt = dot(asphalt, vec3(0.30, 0.52, 0.18));
	asphalt = mix(vec3(luma_asphalt), asphalt, 0.34);
	float ash_coat = smoothstep(0.18, 0.7, noise(world_pos.xz * 0.018 + 4.0));
	asphalt = mix(asphalt, vec3(0.28, 0.27, 0.24), ash_coat * 0.7);
	vec3 mud = texture(mud_tex, world_pos.xz * 0.045).rgb * vec3(0.62, 0.56, 0.46);
	float dirt_wash = smoothstep(0.28, 0.72, noise(world_pos.xz * 0.05 + 1.7));
	asphalt = mix(asphalt, mud, dirt_wash * 0.55);
	float crack = smoothstep(0.62, 0.86, noise(world_pos.xz * 0.055));
	asphalt = mix(asphalt, vec3(0.16, 0.15, 0.12), crack * 0.45);
	float weed = smoothstep(0.24, 0.64, noise(world_pos.xz * 0.11 + 12.0));
	asphalt = mix(asphalt, vec3(0.28, 0.26, 0.18), weed * 0.4);
	float joint_z = abs(fract(world_pos.z / 5.4) - 0.5);
	float joint = smoothstep(0.46, 0.495, joint_z);
	asphalt = mix(asphalt, vec3(0.1, 0.09, 0.07), joint * 0.45);

	// Compatibility renderer ignores bare discard unless the material is marked
	// as alpha-scissored. Keep a broken slab field, not a clean strip.
	float cover = 1.0;
	float torn = 1.55 + noise(world_pos.xz * 0.07) * 1.7 + noise(world_pos.xz * 0.021 + 3.0) * 1.4;
	float jag = noise(world_pos.xz * 0.38 + 2.0) * 1.1;
	float bite = smoothstep(0.22, 0.7, noise(world_pos.xz * 0.055 + 5.0));
	if (world_pos.z > 34.0) {
		cover = 0.0;
	}
	if (abs(world_pos.x) > max(torn + 1.6 - bite * 1.8 - jag, 3.1)) {
		cover = 0.0;
	}
	float gap = noise(world_pos.xz * 0.037 + 14.0);
	if (gap > 0.42) {
		cover = 0.0;
	}
	float slab = noise(vec2(world_pos.z * 0.045, world_pos.x * 0.09) + 19.0);
	if (slab > 0.5) {
		cover = 0.0;
	}
	float crater = noise(world_pos.xz * 0.062 + 21.0);
	if (crater > 0.56) {
		cover = 0.0;
	}
	if (world_pos.z < -620.0) {
		cover = 0.0;
	}

	float runway_luma = dot(asphalt, vec3(0.30, 0.50, 0.20));
	asphalt = mix(vec3(runway_luma), asphalt, 0.28);
	asphalt = mix(asphalt, vec3(0.42, 0.36, 0.30), 0.22);
	ALBEDO = asphalt;
	NORMAL_MAP_DEPTH = 0.0;
	ROUGHNESS = 0.98;
	SPECULAR = 0.0;
	METALLIC = 0.0;
	ALPHA = cover;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
