import { useEffect, useMemo, useRef } from 'react'
import * as THREE from 'three'
import { useFrame, useThree } from '@react-three/fiber'
import { useControls } from 'leva'
import { RawShaderMaterial } from '../../utils/RawShaderMaterial'

import vertexShader from './vertex.glsl'
import fragmentShader from './fragment.glsl'

const COLOR_DEFAULTS = {
    topRightColor: '#d0acac',
    bottomLeftColor: '#706b81',
    bottomRightColor: '#0f433f',
    sphereColor: '#9fd8d6',
    torusColor: '#9b7fb4',
}

export function RaymarchedShapesShader({ store }) {
    const { width, height } = useThree((state) => state.viewport)
    const materialRef = useRef(null)

    const uniforms = useMemo(
        () => ({
            uTime: new THREE.Uniform(0),
            uResolution: new THREE.Uniform(new THREE.Vector2(width, height)),
            uTopRightColor: new THREE.Uniform(
                new THREE.Color(COLOR_DEFAULTS.topRightColor)
            ),
            uBottomLeftColor: new THREE.Uniform(
                new THREE.Color(COLOR_DEFAULTS.bottomLeftColor)
            ),
            uBottomRightColor: new THREE.Uniform(
                new THREE.Color(COLOR_DEFAULTS.bottomRightColor)
            ),
            uSphereColor: new THREE.Uniform(
                new THREE.Color(COLOR_DEFAULTS.sphereColor)
            ),
            uTorusColor: new THREE.Uniform(
                new THREE.Color(COLOR_DEFAULTS.torusColor)
            ),
            uCursorPosition: new THREE.Uniform(new THREE.Vector3(0, 0, 5)),
        }),
        // eslint-disable-next-line react-hooks/exhaustive-deps
        [] // intentionally empty: uniform objects are created once; useEffect mutates .value to sync controls
    )

    const {
        uTopRightColor,
        uBottomLeftColor,
        uBottomRightColor,
        uSphereColor,
        uTorusColor,
    } = useControls(
        {
            uTopRightColor: COLOR_DEFAULTS.topRightColor,
            uBottomLeftColor: COLOR_DEFAULTS.bottomLeftColor,
            uBottomRightColor: COLOR_DEFAULTS.bottomRightColor,
            uSphereColor: COLOR_DEFAULTS.sphereColor,
            uTorusColor: COLOR_DEFAULTS.torusColor,
        },
        { store }
    )

    useEffect(() => {
        if (materialRef.current) {
            materialRef.current.uniforms.uResolution.value.x = width
            materialRef.current.uniforms.uResolution.value.y = height

            materialRef.current.uniforms.uTopRightColor.value.set(
                uTopRightColor
            )
            materialRef.current.uniforms.uBottomLeftColor.value.set(
                uBottomLeftColor
            )
            materialRef.current.uniforms.uBottomRightColor.value.set(
                uBottomRightColor
            )
            materialRef.current.uniforms.uSphereColor.value.set(uSphereColor)
            materialRef.current.uniforms.uTorusColor.value.set(uTorusColor)
        }
    }, [
        width,
        height,
        uTopRightColor,
        uBottomLeftColor,
        uBottomRightColor,
        uSphereColor,
        uTorusColor,
    ])

    useFrame((state, delta) => {
        if (materialRef.current) {
            materialRef.current.uniforms.uTime.value = state.clock.elapsedTime

            const pointerX = state.pointer.x;
            const pointerY = state.pointer.y;
            const aspect = width / height
            const depth = 5
            const followSpeed = 5 // higher = catches up faster

            const cursorPosition = materialRef.current.uniforms.uCursorPosition.value
            cursorPosition.x = THREE.MathUtils.damp(cursorPosition.x, pointerX * aspect * depth, followSpeed, delta)
            cursorPosition.y = THREE.MathUtils.damp(cursorPosition.y, pointerY * depth, followSpeed, delta)
            cursorPosition.z = depth
        }
    })

    return (
        <mesh scale={[width, height, 1]}>
            <planeGeometry />
            <RawShaderMaterial
                ref={materialRef}
                vertexShader={vertexShader}
                fragmentShader={fragmentShader}
                uniforms={uniforms}
            />
        </mesh>
    )
}
