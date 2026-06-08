shader_type canvas_item;

uniform vec4 control_rect;
uniform vec2 rect_size;

float is_in_rect(vec2 coord, vec2 p_pos, vec2 p_size) {
    vec2 bottom_left = step(p_pos, coord);
    vec2 top_right = step(coord, p_pos + p_size);
    return bottom_left.x * bottom_left.y * top_right.x * top_right.y;
}

void fragment() {
	vec4 rect_uv = control_rect / vec4(rect_size, rect_size);
	COLOR.a = mix(COLOR.a, 0.0, is_in_rect(UV, rect_uv.xy, rect_uv.zw));
}