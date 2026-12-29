#version 300 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec2 uv = v_texcoord;
    // Subtle RGB chromatic aberration
    float ca = 0.0012;
    float r = texture(tex, uv + vec2(ca, 0.0)).r;
    float g = texture(tex, uv).g;
    float b = texture(tex, uv - vec2(ca, 0.0)).b;
    vec3 col = vec3(r, g, b);

    // Crisp horizontal CRT scanlines (1080p tuned)
    float scan = 0.93 + 0.07 * sin(uv.y * 1080.0 * 3.14159);
    col *= scan;

    // Subtle edge vignette
    vec2 d = uv - 0.5;
    float vig = 1.0 - dot(d, d) * 0.45;
    col *= clamp(vig, 0.65, 1.0);

    fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
