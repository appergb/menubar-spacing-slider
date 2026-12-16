import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow?
    let vm = SliderViewModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let view = MenuBarSpacingView(vm: vm)
        let hosting = NSHostingController(rootView: view)
        let win = NSWindow(contentViewController: hosting)
        win.title = "菜单栏图标间距调节"
        win.styleMask = [.titled, .closable, .miniaturizable]
        win.level = .floating
        win.isReleasedWhenClosed = false
        win.center()

        if let screen = NSScreen.main {
            let vf = screen.visibleFrame
            let size = win.frame.size
            let x = vf.midX - size.width / 2
            let y = vf.maxY - size.height - 24
            win.setFrameOrigin(NSPoint(x: x, y: y))
        }

        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = win
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        vm.stopPreview()
    }
}

@main
enum MenuBarSpacingSliderApp {
    static func main() {
        let args = CommandLine.arguments
        if let idx = args.firstIndex(of: "--preview"), idx + 3 < args.count {
            let spacing = Int(args[idx + 1]) ?? 4
            let padding = Int(args[idx + 2]) ?? 2
            let parentPid = pid_t(args[idx + 3]) ?? getppid()
            PreviewRunner.run(spacing: spacing, padding: padding, parentPid: parentPid)
        } else {
            let app = NSApplication.shared
            app.setActivationPolicy(.regular)
            let delegate = AppDelegate()
            app.delegate = delegate
            withExtendedLifetime(delegate) {
                app.run()
            }
        }
    }
}
