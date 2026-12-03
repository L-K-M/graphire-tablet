import CoreGraphics

/// Convert Graphire mouse coordinates to relative screen movement.
struct PuckMotion {
    private var anchor: CGPoint?
    private var remainder = CGVector.zero

    mutating func delta(for raw: CGPoint, resolution: Double, scale: Double) -> CGVector {
        guard let previous = anchor else {
            anchor = raw
            return .zero
        }

        // The stationary puck wanders by several tablet counts. Keep the anchor inside
        // a small band around each sample. Slow travel accumulates until it leaves the band.
        let margin = 0.15 * resolution  // 0.15 mm on the tablet
        let next = CGPoint(x: min(max(previous.x, raw.x - margin), raw.x + margin),
                           y: min(max(previous.y, raw.y - margin), raw.y + margin))
        anchor = next

        // Keep sub-point movement even when the shared cursor is read back at whole points.
        let dx = (next.x - previous.x) * scale + remainder.dx
        let dy = (next.y - previous.y) * scale + remainder.dy
        let result = CGVector(dx: dx.rounded(.towardZero), dy: dy.rounded(.towardZero))
        remainder = CGVector(dx: dx - result.dx, dy: dy - result.dy)
        return result
    }
}
