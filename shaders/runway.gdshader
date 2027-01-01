shader_type spatial;
render_mode cull_back;

uniform sampler2D asphalt_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D asphalt_nor : hint_normal, filter_linear_mipmap, repeat_enable;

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
	vec2 uv = world_pos.xz * 0.16;
	vec3 tex = texture(asphalt_tex, uv).rgb;
	float grain = noise(world_pos.xz * 0.35) * 0.03;
	vec3 asphalt = tex * vec3(0.62, 0.63, 0.64) + grain;
	float edge = smoothstep(9.6, 10.6, abs(world_pos.x));
	asphalt = mix(asphalt, vec3(0.2, 0.19, 0.16), edge);
	float wear = smoothstep(0.4, 1.6, abs(world_pos.x)) * (1.0 - smoothstep(2.4, 3.4, abs(world_pos.x)));
	asphalt *= 1.0 - wear * 0.08;
	ALBEDO = asphalt;
	NORMAL_MAP = texture(asphalt_nor, uv).rgb;
	NORMAL_MAP_DEPTH = 0.55;
	ROUGHNESS = 0.78;
	SPECULAR = 0.16;
}
