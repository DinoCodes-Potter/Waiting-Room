import AppKit
import SwiftUI

/// Shown once on the first launch. Waiting Room has no Dock icon and no window, so without
/// this the app seems to do nothing: it explains where the app went and gets the one
/// permission it needs.
struct WelcomeView: View {
    @ObservedObject var manager: WatchManager
    let finish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Image(systemName: "hourglass")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor.gradient, in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Waiting Room is running").font(.title2.weight(.semibold))
                    Text("It lives in your menu bar, at the top right of the screen.")
                        .foregroundStyle(.secondary)
                }
            }

            step(number: 1, title: "Allow Screen Recording",
                 detail: "Waiting Room only compares pixels in the box you draw. Nothing is saved or uploaded.") {
                if manager.permissionOK {
                    Label("Allowed", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                } else {
                    Button("Allow Screen Recording") { manager.requestPermission() }
                        .buttonStyle(.borderedProminent)
                }
            }
            step(number: 2, title: "Click the hourglass in the menu bar",
                 detail: "That opens the menu. Pick Watch a region, or press \(manager.shortcut.display) from any app.") {
                Image(systemName: "hourglass.bottomhalf.filled")
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(.quaternary, in: Capsule())
            }
            step(number: 3, title: "Drag a box around something slow",
                 detail: "A build, a download or an agent's output. You get an alert when it stops changing.") {
                EmptyView()
            }

            HStack {
                Spacer()
                Button(manager.permissionOK ? "Got it" : "Later") { finish() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(26)
        .frame(width: 480)
        .animation(.easeOut(duration: 0.25), value: manager.permissionOK)
    }

    private func step<Accessory: View>(number: Int, title: String, detail: String,
                                       @ViewBuilder accessory: () -> Accessory) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.callout.weight(.bold))
                .frame(width: 24, height: 24)
                .background(Color.accentColor.opacity(0.15), in: Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.headline)
                Text(detail).font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                accessory()
            }
        }
    }
}

final class WelcomeWindow {
    static let shared = WelcomeWindow()
    private var window: NSWindow?

    func show(manager: WatchManager) {
        if let window {
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
            return
        }
        let view = WelcomeView(manager: manager) { [weak self] in self?.close() }
        let w = NSWindow(contentViewController: NSHostingController(rootView: view))
        w.title = "Welcome to Waiting Room"
        w.styleMask = [.titled, .closable]
        w.isReleasedWhenClosed = false
        w.level = .floating
        w.center()
        window = w
        NSApp.activate(ignoringOtherApps: true)
        w.makeKeyAndOrderFront(nil)
    }

    private func close() {
        window?.close()
        window = nil
    }
}
