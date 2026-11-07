import { Explanation } from '../layout/Explanation/Explanation'

import './KuwaharaExplanation.css'

const GRID_CELLS = 15
const CELL_SIZE = 12
const GRID_SIZE = GRID_CELLS * CELL_SIZE
const CENTER_CELL = 7
const QUADRANT_CELLS = 8

const QUADRANTS = [
    { name: 'top-left', column: 0, row: 0, color: '#ff6b6b' },
    { name: 'top-right', column: 7, row: 0, color: '#4dabf7' },
    { name: 'bottom-left', column: 0, row: 7, color: '#69db7c' },
    { name: 'bottom-right', column: 7, row: 7, color: '#ffd43b' },
]

function GridLines() {
    return Array.from({ length: GRID_CELLS + 1 }, (_, lineIndex) => {
        const linePosition = lineIndex * CELL_SIZE
        return (
            <g key={lineIndex} stroke="rgba(255, 255, 255, 0.15)">
                <line
                    x1={linePosition}
                    y1={0}
                    x2={linePosition}
                    y2={GRID_SIZE}
                />
                <line
                    x1={0}
                    y1={linePosition}
                    x2={GRID_SIZE}
                    y2={linePosition}
                />
            </g>
        )
    })
}

function CenterPixel() {
    return (
        <rect
            x={CENTER_CELL * CELL_SIZE}
            y={CENTER_CELL * CELL_SIZE}
            width={CELL_SIZE}
            height={CELL_SIZE}
            fill="#ffffff"
        />
    )
}

function QuadrantsDiagram() {
    return (
        <svg
            className="kuwahara-explanation__diagram"
            viewBox={`-1 -1 ${GRID_SIZE + 2} ${GRID_SIZE + 2}`}
            role="img"
            aria-label="A 15 by 15 pixel neighborhood split into four overlapping 8 by 8 quadrants that share the center pixel"
        >
            <GridLines />
            {QUADRANTS.map((quadrant) => (
                <rect
                    key={quadrant.name}
                    x={quadrant.column * CELL_SIZE}
                    y={quadrant.row * CELL_SIZE}
                    width={QUADRANT_CELLS * CELL_SIZE}
                    height={QUADRANT_CELLS * CELL_SIZE}
                    fill={quadrant.color}
                    fillOpacity={0.25}
                    stroke={quadrant.color}
                    strokeWidth={2}
                />
            ))}
            <CenterPixel />
        </svg>
    )
}

export function KuwaharaExplanation() {
    return (
        <Explanation title="How it works" className="kuwahara-explanation">
            <h2>1. Split the neighborhood into quadrants</h2>
            <p>
                Around each pixel, take four 8×8 quadrants that all share that
                pixel.
            </p>
            <figure className="kuwahara-explanation__figure">
                <QuadrantsDiagram />
            </figure>

            <h2>2. Get each quadrant's mean and variance</h2>
            <p>
                One loop with a running sum and sum of squares, then{' '}
                <code>variance = mean(x²) − mean(x)²</code>. The RGB variance
                gets collapsed into one number with luminance weights.
            </p>
            <pre>
                <code>{`sum += sampleColor;
sumOfSquares += sampleColor * sampleColor;
// ...
vec3 colorVariance = sumOfSquares / SAMPLES_PER_QUADRANT - meanColor * meanColor;
float perceivedVariance = dot(colorVariance, vec3(0.299, 0.587, 0.114));`}</code>
            </pre>

            <h2>3. Use the calmest quadrant</h2>
            <p>
                The pixel becomes the mean color of the quadrant with the lowest
                variance. Quadrants that cross an edge have high variance, so
                they lose, and nothing gets averaged across the edge. That's why
                edges stay sharp.
            </p>
        </Explanation>
    )
}
