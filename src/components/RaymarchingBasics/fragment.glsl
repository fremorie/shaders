precision mediump float;

uniform vec2 uResolution;
uniform float uTime;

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

float sdfSphere(vec3 p, float r) {
    return length(p) - r;
}

float sdfBox( vec3 p, vec3 b ) {
    vec3 q = abs(p) - b;
    return length(max(q,0.0)) + min(max(q.x,max(q.y,q.z)),0.0);
}

float sdTorus( vec3 p, vec2 t ) {
    vec2 q = vec2(length(p.xz)-t.x,p.y);
    return length(q)-t.y;
}

float sdfPlane(vec3 pos) {
    return pos.y;
}

struct MaterialData {
    vec3 color;
    float dist;
};

vec3 RED = vec3(1.0, 0.0, 0.0);
vec3 BLUE = vec3(0.0, 0.0, 1.0);
vec3 GREEN = vec3(0.0, 1.0, 0.0);
vec3 PURPLE = vec3(1.0, 0.0, 1.0);
vec3 GRAY = vec3(0.5);
vec3 WHITE = vec3(1.0);

MaterialData map(vec3 pos) {
    //float dist = sdfSphere(pos - vec3(0.0, 0.0, 5.0), 1.0);
    float box1 = sdfBox(pos - vec3(-2.0, -0.85, 5.0), vec3(1.0));
    float box2 = sdfBox(pos - vec3(2.0, -0.85, 5.0), vec3(1.0));
    float box3 = sdfBox(pos - vec3(2.0, 1.0, 50.0 + sin(uTime) * 25.0), vec3(2.0));
    float plane = sdfPlane(pos - vec3(0.0, -2.0, 0.0));

    vec3 torusPosition = pos - vec3(0.0, 0.0, 5.0);
    torusPosition = rotateZ(1.4) * torusPosition;
    torusPosition = rotateY(2.4) * torusPosition;
    torusPosition = rotateX(2.0) * torusPosition;
    float torus = sdTorus(torusPosition, vec2(1.5, 0.5));

    MaterialData result = MaterialData(GRAY, plane);

    // Box1
    result.color = box1 < result.dist ? RED : result.color;
    result.dist = min(result.dist, box1);

    // Box2
    result.color = box2 < result.dist ? BLUE : result.color;
    result.dist = min(result.dist, box2);

    // Box3
    result.color = box3 < result.dist ? BLUE : result.color;
    result.dist = min(result.dist, box3);

    // Torus
    result.color = torus < result.dist ? PURPLE : result.color;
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

vec3 CalculateLighting(vec3 pos, vec3 normal, vec3 lightColor, vec3 lightDir) {
    float dp = saturate(dot(normal, lightDir));

    return lightColor * dp;
}

float CalculateShadow(vec3 pos, vec3 lightDir) {
    float d = 0.01;
    for (int i = 0; i < 64; ++i) {
        float distanceToScene = map(pos + lightDir * d).dist;

        if (distanceToScene < 0.001) {
            return 0.0;
        }

        d += distanceToScene;
    }

    return 1.0;
}

float CalculateAO(vec3 pos, vec3 normal) {
    float ao = 0.0;
    float stepSize = 0.1;

    for (float i = 0.0; i < 5.0; ++i) {
        float distFactor = 1.0 / pow(2.0, i);

        ao += distFactor * (i * stepSize - map(pos + normal * i * stepSize).dist);
    }

    return 1.0 - ao;
}

const int NUM_STEPS = 256;
const float MAX_DIST = 1000.0;

// Performs sphere tracing for the scene
vec3 RayMarch(vec3 cameraOrigin, vec3 cameraDir) {
    vec3 pos;
    MaterialData material = MaterialData(vec3(0.0), 0.0);

    vec3 skyColor = vec3(0.55, 0.6, 1.0);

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
    vec3 lightColor = WHITE;
    float shadows = CalculateShadow(pos, lightDir);
    vec3 lighting = CalculateLighting(pos, normal, lightColor, lightDir);

    lighting *= shadows;

    float ao = CalculateAO(pos, normal);
    // return vec3(ao);


    vec3 color = material.color * lighting;
    float fogFactor = 1.0 - exp(-pos.z * 0.01);
    color = mix(color, skyColor, fogFactor);

    // return vec3(material.color);
    return color;
}

void main() {
    vec2 pixelCoords = (vUv - 0.5) * uResolution;

    vec3 rayDir = normalize(vec3(pixelCoords * 2.0 / uResolution.y, 1.0));
    vec3 rayOrigin = vec3(0.0);

    vec3 colour = RayMarch(rayOrigin, rayDir);

    gl_FragColor = vec4(pow(colour, vec3(1.0 / 2.2)), 1.0);
}
