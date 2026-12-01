import { Canvas } from '@react-three/fiber'
import { OrthographicCamera } from '@react-three/drei'

import { CloudyDayShader } from './CloudyDayShader'
import { Explanation } from '../layout/Explanation/Explanation'

export function CloudyDayShaderPage() {
    return (
        <>
            <Canvas>
                <CloudyDayShader />
                <OrthographicCamera makeDefault position={[0, 0, 1]} />
            </Canvas>
            <Explanation title="Credits">
                <p>
                    Made by following{' '}
                    <a target="_blank" href="https://simondev.io">
                        Simon Dev's course
                    </a>
                    .
                </p>
                <p>
                    Everything in the scene (sun, moon, stars and clouds) is
                    drawn with signed distance functions (SDFs).
                </p>
            </Explanation>
        </>
    )
}
