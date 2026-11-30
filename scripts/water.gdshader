// The tank's own drawing, with light in the water. tank.gd paints the water
// and the sand row in marker colors; this shader turns those into a smooth
// depth gradient, slow light rays from the surface and shimmering light on
// the sand. Everything else (the characters) passes through untouched,
// except the sand characters, which catch the same shimmer.
shader_type canvas_item;

uniform vec4 water_rect;          // inner water area, tank-local pixels (x, y, w, h)
uniform float sand_top;           // top of the sand row, tank-local pixels
uniform float sand_h;             // height of the sand row
uniform float cell_h = 16.0;      // one character cell: keeps the look the same at any size
uniform vec3 top_col;
uniform vec3 bottom_col;
uniform vec3 bg_col;
uniform vec3 water_mark;
uniform vec3 sand_mark;
uniform float night = 0.0;          // 0 day .. 1 night (from the clock)
uniform float warm = 0.0;           // dawn and dusk glow at the surface
uniform float sun = 1.0;            // season: brighter rays in summer, softer in winter

varying vec2 lp;

void vertex() {
	lp = VERTEX;
}

bool is_mark(vec4 c, vec3 m) {
	return c.a > 0.99 && all(lessThan(abs(c.rgb - m), vec3(0.004)));
}

// Bright wavy patches, like light focused by ripples on the surface.
float caustic(vec2 p, float t) {
	float a = sin(p.x * 1.9 + t * 0.9 + 2.0 * sin(p.x * 0.43 + t * 0.31) + p.y * 0.6);
	float b = sin(p.x * 1.1 - t * 0.7 + 1.7 * sin(p.x * 0.61 - t * 0.23) - p.y * 0.4);
	return pow(max(0.0, (a + b) * 0.5), 3.0);
}

void fragment() {
	vec4 c = COLOR;
	if (is_mark(c, water_mark)) {
		float t = clamp((lp.y - water_rect.y) / max(1.0, water_rect.w), 0.0, 1.0);
		vec3 col = mix(top_col, bottom_col, t) * (1.0 - 0.12 * t * t);
		col *= mix(1.0, 0.55, night);
		// Darker toward the side glass.
		float x = clamp((lp.x - water_rect.x) / max(1.0, water_rect.z), 0.0, 1.0);
		col *= mix(0.82, 1.0, smoothstep(0.0, 0.22, min(x, 1.0 - x)));
		// Slanted rays drifting slowly, fading with depth.
		float u = (lp.x + (lp.y - water_rect.y) * 0.35) / (cell_h * 5.0);
		float r = sin(u * 1.7 + TIME * 0.21) + sin(u * 2.9 - TIME * 0.13 + 1.3) + sin(u * 0.7 + TIME * 0.07);
		r = smoothstep(0.6, 2.4, r);
		vec3 ray = mix(vec3(0.20, 0.40, 0.52), vec3(0.50, 0.36, 0.20), warm);
		col += ray * r * pow(1.0 - t, 1.3) * 0.42 * sun * (1.0 - night);
		// Night: one faint moonbeam instead.
		float m = (lp.x - water_rect.x - water_rect.z * 0.68 + (lp.y - water_rect.y) * 0.3) / (cell_h * 3.0);
		float beam = exp(-m * m) * (0.85 + 0.15 * sin(TIME * 0.3));
		col += vec3(0.28, 0.34, 0.44) * beam * pow(1.0 - t, 1.1) * 0.16 * night;
		// Dawn and dusk: warm light near the surface.
		col += vec3(0.30, 0.14, 0.04) * warm * pow(1.0 - t, 2.5) * 0.25;
		c = vec4(col, 1.0);
	} else if (is_mark(c, sand_mark)) {
		float k = caustic(lp / cell_h, TIME) * (1.0 - 0.75 * night) * sun;
		c = vec4(bg_col + vec3(0.55, 0.45, 0.25) * k * 0.28, 1.0);
	} else if (lp.y >= sand_top && lp.y < sand_top + sand_h && lp.x > water_rect.x && lp.x < water_rect.x + water_rect.z) {
		c.rgb *= 1.0 + caustic(lp / cell_h, TIME) * 0.8 * (1.0 - 0.75 * night);
	}
	COLOR = c;
}
