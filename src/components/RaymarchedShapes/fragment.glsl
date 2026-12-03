precision mediump float;

uniform vec2 uResolution;
uniform float uTime;
uniform vec3 uTopRightColor;
uniform vec3 uBottomLeftColor;
uniform vec3 uBottomRightColor;
uniform vec3 uSphereColor;
uniform vec3 uTorusColor;
uniform vec3 uCursorPosition;

varying vec2 vUv;
varying vec3 vPosition;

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

float opUnion(float d1, float d2) {
    return min(d1, d2);
}

struct MaterialData {
    vec3 color;
    float dist;
};

MaterialData map(vec3 pos) {
    vec3 spherePosition = pos - vec3(3.0 * sin(uTime), cos(uTime), 5.0);
    float sphere = sdfSphere(spherePosition, 0.7);

    MaterialData result = MaterialData(uSphereColor, sphere);

    // Controlled sphere
    float controlledSphere = sdfSphere(pos - uCursorPosition, 0.7);
    result.dist = opUnion(result.dist, controlledSphere);

    // Torus A
    vec3 torusPosition = pos - vec3(2.0, 1.2, 5.0);
    torusPosition = rotateZ(1.4 + uTime * 0.3) * torusPosition;
    torusPosition = rotateY(2.4) * torusPosition;
    torusPosition = rotateX(2.0) * torusPosition;
    float torusA = sdfTorus(torusPosition, vec2(0.8, 0.3));

    // Torus B
    torusPosition = pos - vec3(-2.0, -1.2, 5.0);
    torusPosition = rotateZ(1.4 + uTime * 0.6) * torusPosition;
    torusPosition = rotateY(2.4) * torusPosition;
    torusPosition = rotateX(2.0) * torusPosition;
    float torusB = sdfTorus(torusPosition, vec2(0.8, 0.3));

    // Torus C
    torusPosition = pos - vec3(-0.5, 2.2, 5.0);
    torusPosition = rotateZ(1.4 + uTime * 0.5) * torusPosition;
    torusPosition = rotateY(2.4) * torusPosition;
    torusPosition = rotateX(2.0) * torusPosition;
    float torusC = sdfTorus(torusPosition, vec2(0.8, 0.3));

    float toruses = opUnion(opUnion(torusA, torusB), torusC);

    vec3 sdfColor = mix(uSphereColor, uTorusColor, smoothstep(0.0, 1.0, softMinValue(result.dist, toruses, 10.0)));

    result.dist = softMin(result.dist, toruses, 12.0);
    result.color = sdfColor;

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

    return clamp(lightColor * dp, 0.07, 1.0);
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
const float MAX_DIST = 100.0;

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
    vec3 lightDir = normalize(vec3(1.0, 3.0, -2.0));
    vec3 lightColor = vec3(1.0);
    float shadows = CalculateShadow(pos, lightDir);
    vec3 lighting = CalculateLighting(pos, normal, lightColor, lightDir);

    //lighting *= shadows;

    float ao = CalculateAO(pos, normal);
    //return vec3(ao);

    vec3 specular = vec3(0.0);

    // Specular
    vec3 r = normalize(reflect(-lightDir, normal));
    vec3 cameraPosition = vec3(0.0);
    vec3 viewDir = normalize(cameraPosition - vPosition);
    float phongValue = max(0.0, dot(viewDir, r));
    phongValue = pow(phongValue, 32.0);

    specular += phongValue * 0.15;

    vec3 color = material.color * lighting * ao + specular;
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
