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
        add.tap()

        let amount = app.textFields["Contoh: 25000"]
        XCTAssertTrue(amount.waitForExistence(timeout: 5))
        amount.tap()
        amount.typeText("25000")
        app.buttons["Simpan"].tap()

        let row = app.buttons["transaction-row"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.isHittable)
        row.tap()
        XCTAssertTrue(app.navigationBars["Ubah transaksi"].waitForExistence(timeout: 5))
        app.buttons["Batal"].tap()

        app.swipeUp()
        XCTAssertTrue(app.buttons["add-transaction-button"].isHittable)
    }
}
