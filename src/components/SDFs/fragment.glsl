precision mediump float;

uniform vec2 uResolution;
uniform float uTime;

uniform vec3 uBackgroundColor;

varying vec2 vUv;

vec3 YELLOW = vec3(1.0, 1.0, 0.5);
vec3 BLUE = vec3(0.25, 0.25, 1.0);
vec3 RED = vec3(1.0, 0.25, 0.25);
vec3 GREEN = vec3(0.25, 1.0, 0.25);
vec3 PURPLE = vec3(1.0, 0.25, 1.0);

float inverseLerp(float v, float minValue, float maxValue) {
    return (v - minValue) / (maxValue - minValue);
}

float remap(float v, float inMin, float inMax, float outMin, float outMax) {
    float t = inverseLerp(v, inMin, inMax);
    return mix(outMin, outMax, t);
}

vec3 BackgroundColor() {
    float distFromCenter = length(abs(vUv - 0.5));

    float vignette = 1.0 - distFromCenter;
    vignette = smoothstep(0.0, 0.7, vignette);
    vignette = remap(vignette, 0.0, 1.0, 0.3, 1.0);

    return vec3(vignette);
}

vec3 drawGrid(vec3 color, vec3 lineColor, float cellSpacing, float lineWidth) {
    vec2 center = vUv - 0.5;
    vec2 cells = abs(fract(center * uResolution / cellSpacing) - 0.5);
    float distToEdge = (0.5 - max(cells.x, cells.y)) * cellSpacing;
    float lines = smoothstep(0.0, lineWidth, distToEdge);

    color = mix(lineColor, color, lines);

    return color;
}

float sdfCircle(vec2 p, float r) {
    return length(p) - r;
}

float sdfLine(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);

    return length(pa - ba * h);
}

float sdfBox(vec2 p, vec2 b) {
    vec2 d = abs(p) - b;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

mat2 rotate2D(float angle) {
    float s = sin(angle);
    float c = cos(angle);
    return mat2(c, -s, s, c);
}

float opUnion(float d1, float d2) {
    return min(d1, d2);
}

float opSubtraction(float d1, float d2) {
    return max(-d1, d2);
}

float opIntersection(float d1, float d2) {
    return max(d1, d2);
}

float softMax(float a, float b, float k) {
    return log(exp(k * a) + exp(k * b)) / k;
}

float softMin(float a, float b, float k) {
    return -softMax(-a, -b, k);
}

float softMinValue(float a, float b, float k) {
    float h = remap(a - b, -1.0 / k, 1.0 / k, 0.0, 1.0);
    return h;
}

void main() {
    vec2 pixelCoords = (vUv - 0.5) * uResolution;

    vec3 color = BackgroundColor();
    color = drawGrid(color, vec3(0.5), 10.0, 1.0);
    color = drawGrid(color, vec3(0.0), 100.0, 2.0);

    float d1 = sdfCircle(pixelCoords - vec2(-300.0, -150.0), 150.0);
    float d2 = sdfCircle(pixelCoords - vec2(300.0, -150.0), 150.0);
    float d3 = sdfCircle(pixelCoords - vec2(0.0, 200.0), 150.0);
    float box = sdfBox(rotate2D(uTime * 0.5) * pixelCoords, vec2(200.0, 100.0));
    float d = opUnion(opUnion(d1, d2), d3);

    vec3 sdfColor = mix(RED, BLUE, smoothstep(0.0, 1.0, softMinValue(box, d, 0.01)));

    d = softMin(box, d, 0.05);
    color = mix(sdfColor * 0.5, color, smoothstep(-1.0, 1.0, d));
    color = mix(sdfColor, color, smoothstep(-5.0, 0.0, d));

//    float d = sdfCircle(pixelCoords, 300.0);
//    color = mix(RED * 0.5, color, smoothstep(-1.0, 1.0, d));
//    color = mix(RED, color, smoothstep(-5.0, 0.0, d));

//    float d = sdfLine(pixelCoords, vec2(-100.0, -50.0), vec2(200.0, -75.0));
//    color = mix(RED, color, step(5.0, d));

//    vec2 pos = pixelCoords - vec2(200.0, 300.0);
//    pos *= rotate2D(uTime * 0.25);
//
//    float d = sdfBox(pos, vec2(300.0, 100.0));
//    color = mix(RED, color, step(0.0, d));


//    // 1. Move the center to (0.5, 0.5) by substracting 0.5
//    // 2. Change range from [-0.5, 0.5] to [-1, 1] by multiplying by 2
//    vec2 uv = (vUv - 0.5) * 2.0;
//
//    // Prevent from deformation on window resize
//    uv.x *= uResolution.x / uResolution.y;
//
//    vec3 color = uBackgroundColor;

    gl_FragColor = vec4(color, 1.0);
}
