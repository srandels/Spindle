import LoomKit
import XCTest
@testable import JapanesePack

final class JapanesePackTests: XCTestCase {
    /// Both are kept in people's saved tapestries, so neither may change.
    func testIdsNeverChange() throws {
        let pack = try Japanese.pack()
        XCTAssertEqual(pack.id, "japanese")
        XCTAssertEqual(pack.style.id, "japanese-irezumi")
    }
}
