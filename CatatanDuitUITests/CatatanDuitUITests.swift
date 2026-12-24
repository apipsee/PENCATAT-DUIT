import XCTest

final class CatatanDuitUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testControlsTransactionAndScrolling() {
        let app = XCUIApplication()
        app.launch()

        let theme = app.buttons["Ganti tema terang/gelap"]
        XCTAssertTrue(theme.waitForExistence(timeout: 5))
        XCTAssertTrue(theme.isHittable)

        let stats = app.buttons["Statistik"]
        XCTAssertTrue(stats.isHittable)
        stats.tap()
        XCTAssertTrue(app.buttons["TUTUP"].waitForExistence(timeout: 5))
        app.buttons["TUTUP"].tap()

        let menu = app.buttons["Menu"]
        XCTAssertTrue(menu.isHittable)
        menu.tap()
        XCTAssertTrue(app.buttons["TUTUP"].waitForExistence(timeout: 5))
        app.buttons["TUTUP"].tap()

        let add = app.buttons["add-transaction-button"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        XCTAssertTrue(add.isHittable)
        for index in 1...10 {
            add.tap()
            let amount = app.textFields["Contoh: 25000"]
            XCTAssertTrue(amount.waitForExistence(timeout: 5))
            amount.tap()
            amount.typeText("\(index * 25000)")
            app.buttons["Simpan"].tap()
            XCTAssertTrue(app.buttons["transaction-row"].firstMatch.waitForExistence(timeout: 5))
        }

        XCTAssertGreaterThanOrEqual(app.buttons["transaction-row"].count, 10)
        app.swipeUp()
        app.swipeUp()

        guard let visibleRow = app.buttons["transaction-row"].allElementsBoundByIndex.first(where: { $0.isHittable }) else {
            XCTFail("No transaction row is tappable after scrolling")
            return
        }
        visibleRow.tap()
        XCTAssertTrue(app.navigationBars["Ubah transaksi"].waitForExistence(timeout: 5))
        app.buttons["Batal"].tap()

        XCTAssertTrue(app.buttons["add-transaction-button"].isHittable)
    }
}
