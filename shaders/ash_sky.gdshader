shader_type sky;

uniform sampler2D panorama_tex : source_color, filter_linear_mipmap;

void sky() {
	vec3 dir = normalize(EYEDIR);
	float u = atan(dir.x, dir.z) / TAU + 0.5;
	float v = acos(clamp(dir.y, -1.0, 1.0)) / PI;
	vec3 col = texture(panorama_tex, vec2(u, v)).rgb;
	float luma = dot(col, vec3(0.30, 0.52, 0.18));
	col = mix(vec3(luma), col, 0.22);
	col *= vec3(0.55, 0.60, 0.66);
	col = col / (col + vec3(0.72));
	float horizon = 1.0 - smoothstep(-0.02, 0.34, dir.y);
	col = mix(col, vec3(0.25, 0.28, 0.31), horizon * 0.55);
	COLOR = col;
}
