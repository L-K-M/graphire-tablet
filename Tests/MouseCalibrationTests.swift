import Foundation

// swiftc Sources/{MouseCalibration,Settings,Displays}.swift Tests/MouseCalibrationTests.swift -o /tmp/test-calibration && /tmp/test-calibration
@main
enum MouseCalibrationTests {
    static func main() {
        var time: TimeInterval = 0
        var saves = [(rest: Int, cutoff: Int)]()
        let calibration = MouseCalibration(now: { time }) { rest, cutoff in
            saves.append((rest, cutoff))
        }

        func report(_ distance: Int, x: Int) {
            calibration.record(distance: distance, point: CGPoint(x: x, y: 1000))
        }
        func finishSweep() {
            time += 10
            calibration.updateTime()
            precondition(calibration.secondsRemaining == nil)
        }

        calibration.start()
        report(32, x: 100)
        report(35, x: 5000)
        report(25, x: 8000)
        time = 9.9
        calibration.updateTime()
        precondition(calibration.secondsRemaining == 1 && calibration.peakHeight == 7 && saves.isEmpty)
        time = 10
        report(60, x: 8000) // A late packet must finish the previous sweep without extending its peak.
        precondition(saves.count == 1 && saves[0].rest == 32 && saves[0].cutoff == 8)

        calibration.start()
        report(0, x: 100)
        report(0, x: 5000)
        finishSweep()
        precondition(saves.count == 2 && saves[1].cutoff == 1)

        calibration.start()
        finishSweep() // No reports.
        calibration.start()
        report(32, x: 100)
        report(34, x: 102)
        finishSweep() // Stationary jitter.
        calibration.start()
        report(0, x: 100)
        report(63, x: 5000)
        finishSweep() // No representable cutoff above 63.
        calibration.start()
        report(25, x: 100)
        report(27, x: 5000)
        calibration.interrupted()
        finishSweep()
        calibration.start()
        report(25, x: 100)
        report(26, x: 5000)
        calibration.cancel()
        finishSweep()
        precondition(saves.count == 2, "An unsuccessful sweep must keep the previous calibration")
        print("Mouse calibration checks passed")
    }
}
