precision mediump float;

uniform vec2 uResolution;
uniform float uTime;

uniform vec3 uBackgroundColor;

varying vec2 vUv;

void main() {
    // 1. Move the center to (0.5, 0.5) by substracting 0.5
    // 2. Change range from [-0.5, 0.5] to [-1, 1] by multiplying by 2
    vec2 uv = (vUv - 0.5) * 2.0;

    // Prevent from deformation on window resize
    uv.x *= uResolution.x / uResolution.y;

    vec3 color = uBackgroundColor;

    gl_FragColor = vec4(color, 1.0);
}
