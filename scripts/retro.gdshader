// Optional old-monitor look over the tank: a slightly curved screen with
// rounded corners, soft glow, scanlines and darker corners. "Strong" adds
// color fringing, phosphor stripes, grain, a slow rolling band and
// afterglow trails.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float line_px = 3.0;      // scanline spacing in pixels
uniform vec2 rect_px = vec2(600.0, 400.0);   // size of the tank in pixels
uniform float curve = 0.035;      // how much the glass bulges
uniform vec3 bezel = vec3(0.027, 0.043, 0.078);   // around the curved glass
uniform float strong = 1.0;       // 0 = light, 1 = strong
// 1 with big characters; less in small windows, where the per-pixel
// effects (fringing, stripes, grain) would smear the text.
uniform float fine = 1.0;
uniform sampler2D prev_tex : filter_nearest;   // the last frame (afterglow)
uniform float decay = 0.0;        // how much of the last frame still glows

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Distance to a rounded rectangle's edge (negative inside), in pixels.
float rounded_box(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	// Bend: the middle of each edge stays put, the corners pull in.
	vec2 p = UV * 2.0 - 1.0;
	p += p * (p.yx * p.yx) * curve;
	vec2 uv = p * 0.5 + 0.5;
	vec2 suv = SCREEN_UV + (uv - UV) * rect_px * SCREEN_PIXEL_SIZE;

	// Color fringing, like a CRT's slightly misaligned beams.
	vec2 split = vec2(SCREEN_PIXEL_SIZE.x * strong * fine, 0.0);
	vec3 c = vec3(texture(screen_tex, suv + split).r, texture(screen_tex, suv).g, texture(screen_tex, suv - split).b);
	// Glow: the bright part of the pixels around, in two rings.
	vec3 g = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		vec2 d = vec2(cos(a), sin(a)) * SCREEN_PIXEL_SIZE;
		g += max(texture(screen_tex, suv + d * 2.0).rgb - 0.3, 0.0);
		g += max(texture(screen_tex, suv + d * 4.5).rgb - 0.3, 0.0) * 0.6;
	}
	c += g * mix(0.09, 0.14, strong);
	// Scanlines follow the bent glass.
	float s = 0.5 + 0.5 * cos(uv.y * rect_px.y / line_px * 6.2831853);
	c *= mix(mix(0.84, 0.72, strong), 1.0, s);
	// Phosphor stripes: pixel columns lean red, green, blue in turn.
	int col = int(mod(FRAGCOORD.x, 3.0));
	vec3 mask = col == 0 ? vec3(1.0, 0.9, 0.9) : (col == 1 ? vec3(0.9, 1.0, 0.9) : vec3(0.9, 0.9, 1.0));
	c *= mix(vec3(1.0), mask * 1.07, strong * fine);
	// A slow bright band rolling down, and grain.
	float band = fract(uv.y - TIME * 0.07);
	c *= 1.0 + 0.07 * strong * exp(-pow((band - 0.5) * 7.0, 2.0));
	float frame = floor(TIME * 30.0);
	c += (hash(FRAGCOORD.xy + frame * 17.0) - 0.5) * 0.045 * strong * fine;
	// Darker corners, then a little extra brightness to make up for all
	// the darkening above.
	float v = uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y) * 16.0;
	c *= mix(mix(0.78, 0.7, strong), 1.0, pow(clamp(v, 0.0, 1.0), 0.3));
	c *= mix(1.04, 1.14, strong);

	// The glass: rounded corners, a soft dark rim, the bezel outside.
	vec2 px = (uv - 0.5) * rect_px;
	float r = min(rect_px.x, rect_px.y) * 0.06;
	float d = rounded_box(px, rect_px * 0.5, r);
	c *= mix(0.55, 1.0, smoothstep(0.0, 10.0, -d));
	// Afterglow: phosphor keeps glowing a moment after the beam moves on.
	c = max(c, texture(prev_tex, SCREEN_UV).rgb * decay * strong);
	c = mix(c, bezel, smoothstep(-1.0, 1.0, d));
	COLOR = vec4(c, 1.0);
}
