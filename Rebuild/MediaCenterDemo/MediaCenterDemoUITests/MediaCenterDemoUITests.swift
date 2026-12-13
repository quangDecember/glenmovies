import XCTest

/// Runs on bundled feeds, a silent player and an in-memory store (`-MediaCenterDemoFixtures`): no network, no sound,
/// and every launch starts with IGN Movie Reviews and an empty Up Next. Every test keeps a screenshot for review.
final class MediaCenterDemoUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testLibraryOpensAShowsEpisodes() {
        let app = launch()

        openIGN(in: app)

        XCTAssertTrue(episode("Superman Review", in: app).exists)
        attach(app, name: "IGN episodes")
    }

    @MainActor func testPlayNextAndPlayLastBuildUpNextInOrder() {
        let app = launch()
        openIGN(in: app)

        queue("Superman Review", with: "Play Last", in: app)
        queue("Silent Night Review", with: "Play Last", in: app)
        queue("Clayface Review", with: "Play Next", in: app)

        // Nothing plays yet, so the mini player offers the top of Up Next.
        let miniPlayer = app.descendants(matching: .any)["mediaCenter.miniPlayer"]
        XCTAssertTrue(miniPlayer.waitForExistence(timeout: 5))
        XCTAssertTrue(miniPlayer.staticTexts["Clayface Review"].exists)
        attach(app, name: "Queued from the episode list")

        openNowPlaying(in: app)
        XCTAssertEqual(upNextTitles(in: app), ["Clayface Review", "Superman Review", "Silent Night Review"])
        attach(app, name: "Up Next in order")
    }

    @MainActor func testSwipingRightOffersPlayNextAndPlayLast() {
        let app = launch()
        openIGN(in: app)
        let superman = episode("Superman Review", in: app)

        // A short drag reveals the actions; a full swipe would run Play Next straight away.
        superman.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: superman.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.5)))
        let playLast = app.buttons["Play Last"]
        XCTAssertTrue(playLast.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Play Next"].exists)
        attach(app, name: "Swipe actions")
        playLast.tap()

        openNowPlaying(in: app)
        XCTAssertEqual(upNextTitles(in: app), ["Superman Review"])
    }

    @MainActor func testPlayingAnEpisodeShowsTheMiniPlayerThenNowPlaying() {
        let app = launch()
        openIGN(in: app)
        queue("Superman Review", with: "Play Last", in: app)

        episode("Clayface Review", in: app).tap()

        let miniPlayer = app.descendants(matching: .any)["mediaCenter.miniPlayer"]
        XCTAssertTrue(miniPlayer.waitForExistence(timeout: 5))
        XCTAssertTrue(miniPlayer.staticTexts["Clayface Review"].exists)
        // The silent engine never reports the audio ready, so the episode stays loading until paused.
        XCTAssertEqual(miniPlayer.buttons["mediaCenter.miniPlayer.playPause"].label, "Loading")
        XCTAssertTrue(miniPlayer.buttons["mediaCenter.miniPlayer.next"].exists)
        attach(app, name: "Mini player")

        openNowPlaying(in: app)
        let nowPlaying = app.descendants(matching: .any)["mediaCenter.nowPlaying"]
        XCTAssertTrue(nowPlaying.waitForExistence(timeout: 5))
        XCTAssertTrue(nowPlaying.staticTexts["Clayface Review"].exists)
        XCTAssertEqual(upNextTitles(in: app), ["Superman Review"])
        attach(app, name: "Now Playing with Up Next")

        app.buttons["mediaCenter.nowPlaying.next"].tap()
        XCTAssertTrue(nowPlaying.staticTexts["Superman Review"].waitForExistence(timeout: 5))
        XCTAssertEqual(upNextTitles(in: app), [])
    }

    @MainActor func testRemovingAndClearingUpNext() {
        let app = launch()
        openIGN(in: app)
        queue("Clayface Review", with: "Play Last", in: app)
        queue("Superman Review", with: "Play Last", in: app)
        queue("Silent Night Review", with: "Play Last", in: app)
        openNowPlaying(in: app)

        upNextRows(in: app).firstMatch.swipeLeft()
        if app.buttons["Delete"].waitForExistence(timeout: 2) { app.buttons["Delete"].tap() }
        XCTAssertTrue(wait(until: upNextTitles(in: app) == ["Superman Review", "Silent Night Review"]))

        app.buttons["mediaCenter.upNext.clear"].tap()
        XCTAssertTrue(app.staticTexts["Nothing Up Next"].waitForExistence(timeout: 5))
        attach(app, name: "Up Next cleared")
    }

    @MainActor func testAddingAShowByItsFeedURL() {
        let app = launch()
        XCTAssertTrue(show("IGN Movie Reviews", in: app).waitForExistence(timeout: 10))

        addShow("https://example.com/fixture-show.xml", in: app)
        XCTAssertTrue(show("Fixture Show", in: app).waitForExistence(timeout: 5))
        attach(app, name: "Show added")

        addShow("not a feed", in: app)
        XCTAssertTrue(app.alerts["Couldn't Add Show"].waitForExistence(timeout: 5))
        attach(app, name: "Invalid feed URL")
    }

    @MainActor func testComponentsTabOpensAPreview() {
        let app = launch()
        let tab = app.tabBars.buttons["Components"]
        XCTAssertTrue(tab.waitForExistence(timeout: 10))
        tab.tap()

        let preview = app.buttons["mediaCenterDemo.catalog.nowPlaying"]
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        preview.tap()

        XCTAssertTrue(app.descendants(matching: .any)["mediaCenter.nowPlaying"].waitForExistence(timeout: 5))
        attach(app, name: "Now Playing preview")
    }

    // MARK: - Helpers

    @MainActor private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-MediaCenterDemoFixtures"]
        app.launch()
        return app
    }

    @MainActor private func show(_ title: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(identifier: "mediaCenter.show").matching(titled(title)).firstMatch
    }

    /// An episode row; its accessibility label starts with the title, then the show, date and summary.
    @MainActor private func episode(_ title: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(identifier: "mediaCenter.episode").matching(titled(title)).firstMatch
    }

    @MainActor private func upNextRows(in app: XCUIApplication) -> XCUIElementQuery {
        app.buttons.matching(identifier: "mediaCenter.upNext.episode")
    }

    /// Up Next's episode titles, top to bottom.
    @MainActor private func upNextTitles(in app: XCUIApplication) -> [String] {
        upNextRows(in: app).allElementsBoundByIndex.compactMap { row in
            ["Clayface Review", "Superman Review", "Silent Night Review"].first { row.label.hasPrefix($0) }
        }
    }

    private func titled(_ title: String) -> NSPredicate {
        NSPredicate(format: "label BEGINSWITH %@", title)
    }

    @MainActor private func openIGN(in app: XCUIApplication) {
        let ign = show("IGN Movie Reviews", in: app)
        XCTAssertTrue(ign.waitForExistence(timeout: 10))
        ign.tap()
        XCTAssertTrue(episode("Clayface Review", in: app).waitForExistence(timeout: 10))
    }

    /// Touches and holds the episode, then picks `action` from its menu.
    @MainActor private func queue(_ title: String, with action: String, in app: XCUIApplication) {
        let row = episode(title, in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.press(forDuration: 1)
        let button = app.buttons[action]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.tap()
        XCTAssertTrue(button.waitForNonExistence(timeout: 5))
    }

    @MainActor private func openNowPlaying(in app: XCUIApplication) {
        let open = app.buttons["mediaCenter.miniPlayer.open"]
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        open.tap()
        XCTAssertTrue(app.buttons["mediaCenter.nowPlaying.done"].waitForExistence(timeout: 5))
    }

    @MainActor private func addShow(_ url: String, in app: XCUIApplication) {
        app.buttons["mediaCenter.addShow"].tap()
        let field = app.alerts.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.typeText(url)
        app.alerts.buttons["Add"].tap()
    }

    /// Polls `condition` until it holds or `timeout` passes.
    @MainActor private func wait(until condition: @autoclosure () -> Bool, timeout: TimeInterval = 5) -> Bool {
        let deadline = Date.now.addingTimeInterval(timeout)
        while !condition() {
            guard Date.now < deadline else { return false }
            RunLoop.current.run(until: .now.addingTimeInterval(0.2))
        }
        return true
    }

    @MainActor private func attach(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
