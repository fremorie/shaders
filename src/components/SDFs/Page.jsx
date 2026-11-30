import { Canvas } from '@react-three/fiber'
import { OrthographicCamera } from '@react-three/drei'
import { useCreateStore, LevaPanel } from 'leva'

import { SDFsShader } from './SDFsShader'
import { Explanation } from '../layout/Explanation/Explanation'

export function SDFsShaderPage() {
    const store = useCreateStore()
    return (
        <>
            <LevaPanel
                store={store}
                theme={{ sizes: { rootWidth: '350px' } }}
            />
            <Canvas>
                <SDFsShader store={store} />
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
            </Explanation>
        </>
    )
}
