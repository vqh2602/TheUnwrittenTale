shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
void fragment() {
    float r = length(UV * 2.0 - 1.0);
    ALBEDO = vec3(0.028, 0.022, 0.009);
    ALPHA = 0.68 * pow(max(0.0, 1.0 - r * r), 3.0);
}
