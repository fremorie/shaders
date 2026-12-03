import { Canvas } from '@react-three/fiber'
import { OrthographicCamera } from '@react-three/drei'

import { RaymarchedShapesShader } from './RaymarchedShapesShader'

export function RaymarchedShapesShaderPage() {
    return (
        <>
            <Canvas>
                <RaymarchedShapesShader />
                <OrthographicCamera makeDefault position={[0, 0, 1]} />
            </Canvas>
        </>
    )
}
