// Optional old-monitor look over the tank: soft glow around bright
// characters, faint scanlines and darker corners.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float line_px = 3.0;      // scanline spacing in pixels

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	// Glow: the bright part of the pixels around, in two rings.
	vec3 g = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		vec2 d = vec2(cos(a), sin(a)) * SCREEN_PIXEL_SIZE;
		g += max(texture(screen_tex, SCREEN_UV + d * 2.0).rgb - 0.3, 0.0);
		g += max(texture(screen_tex, SCREEN_UV + d * 4.5).rgb - 0.3, 0.0) * 0.6;
	}
	c += g * 0.09;
	// Scanlines.
	float s = 0.5 + 0.5 * cos(FRAGCOORD.y / line_px * 6.2831853);
	c *= mix(0.84, 1.0, s);
	// Corners.
	float v = UV.x * UV.y * (1.0 - UV.x) * (1.0 - UV.y) * 16.0;
	c *= mix(0.78, 1.0, pow(clamp(v, 0.0, 1.0), 0.3));
	COLOR = vec4(c, 1.0);
}
