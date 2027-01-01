shader_type spatial;
render_mode cull_back;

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
	float grain = noise(world_pos.xz * 0.35) * 0.035;
	vec3 asphalt = vec3(0.12, 0.125, 0.13) + grain;
	float edge = smoothstep(9.6, 10.6, abs(world_pos.x));
	asphalt = mix(asphalt, vec3(0.18, 0.17, 0.14), edge);
	ALBEDO = asphalt;
	ROUGHNESS = 0.7;
	SPECULAR = 0.22;
}
