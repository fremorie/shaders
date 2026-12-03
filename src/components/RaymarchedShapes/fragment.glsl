precision mediump float;

uniform vec2 uResolution;
uniform float uTime;
uniform vec3 uTopRightColor;
uniform vec3 uBottomLeftColor;
uniform vec3 uBottomRightColor;

varying vec2 vUv;

void main() {
    vec3 color = vec3(0.0);

    color = mix(uBottomLeftColor, uBottomRightColor, vUv.x);
    color = mix(color, uTopRightColor, vUv.y * vUv.x);


    gl_FragColor = vec4(pow(color, vec3(1.0 / 2.2)), 1.0);
}
