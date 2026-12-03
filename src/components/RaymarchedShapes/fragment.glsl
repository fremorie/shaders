precision mediump float;

uniform vec2 uResolution;
uniform float uTime;
uniform vec3 uTopRightColor;
uniform vec3 uBottomLeftColor;
uniform vec3 uBottomRightColor;

varying vec2 vUv;

float inverseLerp(float v, float minValue, float maxValue) {
    return (v - minValue) / (maxValue - minValue);
}

float remap(float v, float inMin, float inMax, float outMin, float outMax) {
    float t = inverseLerp(v, inMin, inMax);
    return mix(outMin, outMax, t);
}

float saturate(float x) {
    return clamp(x, 0.0, 1.0);
}

float sdfSphere(vec3 p, float r) {
    return length(p) - r;
}

float sdfTorus( vec3 p, vec2 t ) {
    vec2 q = vec2(length(p.xz)-t.x,p.y);
    return length(q)-t.y;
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

mat3 rotateX(float angle) {
    float sine = sin(angle);
    float cosine = cos(angle);
    return mat3(
        1.0, 0.0,     0.0,
        0.0, cosine, -sine,
        0.0, sine,    cosine
    );
}

mat3 rotateY(float angle) {
    float sine = sin(angle);
    float cosine = cos(angle);
    return mat3(
        cosine, 0.0, sine,
        0.0,    1.0, 0.0,
        -sine,   0.0, cosine
    );
}

mat3 rotateZ(float angle) {
    float sine = sin(angle);
    float cosine = cos(angle);
    return mat3(
        cosine, -sine,  0.0,
        sine,    cosine, 0.0,
        0.0,     0.0,    1.0
    );
}

struct MaterialData {
    vec3 color;
    float dist;
};

MaterialData map(vec3 pos) {
    float sphere = sdfSphere(pos - vec3(-2.0, 0.0, 5.0), 1.0);

    MaterialData result = MaterialData(vec3(1.0), sphere);

    vec3 torusPosition = pos - vec3(0.0, 0.0, 5.0);
    torusPosition = rotateZ(1.4) * torusPosition;
    torusPosition = rotateY(2.4) * torusPosition;
    torusPosition = rotateX(2.0) * torusPosition;
    float torus = sdfTorus(torusPosition, vec2(1.5, 0.5));

    // Torus
    result.color = torus < result.dist ? vec3(0.0) : result.color;
    result.dist = min(result.dist, torus);

    return result;
}

vec3 CalculateNormal(vec3 pos) {
    const float EPS = 0.0001;
    vec3 n = vec3(
        map(pos + vec3(EPS, 0.0, 0.0)).dist - map(pos - vec3(EPS, 0.0, 0.0)).dist,
        map(pos + vec3(0.0, EPS, 0.0)).dist - map(pos - vec3(0.0, EPS, 0.0)).dist,
        map(pos + vec3(0.0, 0.0, EPS)).dist - map(pos - vec3(0.0, 0.0, EPS)).dist
    );

    return normalize(n);
}

const int NUM_STEPS = 256;
const float MAX_DIST = 1000.0;

vec3 RayMarch(vec3 cameraOrigin, vec3 cameraDir) {
    vec3 pos;
    MaterialData material = MaterialData(vec3(0.0), 0.0);

    vec3 skyColor = vec3(0.0);
    skyColor = mix(uBottomLeftColor, uBottomRightColor, vUv.x);
    skyColor = mix(skyColor, uTopRightColor, vUv.y * vUv.x);

    for (int i = 0; i < NUM_STEPS; ++i) {
        pos = cameraOrigin + material.dist * cameraDir;

        MaterialData result = map(pos);

        // Case 1: distToScene < 0, intersected scene
        // BREAK
        if (result.dist < 0.001) {
            break;
        }
        material.color = result.color;
        material.dist += result.dist;


        // Case 2: dist > MAX_DIST, out of the scene entirely
        // RETURN
        if (result.dist > MAX_DIST) {
            return skyColor;
        }

        // Case 3: Loops aroun, in reality, do nothing
    }

    // Finished loop
    vec3 normal = CalculateNormal(pos);
    vec3 lightDir = normalize(vec3(1.0, 2.0, -1.0));

    vec3 color = material.color;

    return color;
}

void main() {
    vec2 pixelCoords = (vUv - 0.5) * uResolution;

    vec3 rayDir = normalize(vec3(pixelCoords * 2.0 / uResolution.y, 1.0));
    vec3 rayOrigin = vec3(0.0);

    vec3 colour = RayMarch(rayOrigin, rayDir);

    gl_FragColor = vec4(pow(colour, vec3(1.0 / 2.2)), 1.0);
}
