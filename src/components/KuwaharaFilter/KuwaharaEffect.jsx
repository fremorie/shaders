import { Effect, EffectAttribute } from 'postprocessing'
import { Uniform } from 'three'

import fragmentShader from './shaders/fragment.glsl'

export default class KuwaharaEffect extends Effect {
    constructor() {
        super('KuwaharaEffect', fragmentShader, {
            attributes: EffectAttribute.CONVOLUTION,
            uniforms: new Map([['uPixelRatio', new Uniform(1)]]),
        })
    }

    update(renderer) {
        this.uniforms.get('uPixelRatio').value = renderer.getPixelRatio()
    }
}
