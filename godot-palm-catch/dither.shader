shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec4 base_color : hint_color = vec4(0.9, 0.6, 0.2, 1.0);
uniform vec4 shadow_color : hint_color = vec4(0.3, 0.15, 0.05, 1.0);
uniform vec4 light_color : hint_color = vec4(1.0, 0.95, 0.75, 1.0);
uniform float pixel_size = 3.0;
uniform float dither_amount = 0.45;

// Bayer 8x8 ordered-dither threshold, value in [0, 1)
float bayer2(vec2 a) {
    a = floor(a);
    return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
    return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

float bayer8(vec2 a) {
    return bayer4(0.5 * a) * 0.25 + bayer2(a);
}

void fragment() {
    // Fake directional light from the normal, then quantize to 3 tones
    vec3 n = normalize(NORMAL);
    vec3 l = normalize(vec3(0.4, 0.8, 0.5));
    float light = dot(n, l) * 0.5 + 0.5;

    // Chunky pixels, dithered with the Bayer matrix
    float threshold = bayer8(floor(FRAGCOORD.xy / pixel_size));
    float v = light + (threshold - 0.5) * dither_amount;

    vec3 col = shadow_color.rgb;
    if (v > 0.66) {
        col = light_color.rgb;
    } else if (v > 0.33) {
        col = base_color.rgb;
    }
    ALBEDO = col;
}
