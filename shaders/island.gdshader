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
	vec2 warp = vec2(fbm(xz * 0.011), fbm(xz * 0.011 + 19.0)) * 6.5;
	vec3 a = texture(tex, (xz + warp) * scale).rgb;
	vec3 b = texture(tex, rot(xz - warp * 0.6) * (scale * 0.47) + vec2(0.31, 0.17)).rgb;
	vec3 c = texture(tex, xz * (scale * 2.1) + vec2(0.63, 0.41)).rgb;
	float blend = noise(xz * 0.02);
	return mix(mix(a, b, 0.42), c, 0.08 + blend * 0.08);
}

vec3 ash_grade(vec3 col, vec3 tint) {
	float luma = dot(col, vec3(0.30, 0.52, 0.18));
	vec3 cold = mix(vec3(luma), col, 0.22);
	return cold * tint;
}

vec3 blend_ground(vec2 xz) {
	vec3 dead = ash_grade(sample_anti(grass_tex, xz, 0.042), vec3(0.46, 0.44, 0.36));
	vec3 soil = ash_grade(sample_anti(mud_tex, xz, 0.036), vec3(0.42, 0.38, 0.32));
	vec3 burn = ash_grade(sample_anti(burn_tex, xz, 0.03), vec3(0.34, 0.32, 0.28));
	vec3 rubble = ash_grade(sample_anti(rubble_tex, xz, 0.034), vec3(0.48, 0.45, 0.40));
	vec3 rock = ash_grade(sample_anti(rock_tex, xz, 0.02), vec3(0.44, 0.43, 0.39));
	vec3 dry = ash_grade(sample_anti(dry_tex, xz, 0.034), vec3(0.44, 0.40, 0.32));
	vec3 dirt = ash_grade(sample_anti(dirt_tex, xz, 0.028), vec3(0.40, 0.36, 0.30));
	vec3 ash = ash_grade(sample_anti(ash_tex, xz, 0.026), vec3(0.50, 0.48, 0.43));
	float macro = fbm(xz * 0.0024);
	float mid = fbm(xz * 0.0075);
	float fine = fbm(xz * 0.02);
	vec3 ground = mix(ash, dirt, smoothstep(0.28, 0.72, mid) * 0.48);
	ground = mix(ground, dry, smoothstep(0.4, 0.78, macro) * 0.28);
	ground = mix(ground, soil, smoothstep(0.52, 0.84, mid) * 0.22);
	ground = mix(ground, dead, smoothstep(0.58, 0.88, macro * 0.6 + mid * 0.4) * 0.16);
	float soot = smoothstep(0.32, 0.74, macro * 0.7 + mid * 0.3);
	ground = mix(ground, burn, soot * 0.28);
	float grit = smoothstep(0.54, 0.86, fbm(xz * 0.016 + 4.0));
	ground = mix(ground, rock, grit * 0.26);
	float yard = smoothstep(0.58, 0.88, fbm(xz * 0.012 + 11.0));
	ground = mix(ground, rubble, yard * 0.3);
	float crack = smoothstep(0.8, 0.95, noise(xz * 0.06));
	ground = mix(ground, ground * vec3(0.8, 0.78, 0.74), crack * 0.1);
	float luma2 = dot(ground, vec3(0.30, 0.52, 0.18));
	ground = mix(vec3(luma2), ground, 0.52);
	ground *= vec3(1.08, 1.10, 1.06);
	return ground;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float slope = 1.0 - clamp(world_n.y, 0.0, 1.0);
	vec3 ground = blend_ground(world_pos.xz);
	float luma = dot(ground, vec3(0.30, 0.52, 0.18));
	ground = mix(vec3(luma), ground, 0.62);
	ground *= vec3(0.97, 1.0, 1.03);
	float dust = smoothstep(0.42, 0.8, fbm(world_pos.xz * 0.0018 + 8.0));
	ground = mix(ground, ground * vec3(0.86, 0.82, 0.74), dust * 0.12);
	float blot = smoothstep(0.64, 0.9, fbm(world_pos.xz * 0.0042 + 3.0));
	ground = mix(ground, ground * vec3(0.84, 0.80, 0.72), blot * 0.10);
	vec3 rock = ash_grade(sample_anti(rock_tex, world_pos.xz, 0.016), vec3(0.40, 0.39, 0.35));
	ground = mix(ground, rock, smoothstep(0.16, 0.42, slope));
	ground = mix(ground, rock * vec3(0.62, 0.60, 0.54), smoothstep(0.48, 0.82, slope));
	float ash_wash = smoothstep(0.35, 0.78, fbm(world_pos.xz * 0.0031 + 2.4));
	ground = mix(ground, vec3(0.34, 0.32, 0.27), ash_wash * 0.16);
	float path = 1.0 - smoothstep(1.6, 4.4, abs(world_pos.x - 18.0));
	path *= step(-40.0, world_pos.z) * step(world_pos.z, 70.0);
	ground = mix(ground, vec3(0.22, 0.20, 0.17), path * 0.18);
	float scar = 1.0 - smoothstep(4.5, 11.0, abs(world_pos.x));
	scar *= step(-640.0, world_pos.z) * step(world_pos.z, 36.0);
	float scar_break = smoothstep(0.35, 0.7, fbm(world_pos.xz * 0.045 + 5.0));
	ground = mix(ground, ground * vec3(0.72, 0.70, 0.64), scar * scar_break * 0.45);
	float runway = 0.0;
	float rim = smoothstep(66.0, 73.5, 80.0 - world_pos.y);
	vec3 wet = ash_grade(sample_anti(ash_tex, world_pos.xz, 0.022), vec3(0.30, 0.28, 0.24));
	ground = mix(ground, wet, rim * 0.55);
	float shore = smoothstep(74.2, 66.5, world_pos.y);
	ground = mix(ground, vec3(0.24, 0.23, 0.20), shore * 0.7);
	ALBEDO = ground;
	vec2 uv = world_pos.xz * 0.035;
	vec3 n_ash = texture(ash_nor, uv).rgb;
	vec3 n_mud = texture(mud_nor, rot(world_pos.xz) * 0.028).rgb;
	vec3 n_rock = texture(rock_nor, uv * 0.7).rgb;
	NORMAL_MAP = mix(mix(n_ash, n_mud, 0.35), n_rock, smoothstep(0.16, 0.48, slope));
	NORMAL_MAP_DEPTH = 0.62;
	float wet_mud = smoothstep(0.62, 0.9, fbm(world_pos.xz * 0.021 + 6.0)) * (1.0 - slope);
	ROUGHNESS = mix(mix(0.94, 0.42, wet_mud), 0.78, runway);
	SPECULAR = mix(0.08, 0.28, wet_mud);
	METALLIC = 0.0;
}
