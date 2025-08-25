shader_type spatial;
render_mode blend_mix,depth_draw_opaque,cull_back,unshaded;
uniform vec4 color : source_color = vec4(1.0);
uniform float shading_intensity : hint_range(-1.0, 1.0, 0.01) = 0.1;
uniform float after_low : hint_range(0.0, 0.9, 0.01) = 0.2;
uniform float after_high : hint_range(0.1, 1.0, 0.01) = 0.5;
uniform float before_low : hint_range(0.0, 0.9, 0.01) = 0.4;
uniform float before_high : hint_range(0.1, 1.0, 0.01) = 0.7;
uniform float shading_exponent : hint_range(0.01, 4.0, 0.01) = 2.0;
uniform sampler2D texture : filter_linear_mipmap, source_color;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset;
uniform float alpha_scissor_threshold : hint_range(0.0, 0.99, 0.01) = 0.9;

void vertex() {
	UV=UV*uv_scale.xy+uv_offset.xy;
}

void fragment() {
    vec4 col = texture(texture, UV) * color * COLOR;
    float shade = smoothstep(before_low, before_high, dot(VIEW, NORMAL));
    shade = smoothstep(after_low, after_high, pow(shade, shading_exponent));
    ALBEDO = mix(col, color*shade, shading_intensity).rgb;
    ALPHA = col.a;
    ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;
}