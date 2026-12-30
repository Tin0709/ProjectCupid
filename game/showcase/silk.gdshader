shader_type canvas_item;
uniform float gaze = 0.0;

// Fall off inside the eye corners so that hair, lids and brows stay in place.
float eye(vec2 p, vec2 center, vec2 radius, float slope) {
	vec2 d = p - center;
	d.y += d.x * slope;
	return 1.0 - smoothstep(0.48, 1.0, length(d / radius));
}

varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec2 uv = UV;
	if (textureSize(TEXTURE, 0) == ivec2(512,630) && gaze > 0.0) {
		vec2 p = uv * vec2(512.0,630.0);
		float travel = eye(p,vec2(324.,360.),vec2(36.,16.),.17) * 10.;
		travel += eye(p,vec2(430.,338.),vec2(16.,17.),.55) * 4.;
		uv.x -= travel * gaze / 512.;
	}
	COLOR = tint * texture(TEXTURE, uv, -0.48);
	// Fade the overlapping ends only inside the joint caps.
	if (textureSize(TEXTURE,0) == ivec2(260,890)) {
		COLOR.a *= smoothstep(0.002,0.066,uv.y);
	}
	if (textureSize(TEXTURE,0) == ivec2(295,684)) {
		COLOR.a *= smoothstep(0.008,0.09,uv.y);
	}
}
