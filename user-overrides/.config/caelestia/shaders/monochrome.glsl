#version 300 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 c = texture(tex, v_texcoord);
    float gray = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    // Gentle S-curve contrast for crisp e-ink / editorial feel
    gray = clamp((gray - 0.5) * 1.08 + 0.5, 0.0, 1.0);
    fragColor = vec4(vec3(gray), c.a);
}
