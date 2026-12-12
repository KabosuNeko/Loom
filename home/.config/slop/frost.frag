#version 120
// screenshot's region picker: the screen frosted and dimmed, the chosen area left sharp
uniform sampler2D texture; // what slop drew: the border and the -l highlight over the chosen area
uniform sampler2D desktop; // the screen as it was when slop started, stored upside down
uniform vec2 screenSize;
varying vec2 uvCoord;

void main() {
    vec4 sel = texture2D(texture, uvCoord);
    vec2 d = vec2(uvCoord.x, 1.0 - uvCoord.y);
    vec2 px = 4.0 / screenSize;
    vec3 sum = vec3(0.0);
    for (int x = -3; x <= 3; x++)
        for (int y = -3; y <= 3; y++)
            sum += texture2D(desktop, d + vec2(x, y) * px).rgb;
    vec3 base = sel.a > 0.0 ? texture2D(desktop, d).rgb : sum / 49.0 * 0.7;
    gl_FragColor = vec4(mix(base, sel.rgb, sel.a), 1.0);
}
