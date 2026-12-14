import XCTest
@testable import Spindle

final class SettingsTests: XCTestCase {
    /// Once a version is on the App Store, copies on people's devices keep
    /// opening these, so from then on they may never change.
    func testAddressesAreTheOnesPublished() {
        XCTAssertEqual(PublicPages.privacy.absoluteString, "https://magiama9.github.io/spindle-app/privacy/")
        XCTAssertEqual(PublicPages.help.absoluteString, "https://magiama9.github.io/spindle-app/support/")
    }

    func testVersionReadsFromTheApp() {
        XCTAssertEqual(AppVersion.label(from: ["CFBundleShortVersionString": "0.2.0", "CFBundleVersion": "7"]), "Version 0.2.0, build 7")
        XCTAssertEqual(AppVersion.label(from: ["CFBundleShortVersionString": "0.2.0"]), "Version 0.2.0")
        XCTAssertNil(AppVersion.label(from: nil))
    }
}
