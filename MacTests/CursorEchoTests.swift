import XCTest

final class CursorEchoTests: XCTestCase {
    private let screen = CGRect(x: 1000, y: 0, width: 2560, height: 1440)
    private var echo = CursorEcho()

    func testAMoveIsSentAtOnceAndAStillCursorIsNot() {
        XCTAssertEqual(echo.poll(at: CGPoint(x: 1000, y: 0), in: screen, now: 1),
                       "\"x\":0.0000,\"y\":0.0000,\"v\":1")
        XCTAssertNil(echo.poll(at: CGPoint(x: 1000, y: 0), in: screen, now: 1.008))
        XCTAssertEqual(echo.poll(at: CGPoint(x: 2280, y: 720), in: screen, now: 1.016),
                       "\"x\":0.5000,\"y\":0.5000,\"v\":1")
    }

    func testAStillCursorIsRepeatedToKeepTheReceiversWiFiAwake() {
        let still = CGPoint(x: 2280, y: 720)
        let sent = (0..<125).filter { echo.poll(at: still, in: screen, now: 1 + Double($0) * 0.008) != nil }
        XCTAssertTrue((8...11).contains(sent.count), "\(sent.count) messages in a second")
    }

    func testACursorOnAnotherScreenIsHiddenOnceThenRepeatedAsHidden() {
        let away = CGPoint(x: 10, y: 10)
        _ = echo.poll(at: CGPoint(x: 2280, y: 720), in: screen, now: 1)
        XCTAssertEqual(echo.poll(at: away, in: screen, now: 1.008), "\"v\":0")
        XCTAssertNil(echo.poll(at: away, in: screen, now: 1.016))
        XCTAssertEqual(echo.poll(at: away, in: screen, now: 1.2), "\"v\":0")
    }
}
