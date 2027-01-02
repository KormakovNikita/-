shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 fog_color : source_color = vec4(0.27, 0.31, 0.30, 1.0);
uniform vec4 crest_color : source_color = vec4(0.36, 0.39, 0.37, 1.0);
uniform vec4 deep_color : source_color = vec4(0.12, 0.15, 0.15, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.31, 0.34, 0.36, 1.0);
uniform float noise_scale = 0.018;
uniform float drift = 0.015;
uniform float fade_near = 40.0;
uniform float fade_far = 1600.0;
uniform float wave_amp = 1.0;
uniform float shore_depth = 5.0;
uniform float veil = 0.0;
uniform vec2 basin_center = vec2(0.0);
uniform float basin_radius = 0.0;

varying vec3 world_pos;
varying float crest;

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
	for (int i = 0; i < 4; i++) {
		v += noise(p) * a;
		p = p * 2.07 + vec2(13.1, 7.4);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float swell = fbm(world.xz * 0.016 + vec2(TIME * drift, -TIME * drift * 0.55));
	VERTEX.y += (swell - 0.47) * wave_amp;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	crest = clamp(swell * 1.6 - 0.25, 0.0, 1.0);
}

void fragment() {
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, raw) * 2.0 - 1.0, 1.0);
	view.xyz /= view.w;
	vec3 ground = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	float below = max(world_pos.y - ground.y, 0.0);
	float along = max(VERTEX.z - view.z, 0.0);

	vec2 flow = vec2(TIME * drift, -TIME * drift * 0.6);
	float warp = fbm(world_pos.xz * noise_scale * 0.6 - flow);
	float bank = fbm(world_pos.xz * noise_scale * 1.3 + vec2(warp * 3.4, -warp * 2.6) + flow * 2.0);
	float wisp = smoothstep(0.32, 0.62, bank);

	float depth_mix = 1.0 - exp(-below / max(shore_depth, 0.4));
	vec3 col = mix(crest_color.rgb, fog_color.rgb, depth_mix);
	col = mix(mix(col, deep_color.rgb, 0.55), mix(col, crest_color.rgb, 0.4), wisp * 0.75 + crest * 0.25);
	float dist = length(world_pos.xz - CAMERA_POSITION_WORLD.xz);
	col = mix(col, horizon_color.rgb, smoothstep(280.0, 1900.0, dist) * 0.72);

	float cover = 1.0 - exp(-min(below * 0.36, along * 0.2) * mix(0.4, 1.15, wisp));
	cover *= mix(0.4, 1.0, wisp);
	cover *= smoothstep(0.2, shore_depth * 0.85, below);
	if (basin_radius > 1.0) {
		float edge = distance(world_pos.xz, basin_center);
		cover *= 1.0 - smoothstep(basin_radius * 0.28, basin_radius * 1.02, edge + (warp - 0.5) * 36.0);
	}
	cover *= mix(1.0, wisp * wisp * 0.55, veil);
	cover *= smoothstep(0.5, 7.0, -VERTEX.z);
	ALBEDO = col;
	ALPHA = clamp(cover, 0.0, 0.985);
}
