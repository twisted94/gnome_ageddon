shader_type spatial;

// ─────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────
uniform vec4 WATER_COL : source_color = vec4(0.04, 0.38, 0.88, 1.0);
uniform vec4 WATER2_COL : source_color = vec4(0.04, 0.35, 0.78, 1.0);
uniform vec4 FOAM_COL  : source_color = vec4(0.81, 0.96, 0.96, 1.0);

// ─────────────────────────────────────────────
// WATER SETTINGS
// ─────────────────────────────────────────────
uniform vec2 tile = vec2(5.0);
uniform float distortion_speed = 2.0;

uniform float wave_speed = 2.0;
uniform float wave_amplitude = 0.5;
uniform float wave_frequency = 1.5;
uniform float time_offset = 0.0;

// Transparency (HTML-safe)
uniform float water_alpha = 0.75;

// Foam controls (approximation)
uniform float foam_strength = 0.6;
uniform float foam_scale = 6.0;

// ─────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────
const float TWOPI = 6.283185307;
const float SIXPI = 18.84955592;

// ─────────────────────────────────────────────
// SIMPLE NOISE (HTML SAFE)
// ─────────────────────────────────────────────
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);

    return mix(
        mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
        mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), u.x),
        u.y
    );
}

// ─────────────────────────────────────────────
// WAVE HEIGHT
// ─────────────────────────────────────────────
float wave_height(vec2 pos, float t) {
    float wx = sin(pos.x * wave_frequency + t * wave_speed);
    float wy = cos(pos.y * wave_frequency + t * wave_speed);
    return (wx + wy) * 0.5 * wave_amplitude;
}

// ─────────────────────────────────────────────
// VERTEX
// ─────────────────────────────────────────────
void vertex() {
    vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
    float wave = wave_height(world.xz, TIME + time_offset);
    VERTEX.y += wave;
}

// ─────────────────────────────────────────────
// CIRCLE FUNCTION (TOON WATER PATTERN)
// ─────────────────────────────────────────────
float circ(vec2 p, vec2 c, float s) {
    vec2 d = abs(p - c);
    d = min(d, 1.0 - d);
    return smoothstep(0.0, 0.002, sqrt(s) - length(d)) * -1.0;
}

// ─────────────────────────────────────────────
// WATER LAYER
// ─────────────────────────────────────────────
float waterlayer(vec2 uv) {
    uv = fract(uv);
    float r = 1.0;

    r += circ(uv, vec2(0.37, 0.27), 0.026);
    r += circ(uv, vec2(0.64, 0.69), 0.011);
    r += circ(uv, vec2(0.43, 0.88), 0.023);
    r += circ(uv, vec2(0.03, 0.54), 0.019);
    r += circ(uv, vec2(0.81, 0.62), 0.002);
    r += circ(uv, vec2(0.15, 0.37), 0.002);
    r += circ(uv, vec2(0.90, 0.23), 0.006);

    return max(r, 0.0);
}

// ─────────────────────────────────────────────
// WATER COLOR
// ─────────────────────────────────────────────
vec4 water(vec2 uv, float t) {
    uv *= 0.25;

    float d1 = mod(uv.x + uv.y, TWOPI);
    float d2 = mod((uv.x + uv.y + 0.25) * 1.3, SIXPI);

    d1 += t * 0.07;
    d2 += t * 0.5;

    vec2 dist = vec2(
        sin(d1) * 0.15 + sin(d2) * 0.05,
        cos(d1) * 0.15 + cos(d2) * 0.05
    );

    vec4 col = mix(WATER_COL, WATER2_COL, waterlayer(uv + dist));
    col = mix(col, FOAM_COL, waterlayer(vec2(1.0) - uv - dist.yx));

    return col;
}

// ─────────────────────────────────────────────
// FRAGMENT
// ─────────────────────────────────────────────
void fragment() {
    vec2 uv = UV * tile;
    vec4 col = water(uv, TIME * distortion_speed);

    // Fake foam using wave + noise (HTML safe)
    float foam = noise(uv * foam_scale + TIME);
    foam = smoothstep(0.6, 1.0, foam) * foam_strength;

    col.rgb = mix(col.rgb, FOAM_COL.rgb, foam);

    ALBEDO = col.rgb;
    ALPHA = water_alpha;
}
