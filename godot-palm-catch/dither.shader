shader_type spatial;
render_mode unshaded, cull_disabled;

// Texture from assets/graphics, dithered with a Bayer 8x8 matrix
uniform sampler2D tex : hint_albedo;
uniform float pixel_size = 3.0;
uniform float dither_amount = 0.45;
uniform float shadow_level = 0.6;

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
    // Fake directional light from the normal
    vec3 n = normalize(NORMAL);
    vec3 l = normalize(vec3(0.4, 0.8, 0.5));
    float light = dot(n, l) * 0.5 + 0.5;

    // Chunky pixels, dithered with the Bayer matrix
    float threshold = bayer8(floor(FRAGCOORD.xy / pixel_size));
    float v = light + (threshold - 0.5) * dither_amount;
    float lit = v > 0.5 ? 1.0 : shadow_level;

    vec3 color = texture(tex, UV).rgb;
    ALBEDO = color * lit;
}
