import AVFoundation
import MediaPlayer
import XCTest
@testable import Spindle

final class ListeningTests: XCTestCase {
    func testOnlyLosingHeadphonesToTheSpeakerStopsAStory() {
        XCTAssertTrue(AudioSession.wouldBlare(from: [.bluetoothA2DP], to: [.builtInSpeaker]))
        XCTAssertTrue(AudioSession.wouldBlare(from: [.headphones], to: [.builtInSpeaker]))
        XCTAssertFalse(AudioSession.wouldBlare(from: [.builtInSpeaker], to: [.bluetoothA2DP]), "putting headphones on")
        XCTAssertFalse(AudioSession.wouldBlare(from: [.headphones], to: [.bluetoothA2DP]), "from one pair to another")
        XCTAssertFalse(AudioSession.wouldBlare(from: [], to: [.builtInSpeaker]))
    }

    func testGalleryMusicPlaysWhileLookedAtAndStopsWhenLeft() {
        let music = FakeMusic()
        let gallery = GalleryMusic(music: music)
        gallery.begin(title: "Theseus")
        XCTAssertTrue(music.running)
        XCTAssertEqual(music.volume, GalleryMusic.volume)
        gallery.screen(visible: false)
        XCTAssertFalse(music.running)
        gallery.screen(visible: true)
        XCTAssertTrue(music.running)
        gallery.pause()
        gallery.screen(visible: false)
        gallery.screen(visible: true)
        XCTAssertFalse(music.running, "a pause outlasts leaving the app")
        gallery.play()
        XCTAssertEqual(music.starts, 3)
        gallery.end()
        XCTAssertFalse(music.running)
        gallery.screen(visible: true)
        XCTAssertFalse(music.running)
    }

    func testAnEarlierHolderCannotSilenceALaterOne() {
        let first = AudioSession.shared.activate()
        let second = AudioSession.shared.activate()
        XCTAssertNotEqual(first, second)
        AudioSession.shared.setNowPlaying(title: "The later one")
        AudioSession.shared.deactivate(first)
        let waited = expectation(description: "past the moment of letting go")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { waited.fulfill() }
        waitForExpectations(timeout: 3)
        XCTAssertNotNil(MPNowPlayingInfoCenter.default().nowPlayingInfo)
        AudioSession.shared.deactivate(second)
    }
}
