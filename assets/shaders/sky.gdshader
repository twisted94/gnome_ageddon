shader_type sky;

// ─────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────
uniform vec3 top_color     : source_color = vec3(0.2, 0.4, 0.8);
uniform vec3 horizon_color : source_color = vec3(0.6, 0.8, 1.0);
uniform vec3 bottom_color  : source_color = vec3(0.9, 0.95, 1.0);

// Sun
uniform vec3 sun_color : source_color = vec3(1.0, 0.85, 0.6);
uniform float sun_size = 0.03;
uniform float sun_intensity = 1.5;

void sky() {

    // Vertical gradient
    float height = clamp(EYEDIR.y, 0.0, 1.0);

    vec3 sky_color =
        mix(bottom_color, horizon_color, smoothstep(0.0, 0.3, height));
    sky_color =
        mix(sky_color, top_color, smoothstep(0.3, 1.0, height));

    // Sun disk (CORRECT VARIABLE)
    float sun_dot = dot(EYEDIR, SUN_DIRECTION);
    float sun = smoothstep(1.0 - sun_size, 1.0, sun_dot);

    sky_color += sun_color * sun * sun_intensity;

    COLOR = sky_color;
}
