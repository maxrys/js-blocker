
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

final class ThisAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        UserDefaultsState.isAppLaunchedOnce_direct = true
        if (Migrations.migration_001()) {
            MainAppState.shared.itemsReload()
        }
    }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if let window = NSWindow.get(ThisApp.WINDOW_MAIN_ID) {
            window.show()
        }
        return true
    }

    func applicationSupportsSecureRestorableState       (_    app: NSApplication) -> Bool { true }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

}

@main struct ThisApp: App {

    static let WINDOW_MAIN_TITLE_LOCALIZED = NSLocalizedString("JS Blocker", comment: "")
    static let WINDOW_MAIN_ID = "main"

    static let messageBoxAddress: MessageBoxAddress = .local(boxID: MessageBoxID(0))
    static let messageIDForCurrentOperation: MessageID = 0
    static let messageIDForImportWarning: MessageID = 1

    @NSApplicationDelegateAdaptor(ThisAppDelegate.self) var appDelegate

    @StateObject private var userDefaultsState = UserDefaultsState.shared

    public var body: some Scene {
        if #available(macOS 13.0, *) {
            return Group {
                Window(Self.WINDOW_MAIN_TITLE_LOCALIZED, id: Self.WINDOW_MAIN_ID) { MainScene() }
                    .commands { AboutView.menuCommand(self.appDelegate) }
            }
        } else {
            return Group {
                WindowGroup { MainScene() }
                    .commands { AboutView.menuCommand(self.appDelegate) }
            }
        }
    }

}
