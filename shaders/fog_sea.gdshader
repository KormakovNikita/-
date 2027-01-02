shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 fog_color : source_color = vec4(0.32, 0.33, 0.35, 1.0);
uniform vec4 crest_color : source_color = vec4(0.44, 0.45, 0.47, 1.0);
uniform vec4 deep_color : source_color = vec4(0.14, 0.15, 0.16, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.30, 0.31, 0.33, 1.0);
uniform vec4 poison_color : source_color = vec4(0.34, 0.38, 0.28, 1.0);
uniform float noise_scale = 0.018;
uniform float drift = 0.015;
uniform float fade_near = 40.0;
uniform float fade_far = 1600.0;
uniform float wave_amp = 0.85;
uniform float shore_depth = 7.5;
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
	for (int i = 0; i < 5; i++) {
		v += noise(p) * a;
		p = p * 2.07 + vec2(13.1, 7.4);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float swell = fbm(world.xz * 0.017 + vec2(TIME * drift, -TIME * drift * 0.55));
	float lump = fbm(world.xz * 0.048 - vec2(TIME * drift * 0.7, TIME * drift * 0.4));
	float ridge = fbm(world.xz * 0.092 + vec2(TIME * drift * 1.3, TIME * drift * 0.4));
	VERTEX.y += (swell - 0.46) * wave_amp * 1.05 + (lump - 0.5) * wave_amp * 2.05 + (ridge - 0.5) * wave_amp * 1.25;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	crest = clamp(swell * 0.55 + lump * 0.45 + ridge * 0.25, 0.0, 1.0);
}

void fragment() {
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, raw) * 2.0 - 1.0, 1.0);
	view.xyz /= view.w;
	vec3 ground = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	float below = max(world_pos.y - ground.y, 0.0);

	vec2 flow = vec2(TIME * drift, -TIME * drift * 0.6);
	float warp = fbm(world_pos.xz * noise_scale * 0.7 - flow);
	float bank = fbm(world_pos.xz * noise_scale * 1.8 + vec2(warp * 4.2, -warp * 3.1) + flow * 2.0);
	float wisp = smoothstep(0.16, 0.82, bank);
	float billow = fbm(world_pos.xz * noise_scale * 3.8 - flow * 1.7);
	float tear = fbm(world_pos.xz * noise_scale * 6.4 + flow * 2.4);

	float depth_mix = 1.0 - exp(-below / max(shore_depth * 0.55, 0.45));
	vec3 col = mix(fog_color.rgb, crest_color.rgb, crest * 0.62 + wisp * 0.22);
	col = mix(col, deep_color.rgb, (1.0 - depth_mix) * 0.22 + (1.0 - crest) * 0.42);
	col = mix(col, poison_color.rgb, smoothstep(0.46, 0.82, tear) * 0.12);
	float shade = 0.62 + crest * 0.28 + wisp * 0.08;
	col *= shade;
	float dist = length(world_pos.xz - CAMERA_POSITION_WORLD.xz);
	col = mix(col, horizon_color.rgb, smoothstep(180.0, 1400.0, dist) * 0.34);

	float ragged_below = below + (warp - 0.5) * 8.4 + (bank - 0.5) * 5.2 + (tear - 0.5) * 3.4;
	float shore = smoothstep(-8.5, 9.5, ragged_below);
	float cover = smoothstep(-1.6, 5.4, ragged_below);
	cover *= mix(0.55, 1.0, wisp);
	cover *= mix(0.42, 1.0, billow);
	cover *= mix(0.58, 1.0, tear);
	cover *= shore;
	cover *= mix(0.38, 1.0, depth_mix);
	if (basin_radius > 1.0) {
		float edge = distance(world_pos.xz, basin_center);
		float ragged = edge + (warp - 0.5) * basin_radius * 0.95 + (bank - 0.5) * basin_radius * 0.55 + (tear - 0.5) * 18.0;
		float envelope = 1.0 - smoothstep(basin_radius * 0.48, basin_radius * 1.48, ragged);
		cover *= envelope;
	}
	cover *= mix(1.0, 0.42 + wisp * 0.38, veil);
	cover *= smoothstep(0.15, 2.4, -VERTEX.z);
	ALBEDO = col;
	float alpha_cap = 0.9;
	if (veil > 0.5) {
		alpha_cap = 0.74;
	}
	ALPHA = clamp(cover, 0.0, alpha_cap);
}
