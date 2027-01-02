shader_type sky;

uniform sampler2D panorama_tex : source_color, filter_linear_mipmap;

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
		p = p * 2.11 + vec2(13.7, 8.4);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float u = atan(dir.x, dir.z) / TAU + 0.5;
	float v = acos(clamp(dir.y, -1.0, 1.0)) / PI;

	float horizon = 1.0 - smoothstep(-0.02, 0.28, dir.y);
	float zenith = smoothstep(0.04, 0.72, dir.y);
	vec3 haze = vec3(0.93, 0.74, 0.70);
	vec3 mid = vec3(0.58, 0.70, 0.90);
	vec3 high = vec3(0.38, 0.56, 0.88);
	vec3 painted = mix(haze, mid, smoothstep(-0.02, 0.26, dir.y));
	painted = mix(painted, high, zenith);

	vec2 cloud_uv = vec2(u * 2.6, v * 1.7);
	float body = fbm(cloud_uv * 1.7);
	float puff = fbm(cloud_uv * 3.8 + 6.0);
	float clouds = smoothstep(0.34, 0.62, body * 0.72 + puff * 0.38);
	clouds *= smoothstep(0.00, 0.22, dir.y) * (1.0 - horizon * 0.12);
	vec3 cloud_lit = vec3(0.98, 0.95, 0.96);
	vec3 cloud_shade = vec3(0.78, 0.74, 0.82);
	painted = mix(painted, mix(cloud_shade, cloud_lit, puff), clouds * 0.82);

	float photo_keep = 0.06;
	vec3 photo = texture(panorama_tex, vec2(u, v)).rgb;
	float luma = dot(photo, vec3(0.30, 0.52, 0.18));
	photo = mix(vec3(luma), photo, 0.22);
	vec3 col = mix(painted, photo, photo_keep);
	col = mix(col, haze, horizon * 0.34);
	COLOR = min(col, vec3(1.04));
}
