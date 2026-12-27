#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float draw;
    float fill;
    vec4 lineColor;
};

layout(binding = 1) uniform sampler2D orderMap;
layout(binding = 2) uniform sampler2D wallpaper;

void main() {
    vec4 o = texture(orderMap, qt_TexCoord0);
    bool line = o.a > 0.5 && o.r <= draw;

    // phase 1: dim the old wallpaper and draw the outline
    vec4 sketch = line ? vec4(lineColor.rgb, 1.0)
                       : vec4(0.0, 0.0, 0.0, 0.75 * min(draw * 3.0, 1.0));

    // phase 2: colour in the new wallpaper from the centre outwards
    float d = distance(qt_TexCoord0, vec2(0.5)) / 0.7072;
    float reveal = smoothstep(d, d + 0.2, fill * 1.2);

    fragColor = mix(sketch, vec4(texture(wallpaper, qt_TexCoord0).rgb, 1.0), reveal) * qt_Opacity;
}
