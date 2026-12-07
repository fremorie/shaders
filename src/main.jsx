import { createRoot } from 'react-dom/client'
import './App.css'
import { TerrariumTransmissionMaterial } from './other/TerrariumTransmissionMaterial'
import { TerrariumTransmissionNodeMaterial } from './other/TerrariumTransmissionNodeMaterial'

// Add ?webgpu to the URL for the WebGPU version of the scene
const rendersWithWebGPU = new URLSearchParams(window.location.search).has(
    'webgpu'
)

createRoot(document.getElementById('root')).render(
    rendersWithWebGPU ? (
        <TerrariumTransmissionNodeMaterial />
    ) : (
        <TerrariumTransmissionMaterial />
    )
)
