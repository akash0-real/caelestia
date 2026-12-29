#version 300 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 c = texture(tex, v_texcoord);
    // Warm late-night color temperature (~4000K feel)
    vec3 warm = vec3(c.r * 1.04, c.g * 0.94, c.b * 0.78);
    fragColor = vec4(clamp(warm, 0.0, 1.0), c.a);
}
