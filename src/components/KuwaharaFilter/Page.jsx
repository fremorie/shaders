import { Suspense } from 'react'
import { Canvas } from '@react-three/fiber'
import { OrthographicCamera, useTexture } from '@react-three/drei'
import { SRGBColorSpace } from 'three'
import { EffectComposer, Vignette } from '@react-three/postprocessing'
import { BlendFunction } from 'postprocessing'
import { useCreateStore, LevaPanel, useControls, folder } from 'leva'

import { Kuwahara } from './Kuwahara'
import { KuwaharaExplanation } from './KuwaharaExplanation'

const CANVAS_SIZE = 512
const IMAGE_PATH = './images/Lenna.png'

function ImagePlane() {
    const imageTexture = useTexture(IMAGE_PATH, (texture) => {
        texture.colorSpace = SRGBColorSpace
    })

    return (
        <mesh>
            {/* With an orthographic camera at zoom 1, one world unit equals one pixel */}
            <planeGeometry args={[CANVAS_SIZE, CANVAS_SIZE]} />
            <meshBasicMaterial map={imageTexture} toneMapped={false} />
        </mesh>
    )
}

useTexture.preload(IMAGE_PATH)

export function KuwaharaFilterPage() {
    const store = useCreateStore()
    const { kuwaharaFilterEnabled } = useControls(
        {
            'Kuwahara filter': folder({
                kuwaharaFilterEnabled: {
                    value: true,
                    label: 'Enabled',
                },
            }),
        },
        { store }
    )

    return (
        <>
            <LevaPanel
                store={store}
                theme={{
                    sizes: { rootWidth: '350px', numberInputMinWidth: '60px' },
                }}
            />
            <div
                style={{
                    width: '100%',
                    height: '100%',
                    background: '#C5996B',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                }}
            >
                <div style={{ width: CANVAS_SIZE, height: CANVAS_SIZE }}>
                    <Canvas>
                        <OrthographicCamera
                            makeDefault
                            position={[0, 0, 1]}
                            zoom={1}
                        />

                        <EffectComposer multisampling={0}>
                            <Vignette
                                offset={0.3}
                                darkness={0.7}
                                blendFunction={BlendFunction.NORMAL}
                            />
                            {kuwaharaFilterEnabled && <Kuwahara />}
                        </EffectComposer>

                        <Suspense fallback={null}>
                            <ImagePlane />
                        </Suspense>
                    </Canvas>
                </div>
            </div>
            <KuwaharaExplanation />
        </>
    )
}
