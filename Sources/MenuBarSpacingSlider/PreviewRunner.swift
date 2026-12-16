import Cocoa

/// Runs as a short-lived accessory process (`--preview <spacing> <padding> <parentPid>`)
/// so `NSSystemStatusBar` reads fresh volatile defaults for live menu bar preview icons.
enum PreviewRunner {
    static func run(spacing: Int, padding: Int, parentPid: pid_t) {
        // Set volatile argument domain before touching NSStatusBar.system,
        // because AppKit caches status item spacing once per process lifetime.
        UserDefaults.standard.setVolatileDomain(
            [
                "NSStatusItemSpacing": spacing,
                "NSStatusItemSelectionPadding": padding
            ],
            forName: UserDefaults.argumentDomain
        )

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)

        var items: [NSStatusItem] = []
        let symbols = ["star.fill", "circle.grid.2x2.fill"]
        for sym in symbols {
            let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
            if let btn = item.button {
                let img = NSImage(systemSymbolName: sym, accessibilityDescription: "间距预览")
                img?.isTemplate = true
                btn.image = img
                btn.toolTip = "预览图标（Spacing: \(spacing) px，退出应用后自动移除）"
            }
            items.append(item)
        }

        // Auto-exit if parent process terminates unexpectedly.
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            if kill(parentPid, 0) != 0 {
                for item in items {
                    NSStatusBar.system.removeStatusItem(item)
                }
                NSApp.terminate(nil)
            }
        }

        signal(SIGTERM, SIG_IGN)
        let termSource = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        termSource.setEventHandler {
            for item in items {
                NSStatusBar.system.removeStatusItem(item)
            }
            NSApp.terminate(nil)
        }
        termSource.resume()

        withExtendedLifetime((items, termSource)) {
            app.run()
        }
    }
}
