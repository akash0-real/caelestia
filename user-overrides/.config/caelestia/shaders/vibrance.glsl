#version 300 es
precision mediump float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 c = texture(tex, v_texcoord);
    float luma = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    float maxC = max(c.r, max(c.g, c.b));
    float minC = min(c.r, min(c.g, c.b));
    float sat = maxC - minC;
    // Boost less-saturated colors more, protect already vivid highlights
    float boost = 1.0 + 0.28 * (1.0 - sat);
    vec3 rgb = mix(vec3(luma), c.rgb, boost);
    fragColor = vec4(clamp(rgb, 0.0, 1.0), c.a);
}
