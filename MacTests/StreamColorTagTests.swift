import CoreMedia
import XCTest

final class StreamColorTagTests: XCTestCase {
    private func description(_ extra: [CFString: Any] = [:]) throws -> CMVideoFormatDescription {
        var extensions: [CFString: Any] = [
            kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms: ["avcC": Data([1, 100, 0, 51])],
        ]
        extensions.merge(extra) { _, new in new }
        var made: CMVideoFormatDescription?
        CMVideoFormatDescriptionCreate(allocator: nil, codecType: kCMVideoCodecType_H264,
                                       width: 2560, height: 1440,
                                       extensions: extensions as CFDictionary, formatDescriptionOut: &made)
        return try XCTUnwrap(made)
    }

    private func transfer(_ description: CMVideoFormatDescription) -> String? {
        CMFormatDescriptionGetExtension(
            description, extensionKey: kCMFormatDescriptionExtension_TransferFunction) as? String
    }

    func testAStreamWithoutColorTagsIsShownAsSRGB() throws {
        let tagged = StreamReceiver.taggedAsSRGB(try description())
        XCTAssertEqual(transfer(tagged), kCMFormatDescriptionTransferFunction_sRGB as String)
        let size = CMVideoFormatDescriptionGetDimensions(tagged)
        XCTAssertEqual([size.width, size.height], [2560, 1440])
        let atoms = CMFormatDescriptionGetExtension(
            tagged, extensionKey: kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms) as? [String: Data]
        XCTAssertEqual(atoms?["avcC"], Data([1, 100, 0, 51]))
    }

    func testAStreamsOwnColorTagsAreKept() throws {
        let own = kCMFormatDescriptionTransferFunction_ITU_R_709_2
        let kept = StreamReceiver.taggedAsSRGB(
            try description([kCMFormatDescriptionExtension_TransferFunction: own]))
        XCTAssertEqual(transfer(kept), own as String)
    }
}
