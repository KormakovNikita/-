shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D mud_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D burn_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rubble_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dry_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ash_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dry_ground_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D mud_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D ash_nor : hint_normal, filter_linear_mipmap, repeat_enable;

varying vec3 world_pos;
varying vec3 world_n;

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

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += noise(p) * a;
		p = p * 2.03 + vec2(17.2, 9.4);
		a *= 0.5;
	}
	return v;
}

vec2 rot(vec2 p) {
	return vec2(p.x * 0.74 - p.y * 0.67, p.x * 0.67 + p.y * 0.74);
}

vec3 sample_anti(sampler2D tex, vec2 xz, float scale) {
	vec2 warp = vec2(fbm(xz * 0.011), fbm(xz * 0.011 + 19.0)) * 11.0;
	vec3 a = texture(tex, (xz + warp) * scale).rgb;
	vec3 b = texture(tex, rot(xz - warp * 0.6) * (scale * 0.47) + vec2(0.31, 0.17)).rgb;
	vec3 c = texture(tex, xz * (scale * 2.1) + vec2(0.63, 0.41)).rgb;
	float blend = noise(xz * 0.02);
	return mix(mix(a, b, 0.42), c, 0.08 + blend * 0.08);
}

vec3 ash_grade(vec3 col, vec3 tint) {
	float luma = dot(col, vec3(0.30, 0.52, 0.18));
	vec3 cold = mix(vec3(luma), col, 0.55);
	return cold * tint;
}

vec3 blend_ground(vec2 xz) {
	vec3 dead = ash_grade(sample_anti(grass_tex, xz, 0.042), vec3(0.50, 0.51, 0.49));
	vec3 soil = ash_grade(sample_anti(mud_tex, xz, 0.036), vec3(0.48, 0.48, 0.46));
	vec3 burn = ash_grade(sample_anti(burn_tex, xz, 0.03), vec3(0.38, 0.38, 0.36));
	vec3 rubble = ash_grade(sample_anti(rubble_tex, xz, 0.034), vec3(0.54, 0.54, 0.52));
	vec3 rock = ash_grade(sample_anti(rock_tex, xz, 0.02), vec3(0.50, 0.51, 0.50));
	vec3 dry = ash_grade(sample_anti(dry_tex, xz, 0.034), vec3(0.50, 0.50, 0.47));
	vec3 dirt = ash_grade(sample_anti(dirt_tex, xz, 0.028), vec3(0.46, 0.46, 0.44));
	vec3 ash = ash_grade(sample_anti(ash_tex, xz, 0.026), vec3(0.56, 0.56, 0.54));
	vec3 cracked = ash_grade(sample_anti(dry_ground_tex, xz, 0.045), vec3(0.44, 0.44, 0.42));
	float macro = fbm(xz * 0.0024);
	float mid = fbm(xz * 0.0075);
	float fine = fbm(xz * 0.02);
	vec3 ground = mix(ash, cracked, 0.32);
	ground = mix(ground, dirt, smoothstep(0.28, 0.72, mid) * 0.34);
	ground = mix(ground, dry, smoothstep(0.4, 0.78, macro) * 0.38);
	ground = mix(ground, soil, smoothstep(0.52, 0.84, mid) * 0.22);
	ground = mix(ground, dead, smoothstep(0.62, 0.9, macro * 0.6 + mid * 0.4) * 0.05);
	float soot = smoothstep(0.32, 0.74, macro * 0.7 + mid * 0.3);
	ground = mix(ground, burn, soot * 0.28);
	float grit = smoothstep(0.54, 0.86, fbm(xz * 0.016 + 4.0));
	ground = mix(ground, rock, grit * 0.26);
	float yard = smoothstep(0.58, 0.88, fbm(xz * 0.012 + 11.0));
	ground = mix(ground, rubble, yard * 0.3);
	float crack = smoothstep(0.8, 0.95, noise(xz * 0.06));
	ground = mix(ground, ground * vec3(0.78, 0.79, 0.78), crack * 0.1);
	float luma2 = dot(ground, vec3(0.34, 0.40, 0.26));
	ground = mix(vec3(luma2), ground, 0.34);
	ground *= vec3(0.96, 0.86, 0.70);
	return ground;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float slope = 1.0 - clamp(world_n.y, 0.0, 1.0);
	vec3 ground = blend_ground(world_pos.xz);
	float luma = dot(ground, vec3(0.34, 0.40, 0.26));
	ground = mix(vec3(luma), ground, 0.48);
	float dust = smoothstep(0.42, 0.8, fbm(world_pos.xz * 0.0018 + 8.0));
	ground = mix(ground, ground * vec3(0.94, 0.92, 0.86), dust * 0.12);
	float blot = smoothstep(0.64, 0.9, fbm(world_pos.xz * 0.0042 + 3.0));
	ground = mix(ground, ground * vec3(0.88, 0.86, 0.80), blot * 0.10);
	vec3 rock = ash_grade(sample_anti(rock_tex, world_pos.xz, 0.016), vec3(0.62, 0.60, 0.54));
	ground = mix(ground, rock, smoothstep(0.16, 0.42, slope));
	ground = mix(ground, rock * vec3(0.80, 0.78, 0.72), smoothstep(0.48, 0.82, slope));
	float ash_wash = smoothstep(0.28, 0.74, fbm(world_pos.xz * 0.0026 + 2.4));
	ground = mix(ground, vec3(0.42, 0.40, 0.35), ash_wash * 0.18);
	float grit_close = fbm(world_pos.xz * 0.045);
	ground *= mix(0.94, 1.02, grit_close);
	float clay = dot(ground, vec3(0.34, 0.40, 0.26));
	ground = mix(vec3(clay), ground, 0.42);
	float scorch = smoothstep(0.52, 0.84, fbm(world_pos.xz * 0.007 + 5.5));
	ground = mix(ground, vec3(0.28, 0.26, 0.22), scorch * 0.22);
	float rubble_yard = smoothstep(0.5, 0.82, fbm(world_pos.xz * 0.018 + 14.0));
	vec3 rubble_col = ash_grade(sample_anti(rubble_tex, world_pos.xz, 0.055), vec3(0.64, 0.61, 0.54));
	ground = mix(ground, rubble_col, rubble_yard * 0.34);
	float shard = smoothstep(0.58, 0.88, fbm(world_pos.xz * 0.031 + 1.7));
	ground = mix(ground, vec3(0.46, 0.44, 0.38), shard * 0.12);
	float crack = smoothstep(0.84, 0.97, noise(world_pos.xz * 0.045));
	ground = mix(ground, ground * vec3(0.76, 0.74, 0.70), crack * 0.10);
	float ash_drift = smoothstep(0.32, 0.72, fbm(world_pos.xz * 0.0054 + 19.0));
	ground = mix(ground, vec3(0.38, 0.36, 0.31), ash_drift * 0.16);
	float low = smoothstep(76.0, 64.0, world_pos.y);
	ground = mix(ground, ground * vec3(0.78, 0.80, 0.74), low * 0.14);
	float clay_luma = dot(ground, vec3(0.34, 0.40, 0.26));
	vec3 clay_tone = mix(vec3(clay_luma), ground, 0.16);
	clay_tone = mix(clay_tone, vec3(0.70, 0.50, 0.32), 0.34);
	float clay_grain = fbm(world_pos.xz * 0.018);
	clay_tone *= mix(0.94, 1.05, clay_grain);
	ALBEDO = clay_tone * vec3(1.10, 0.98, 0.80);
	NORMAL_MAP_DEPTH = 0.0;
	ROUGHNESS = 0.99;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
