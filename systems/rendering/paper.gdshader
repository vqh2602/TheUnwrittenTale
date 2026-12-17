shader_type spatial;
render_mode cull_disabled, specular_disabled;
varying vec3 sheet;
void vertex() {
    sheet = VERTEX;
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
