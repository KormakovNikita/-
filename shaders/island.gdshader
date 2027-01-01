shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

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

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float slope = 1.0 - clamp(world_n.y, 0.0, 1.0);
	float n = noise(world_pos.xz * 0.045) * 0.65 + noise(world_pos.xz * 0.18) * 0.35;
	vec3 moss = vec3(0.2, 0.27, 0.18);
	vec3 dry = vec3(0.38, 0.34, 0.22);
	float patch = noise(world_pos.xz * 0.012);
	moss = mix(moss, vec3(0.16, 0.22, 0.15), patch);
	vec3 rock = vec3(0.27, 0.28, 0.27);
	vec3 cliff = vec3(0.16, 0.17, 0.17);
	vec3 ground = mix(moss, dry, smoothstep(0.35, 0.75, n));
	vec3 col = mix(ground, rock, smoothstep(0.18, 0.42, slope));
	col = mix(col, cliff, smoothstep(0.48, 0.82, slope));
	float shoulder = 1.0 - smoothstep(12.5, 18.0, abs(world_pos.x));
	shoulder *= step(-280.0, world_pos.z) * step(world_pos.z, 78.0);
	col = mix(col, vec3(0.24, 0.23, 0.18), shoulder * 0.55);
	float runway = 1.0 - smoothstep(9.0, 13.5, abs(world_pos.x));
	runway *= step(-280.0, world_pos.z) * step(world_pos.z, 78.0);
	col = mix(col, vec3(0.11, 0.115, 0.12), runway * 0.94);
	ALBEDO = col;
	ROUGHNESS = mix(0.88, 0.62, runway);
	SPECULAR = 0.18;
}
