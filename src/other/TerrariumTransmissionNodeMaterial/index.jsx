import { Canvas } from '@react-three/fiber'
import { OrbitControls } from '@react-three/drei'
import { Suspense } from 'react'
import { NoToneMapping } from 'three/webgpu'
import { Experience } from './Experience'

export function TerrariumTransmissionNodeMaterial() {
    return (
        <Canvas
            camera={{
                fov: 45,
                near: 0.1,
                far: 31,
                position: [3.8, 1.6, -1.5],
            }}
            // Fiber 10 has no `flat` prop: NoToneMapping is what it used to set
            renderer={{ stencil: true, toneMapping: NoToneMapping }}
            // The renderer is initialized by now, so its backend is final:
            // WebGPURenderer falls back to WebGL2 when WebGPU is unavailable
            onCreated={(state) => {
                const backend = state.renderer.backend
                console.log(
                    `Renderer backend: ${backend.isWebGPUBackend ? 'WebGPU' : 'WebGL2 (fallback)'}`,
                    backend
                )
            }}
        >
            <OrbitControls
                makeDefault
                maxDistance={30}
                minDistance={2}
                target={[0, 1.2, 0]}
            />

            <Suspense fallback={null}>
                <Experience />
            </Suspense>
        </Canvas>
    )
}
