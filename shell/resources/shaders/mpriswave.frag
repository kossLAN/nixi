#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 topLeft;
    vec4 topRight;
    vec4 bottomLeft;
    vec4 bottomRight;
    vec4 waveColor;
    vec4 bands0;
    vec4 bands1;
    vec4 bands2;
    vec4 bands3;
    float time;
} ubuf;

const float TAU = 6.28318531;
const int BAND_COUNT = 16;

float band(int i) {
    i = clamp(i, 0, BAND_COUNT - 1);
    vec4 group = i < 4 ? ubuf.bands0 : i < 8 ? ubuf.bands1 : i < 12 ? ubuf.bands2 : ubuf.bands3;
    return group[i - (i / 4) * 4];
}

float spectrum(float x) {
    float p = x * float(BAND_COUNT - 1);
    int i = int(floor(p));
    float t = p - float(i);

    float a = band(i - 1);
    float b = band(i);
    float c = band(i + 1);
    float d = band(i + 2);

    return max(b + 0.5 * t * (c - a + t * (2.0 * a - 5.0 * b + 4.0 * c - d + t * (3.0 * (b - c) + d - a))), 0.0);
}

float waveHeight(float x, float base, float level, float phase, float direction) {
    float t = direction * ubuf.time * TAU;
    return base + 0.45 * level
        + 0.03 * sin(x * 7.0 + t + phase)
        + 0.015 * sin(x * 17.0 - 2.0 * t + phase * 2.0);
}

float belowEdge(float edge, float y) {
    return 1.0 - smoothstep(edge - 0.01, edge, y);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float y = 1.0 - uv.y;

    vec3 color = mix(
        mix(ubuf.topLeft.rgb, ubuf.topRight.rgb, uv.x),
        mix(ubuf.bottomLeft.rgb, ubuf.bottomRight.rgb, uv.x),
        uv.y
    );

    float back = waveHeight(uv.x, 0.14, spectrum(uv.x), 0.0, 1.0);
    float front = waveHeight(uv.x, 0.08, 0.6 * spectrum(1.0 - uv.x), 2.0, -1.0);

    color = mix(color, ubuf.waveColor.rgb, 0.25 * belowEdge(back, y));
    color = mix(color, ubuf.waveColor.rgb, 0.35 * belowEdge(front, y));

    fragColor = vec4(color, 1.0) * ubuf.qt_Opacity;
}
