import CoreGraphics

// Run with: swiftc Sources/PuckMotion.swift Tests/PuckMotionTests.swift -o /tmp/test-puck && /tmp/test-puck
@main
enum PuckMotionTests {
    static func main() {
        var puck = PuckMotion()
        let rest = CGPoint(x: 6200, y: 4900)
        let noise = [0, -2, 5, -4, 1, 3, -6, 4, 0]
        for jitter in noise {
            let raw = CGPoint(x: rest.x + CGFloat(jitter), y: rest.y - CGFloat(jitter))
            precondition(puck.delta(for: raw, resolution: 80, scale: 1.8) == .zero,
                         "A resting puck must stay silent, even at maximum speed")
        }

        // The same stroke should cover the same distance whether sent one count
        // at a time or in a single report, including at sub-point pointer speeds.
        for scale in [0.0375, 0.15, 0.6, 1.8] {
            let slow = travel(stride: 1, scale: scale)
            let fast = travel(stride: 480, scale: scale)
            precondition(slow > 0 && abs(slow - fast) <= 1, "Slow motion lost distance")
        }
        precondition(abs(travel(stride: 10, scale: 1.8) - 3 * travel(stride: 10, scale: 0.6)) <= 3,
                     "Top speed should be three times the previous maximum")

        puck = PuckMotion()
        precondition(puck.delta(for: .zero, resolution: 80, scale: 1.8) == .zero,
                     "First sample after set-down must only establish position")
        print("Puck motion checks passed")
    }

    static func travel(stride step: Int, scale: Double) -> CGFloat {
        var puck = PuckMotion()
        var total: CGFloat = 0
        for x in stride(from: 0, through: 480, by: step) {
            total += puck.delta(for: CGPoint(x: x, y: 0), resolution: 80, scale: scale).dx
        }
        return total
    }
}
