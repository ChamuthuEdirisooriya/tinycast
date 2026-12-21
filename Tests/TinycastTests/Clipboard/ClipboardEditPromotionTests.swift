import AppKit
import Testing

@testable import Tinycast

@MainActor
final class ClipboardEditPromotionTests {
    private let scratch: ScratchDirectory
    private let store: ClipboardStore
    private let palette = PaletteState()
    private let board = NSPasteboard.withUniqueName()

    init() throws {
        scratch = try ScratchDirectory("clipboard-edit-promotion")
        store = ClipboardStore(directory: scratch.url)
    }

    isolated deinit {
        store.close()
        board.releaseGlobally()
    }

    @Test(arguments: [true, false])
    func aSavedEditFollowsTheMoveToTopSetting(_ promoting: Bool) async throws {
        store.addText("draft selected", sourceBundleID: nil)
        let item = try #require(store.items.first)
        store.addText("newer row", sourceBundleID: nil)
        palette.prepare(mode: .clipboard)
        let before = store.items.map(\.id)
        store.movesUsedToTop = { promoting }

        let runner = ClipboardEditRunner(
            store: store, palette: palette, pasteboard: board,
            editText: { _ in "final selected" }, showMessage: { _, _ in })
        await runner.edit(item)

        #expect(board.string(forType: .string) == "final selected")
        let after = store.items.map(\.id)
        if promoting {
            #expect(after.first == item.id)
        } else {
            #expect(after == before)
        }
    }
}
