shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform float thickness = 0.006;
uniform vec3 line_color : source_color = vec3(.18,.10,.22);
void vertex(){
    VERTEX += NORMAL * thickness;
    vec4 pos = MODELVIEW_MATRIX * vec4(VERTEX,1.0);
    pos.z -= thickness * 1.34;
    POSITION = PROJECTION_MATRIX*pos;
}
void fragment(){
    ALBEDO = line_color + COLOR.rgb*COLOR.rgb*.10;
}
