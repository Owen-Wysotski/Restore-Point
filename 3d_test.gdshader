shader_type spatial;
render_mode unshaded;

uniform sampler2D subviewport_texture : hint_default_white;

void fragment() {
    vec4 tex_color = texture(subviewport_texture, SCREEN_UV);
    ALPHA = tex_color.a;
}