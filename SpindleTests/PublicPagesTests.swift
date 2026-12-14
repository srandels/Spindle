import XCTest
@testable import Spindle

final class PublicPagesTests: XCTestCase {
    /// Copies already on people's devices keep opening these, and the App Store
    /// listing names them, so they may never change.
    func testAddressesAreTheOnesPublished() {
        XCTAssertEqual(PublicPages.privacy.absoluteString, "https://magiama9.github.io/spindle-app/privacy/")
        XCTAssertEqual(PublicPages.help.absoluteString, "https://magiama9.github.io/spindle-app/support/")
    }
}
