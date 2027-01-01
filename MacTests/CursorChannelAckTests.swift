import AVFoundation
import XCTest

final class CursorChannelAckTests: XCTestCase {
    private let receiver = StreamReceiver(displayLayer: AVSampleBufferDisplayLayer(),
                                          deviceKind: "Mac", fallbackServiceName: "Test")
    private var acks = 0

    override func setUp() {
        super.setUp()
        Log.captureForTesting { [unowned self] line in
            if line == "cursor channel: receiving datagrams" { acks += 1 }
        }
    }

    override func tearDown() {
        Log.captureForTesting(nil)
        super.tearDown()
    }

    private func datagram(_ sequence: Int) {
        receiver.handleCursorDatagram(Data("{\"type\":\"cursor\",\"v\":0,\"s\":\(sequence)}".utf8))
    }

    func testDatagramIsConfirmedWhenItsTCPCopyArrivedFirst() {
        receiver.applyCursor(["v": 0, "s": NSNumber(value: 1)])
        datagram(1)
        XCTAssertEqual(acks, 1)
    }

    func testAFlowIsConfirmedOnlyOnce() {
        datagram(1)
        datagram(2)
        datagram(2)
        XCTAssertEqual(acks, 1)
    }
}
