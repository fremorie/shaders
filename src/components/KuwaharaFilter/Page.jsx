import { Suspense } from 'react'
import { Canvas } from '@react-three/fiber'
import { OrthographicCamera, useTexture } from '@react-three/drei'
import { SRGBColorSpace } from 'three'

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
    return (
        <div
            style={{
                width: '100%',
                height: '100%',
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
                    <Suspense fallback={null}>
                        <ImagePlane />
                    </Suspense>
                </Canvas>
            </div>
        </div>
    )
}
