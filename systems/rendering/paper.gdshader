shader_type spatial;
render_mode cull_disabled, specular_disabled;
instance uniform float breeze_clock = 0.0;
instance uniform float gust_center = -100.0;
varying vec3 sheet;
void vertex() {
    sheet = VERTEX;
    float weight = COLOR.a;
    if (weight > 0.0) {
        float phase = breeze_clock * 1.75 + VERTEX.x * 0.57 + VERTEX.z * 0.62;
        float gust = 1.0 - smoothstep(0.1, 3.8, abs(VERTEX.x - gust_center));
        VERTEX.x += weight * (0.115 * sin(phase) + gust * (0.40 + 0.12 * sin(phase * 2.3)));
        VERTEX.z += weight * (0.035 * cos(phase) + gust * 0.09);
    }
}
void fragment() {
    vec3 p = floor(sheet * 95.0);
    vec3 h = fract(p * vec3(.1031,.1030,.0973));
    h += dot(h, h.yzx + 33.33);
    float fiber = fract((h.x+h.y)*h.z);
    ALBEDO = COLOR.rgb * (.93 + .14 * fiber);
    ROUGHNESS = 1.0;
    if (!FRONT_FACING) NORMAL = -NORMAL;
}
