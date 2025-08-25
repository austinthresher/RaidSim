shader_type spatial;

#include "common.gdshaderinc"

render_mode blend_mix,
            cull_front,
            skip_vertex_transform,
            ensure_correct_normals,
            unshaded;

const float dist_grow = 0.0025;

// Expand along normals by this amount
uniform float hull_growth : hint_range(0.0, 0.25, 0.001) = 0.01;
uniform float z_clip_center : hint_range(-0.5, 0.5, 0.001) = 0.0;
uniform float z_clip_width : hint_range(0.0, 0.5, 0.001) = 0.05;
uniform float clip_strength : hint_range(0.0, 1.0, 0.001) = 0.75;

// View space offset
uniform vec3 screen_offset = vec3(0.0, 0.0, 0.0);
// Model space offset
uniform vec3 hull_offset = vec3(0.0, 0.0, 0.0);
// Model space scale
uniform vec3 hull_scale = vec3(0.0, 0.0, 0.0);
uniform vec4 hull_color : source_color = vec4(0.0, 0.0, 0.0, 0.99);

//uniform sampler2D depth : hint_depth_texture, filter_linear;

void vertex() {
    vec3 pre = MUL1(MODELVIEW_MATRIX, VERTEX);
    vec3 post = MUL1(MODELVIEW_MATRIX, VERTEX + NORMAL * hull_growth);
    float diff = smoothstep(z_clip_center-z_clip_width, z_clip_center+z_clip_width, post.z-pre.z);
    vec3 clipped = mix(pre, post, diff);
    vec3 v = mix(post, clipped, clip_strength);
    vec3 model_space = MUL1(inverse(MODELVIEW_MATRIX), v) * (1.0 + hull_scale);
    v = MUL1(MODELVIEW_MATRIX, model_space) + MUL0(MODELVIEW_MATRIX, hull_offset) + screen_offset;
    vec4 p = PROJECTION_MATRIX * vec4(v, 1.0);

    POSITION = p;
    NORMAL = -NORMAL;
}

void fragment() {
    ALBEDO = hull_color.rgb;
}