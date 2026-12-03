precision mediump float;

uniform vec2 uResolution;
uniform float uTime;
uniform vec3 uTopRightColor;
uniform vec3 uBottomLeftColor;
uniform vec3 uBottomRightColor;

varying vec2 vUv;

void main() {
    gl_FragColor = vec4(vUv, 0.0, 1.0);
}
