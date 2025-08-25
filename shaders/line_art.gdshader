shader_type spatial;
render_mode blend_mix,cull_back,depth_draw_always,unshaded;
uniform sampler2D screen : hint_screen_texture, filter_linear;

uniform float edge_low : hint_range(-0.1, 1.0, 0.01) = 0.0;
uniform float edge_high : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform float edge_intensity : hint_range(0.0, 2.0, 0.01) = 1.0;
uniform vec3 line_color : source_color = vec3(0.0);

const float close_dist = 10.0;
const float far_dist = 30.0;
const float far_shrink_factor = 0.6;

const float close_px = 1.0;
const float far_px = 1.25;

#define SCREEN(_pos) textureLod(screen, (_pos), 0.0).rgb

vec3 to_hsv(vec3 c) {
    vec4 K = vec4(0.0, -1.0/3.0, 2.0/3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10;
    return vec3(abs(q.z + (q.w-q.y) / (6.0*d+e)), d/(q.x+e), q.x);
}

vec3 to_rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

#define SQDIFF(a, b) ((a-b)*(a-b))
#define BOX(retval, c, r) { \
        vec2 px = 1.0 / VIEWPORT_SIZE; \
        vec3 s0 = (SCREEN(SCREEN_UV + vec2(-1.0, 0.0) * px * r)); \
        vec3 s1 = (SCREEN(SCREEN_UV + vec2( 1.0, 0.0) * px * r)); \
        vec3 s2 = (SCREEN(SCREEN_UV + vec2( 0.0, 1.0) * px * r)); \
        vec3 s3 = (SCREEN(SCREEN_UV + vec2( 0.0,-1.0) * px * r)); \
        vec3 s4 = (SCREEN(SCREEN_UV + vec2(-0.707, -0.707) * px * r)); \
        vec3 s5 = (SCREEN(SCREEN_UV + vec2( 0.707,  0.707) * px * r)); \
        vec3 s6 = (SCREEN(SCREEN_UV + vec2(-0.707,  0.707) * px * r)); \
        vec3 s7 = (SCREEN(SCREEN_UV + vec2( 0.707, -0.707) * px * r)); \
        retval = sqrt(SQDIFF(c, s0) + SQDIFF(c, s1) + SQDIFF(c, s2) + SQDIFF(c, s3) \
                + (SQDIFF(c, s4) + SQDIFF(c, s5) + SQDIFF(c, s6) + SQDIFF(c, s7))); }

void fragment() {
    vec3 col = SCREEN(SCREEN_UV);
    vec3 hsv = to_hsv(col);
    vec3 close, far;
    BOX(close, col, close_px);
    BOX(far, col, far_px);
    vec3 w = 0.5*close + 0.5*far;
    float mx = length(w) * edge_intensity;
    float dist = distance((vec4(VERTEX, 1.0) * INV_VIEW_MATRIX).xyz, CAMERA_POSITION_WORLD);
    dist = 1.0 - 0.75*clamp((dist-close_dist)/(far_dist-close_dist), 0.0, 1.0);
    mx = smoothstep(edge_low, edge_high, mx);
    ALBEDO = mix(col.rgb, mix(col.rgb, line_color, edge_intensity), dist*mx);
}