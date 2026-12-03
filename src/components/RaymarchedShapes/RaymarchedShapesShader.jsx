import { useEffect, useMemo, useRef } from 'react'
import * as THREE from 'three'
import { useFrame, useThree } from '@react-three/fiber'
import { useControls } from 'leva'
import { RawShaderMaterial } from '../../utils/RawShaderMaterial'

import vertexShader from './vertex.glsl'
import fragmentShader from './fragment.glsl'

const COLOR_DEFAULTS = {
    topRightColor: '#e38c59',
    bottomLeftColor: '#8fa2e8',
    bottomRightColor: '#69dbd1',
    sphereColor: '#de5f12',
    torusColor: '#4c5bba',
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

    useFrame((state) => {
        if (materialRef.current) {
            materialRef.current.uniforms.uTime.value = state.clock.elapsedTime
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
