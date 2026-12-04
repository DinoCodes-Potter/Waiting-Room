import SwiftUI

private struct HeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

struct MenuView: View {
    @EnvironmentObject var manager: WatchManager
    @State private var listHeight: CGFloat = 0
    @State private var showSettings = false

    var body: some View {
        Group {
            if showSettings {
                SettingsView(close: { withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { showSettings = false } })
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                mainBody
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .padding(14)
        .frame(width: 360)
        .fixedSize(horizontal: false, vertical: true)
        .clipped()
    }

    private var mainBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Waiting Room").font(.headline)
                Spacer()
                Text(headerStatus)
                    .font(.caption).foregroundStyle(.secondary)
                    .contentTransition(.numericText())
                if !manager.watches.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.3)) { manager.userPaused.toggle() }
                    } label: {
                        Image(systemName: manager.userPaused ? "play.fill" : "pause.fill")
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .buttonStyle(.borderless)
                    .help(manager.userPaused ? "Resume watching" : "Pause all watches")
                }
            }

            if !manager.permissionOK {
                VStack(alignment: .leading, spacing: 4) {
                    Button("Grant Screen Recording access…") { manager.requestPermission() }
                        .buttonStyle(.borderedProminent)
                    Text("Turn it on in System Settings. This updates by itself, no restart needed.")
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }

            Button {
                manager.addWatchBySelecting()
            } label: {
                HStack {
                    Label("Watch a region…", systemImage: "viewfinder")
                    Spacer()
                    Text(manager.shortcut.display).font(.caption.monospaced()).opacity(0.7)
                }
            }
            .buttonStyle(.borderedProminent)

            if manager.watches.isEmpty {
                EmptyHint()
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(manager.watches) { w in
                            WatchCard(watch: w)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.92, anchor: .top).combined(with: .opacity),
                                    removal: .opacity.combined(with: .scale(scale: 0.95))))
                        }
                    }
                    .background(GeometryReader { g in
                        Color.clear.preference(key: HeightKey.self, value: g.size.height)
                    })
                }
                .frame(height: listHeight == 0 ? 160 : min(listHeight, 440))
                .onPreferenceChange(HeightKey.self) { listHeight = $0 }
            }

            if manager.showHistory, !manager.log.isEmpty {
                Divider()
                Text("Recent").font(.caption).foregroundStyle(.secondary)
                ForEach(manager.log.prefix(4)) { entry in
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(entry.name) · \(entry.date.formatted(date: .omitted, time: .shortened))")
                            .font(.caption2).foregroundStyle(.secondary)
                        Text(entry.summary).font(.caption).lineLimit(2)
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }

            Divider()
            HStack {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { showSettings = true }
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .buttonStyle(.borderless)
                Spacer()
                Button("Quit") { NSApplication.shared.terminate(nil) }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: manager.watches.count)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: manager.log.count)
    }

    private var headerStatus: String {
        if manager.userPaused { return "Paused" }
        return manager.watches.isEmpty ? "Nothing watched" : "\(manager.watches.count) watching"
    }
}

private struct EmptyHint: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "hourglass")
                .font(.system(size: 28))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse)
            Text("Drag a box around anything slow: a build log, a progress bar, an AI agent's output. It keeps watching even if another window covers it, and tells you when it stops.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }
}

/// A dot that sends out rings while the region is changing.
struct PulseDot: View {
    let color: Color
    let active: Bool
    @State private var expand = false

    var body: some View {
        ZStack {
            if active {
                Circle()
                    .stroke(color.opacity(0.6), lineWidth: 2)
                    .frame(width: 8, height: 8)
                    .scaleEffect(expand ? 2.6 : 1)
                    .opacity(expand ? 0 : 1)
            }
            Circle().fill(color).frame(width: 8, height: 8)
        }
        .frame(width: 18, height: 18)
        .onAppear { restart() }
        .onChange(of: active) { _, _ in restart() }
    }

    private func restart() {
        expand = false
        guard active else { return }
        withAnimation(.easeOut(duration: 1.0).repeatForever(autoreverses: false)) { expand = true }
    }
}

/// The heartbeat of the region: how much of it changed on each recent check.
struct ActivityLine: View {
    let values: [Double]
    let tint: Color

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height
            let step = w / CGFloat(max(1, values.count - 1))
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h))
                    for (i, v) in values.enumerated() {
                        p.addLine(to: CGPoint(x: CGFloat(i) * step, y: h - CGFloat(v) * (h - 3) - 1))
                    }
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.closeSubpath()
                }
                .fill(LinearGradient(colors: [tint.opacity(0.4), tint.opacity(0.02)],
                                     startPoint: .top, endPoint: .bottom))
                Path { p in
                    for (i, v) in values.enumerated() {
                        let pt = CGPoint(x: CGFloat(i) * step, y: h - CGFloat(v) * (h - 3) - 1)
                        if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                    }
                }
                .stroke(tint, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(height: 28)
        .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}

/// Fills as the region stays quiet, so you can see how close the alert is.
struct QuietRing: View {
    let fraction: Double

    var body: some View {
        ZStack {
            Circle().stroke(Color.secondary.opacity(0.25), lineWidth: 3)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: fraction)
        }
        .frame(width: 16, height: 16)
    }
}

struct WatchCard: View {
    @EnvironmentObject var manager: WatchManager
    @ObservedObject var watch: Watch

    private var statusText: String {
        if watch.state == .finished { return watch.summary }
        if watch.unreadable {
            return watch.hidden ? "Can't read that window from another Desktop right now."
                                : "Can't see that window right now. Holding the last frame."
        }
        if let e = watch.error { return e }
        switch watch.mode {
        case .text:
            let p = watch.phrase.trimmingCharacters(in: .whitespaces)
            return p.isEmpty ? "Type the text to wait for." : "Reading the region for “\(p)”…"
        case .stops:
            if watch.state == .armed { return "Waiting for activity to begin…" }
            let running = watch.duration.map { " · \(Watch.format($0)) in" } ?? ""
            return watch.changing ? "Changing now\(running)" : (watch.settle < 1 ? "Quiet. Alerting the moment it stops" : "Quiet. Alerting after \(Int(watch.settle))s of stillness")
        case .starts:
            return "Waiting for something to change…"
        case .every:
            return watch.changing ? "Changing now" : "Watching for any change…"
        }
    }

    private var dotColor: Color {
        if watch.unreadable { return .gray }
        if watch.error != nil { return .red }
        switch watch.state {
        case .armed: return (watch.mode == .every && watch.changing) ? .orange : .blue
        case .active: return watch.changing ? .orange : .yellow
        case .finished: return .green
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                PulseDot(color: dotColor, active: watch.changing && watch.state != .finished)
                TextField("Name", text: $watch.name).textFieldStyle(.plain).fontWeight(.medium)
                Spacer()
                Button { manager.remove(watch) } label: { Image(systemName: "xmark.circle.fill") }
                    .buttonStyle(.plain).foregroundStyle(.secondary)
            }

            if let target = watch.target {
                HStack(spacing: 6) {
                    Image(systemName: watch.followWindow ? "macwindow.badge.plus" : "display")
                        .foregroundStyle(watch.followWindow ? Color.accentColor : .secondary)
                        .contentTransition(.symbolEffect(.replace))
                    Text(watch.followWindow
                         ? "\(target.app)\(target.title.isEmpty ? "" : " · \(target.title)")"
                         : "Whatever is on screen there")
                        .font(.caption).lineLimit(1).truncationMode(.tail)
                    Spacer(minLength: 4)
                    Toggle("Follow window", isOn: $watch.followWindow)
                        .toggleStyle(.switch).controlSize(.mini).labelsHidden()
                        .help("On: keeps watching this window even when another window covers it, and follows it if you move it.")
                }
            }

            if watch.hidden {
                if watch.unreadable {
                    Text("macOS wouldn't hand over that window. To be safe, right-click \(watch.target?.app ?? "the app") in the Dock, choose Options, then Assign To: All Desktops.")
                        .font(.caption2).foregroundStyle(.secondary)
                        .transition(.opacity)
                } else {
                    Label("On another Desktop. Still watching.", systemImage: "rectangle.on.rectangle")
                        .font(.caption2).foregroundStyle(.green)
                        .transition(.opacity)
                }
            }

            if let img = watch.preview {
                Image(nsImage: img)
                    .resizable().scaledToFit()
                    .frame(maxHeight: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .frame(maxWidth: .infinity)
                    .opacity(watch.unreadable ? 0.35 : 1)
                    .overlay {
                        if watch.unreadable {
                            Image(systemName: "rectangle.on.rectangle.slash")
                                .font(.title2).foregroundStyle(.secondary)
                        }
                    }
            }

            ActivityLine(values: watch.activity, tint: watch.state == .finished ? .green : .orange)

            HStack(spacing: 6) {
                if watch.state == .active, watch.mode == .stops, !watch.changing {
                    QuietRing(fraction: watch.quiet).transition(.scale.combined(with: .opacity))
                }
                Text(statusText).font(.caption).foregroundStyle(.secondary)
            }

            Picker("Alert me when it", selection: $watch.mode) {
                ForEach(TriggerMode.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            if watch.mode == .text {
                TextField("Text to wait for, e.g. BUILD SUCCEEDED", text: $watch.phrase)
                    .textFieldStyle(.roundedBorder).font(.caption)
            }

            if watch.mode == .stops {
                Stepper(watch.settle < 1 ? "Settle time: Instant" : "Settle time: \(Int(watch.settle))s", value: $watch.settle, in: 0...60, step: 1)
                    .font(.caption)
                HStack(spacing: 6) {
                    ForEach(Preset.allCases) { preset in
                        Button {
                            withAnimation(.spring(response: 0.3)) { watch.apply(preset) }
                        } label: {
                            Label(preset.rawValue, systemImage: preset.symbol).font(.caption2)
                        }
                        .buttonStyle(.bordered).controlSize(.small)
                    }
                }
            }

            HStack {
                Picker("Sensitivity", selection: $watch.sensitivity) {
                    ForEach(Sensitivity.allCases) { Text($0.rawValue).tag($0) }
                }
                .font(.caption)
                Spacer()
                if watch.state == .finished {
                    Button("Watch again") { withAnimation { watch.reset() } }.font(.caption)
                }
            }
        }
        .padding(10)
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(watch.state == .finished ? Color.green.opacity(0.8) : .clear, lineWidth: 2)
        )
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: watch.state)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: watch.mode)
        .animation(.easeInOut(duration: 0.2), value: watch.followWindow)
        .animation(.easeInOut(duration: 0.2), value: watch.hidden)
    }
}

/// How often the app looks at the screen.
struct CheckRateRow: View {
    @EnvironmentObject var manager: WatchManager

    private var label: String {
        let v = manager.checkInterval
        if v <= 0.1 { return "Instant (0.1s)" }
        return v == v.rounded() ? "\(Int(v))s" : String(format: "%.1fs", v)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text("Check every")
                Spacer()
                Text(label).monospacedDigit().foregroundStyle(.secondary)
                if manager.checkInterval != 1 {
                    Button("Reset") { manager.checkInterval = 1 }
                        .buttonStyle(.borderless)
                }
            }
            Slider(value: $manager.checkInterval, in: 0.1...10, step: 0.1)
            Text("Faster checks catch changes sooner but use more battery and processing power. The default is 1s.")
                .font(.caption2).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Lets the user pick the key combination that starts a selection.
struct ShortcutRow: View {
    @EnvironmentObject var manager: WatchManager
    @State private var recording = false
    @State private var monitor: Any?
    @State private var note: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text("Shortcut to draw a region")
                Spacer()
                if manager.shortcut != .standard && !recording {
                    Button("Reset") { _ = manager.setShortcut(.standard); note = nil }
                        .buttonStyle(.borderless)
                }
                Button(recording ? "Press a shortcut..." : manager.shortcut.display) {
                    recording ? stop() : start()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            if let note {
                Text(note).font(.caption2).foregroundStyle(.secondary)
            } else if recording {
                Text("Hold Control, Option or Command and press a key. Esc cancels.")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .onDisappear { stop() }
    }

    private func start() {
        recording = true
        note = nil
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == 53 { stop(); return nil }
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            guard flags.contains(.control) || flags.contains(.option) || flags.contains(.command) else {
                note = "Include Control, Option or Command so it doesn't clash with typing."
                return nil
            }
            if manager.setShortcut(Shortcut(event: event)) {
                stop()
            } else {
                note = "That shortcut is taken by something else. Try another."
            }
            return nil
        }
    }

    private func stop() {
        recording = false
        if let m = monitor { NSEvent.removeMonitor(m); monitor = nil }
    }
}

/// Everything that is not about one watch lives here.
struct SettingsView: View {
    @EnvironmentObject var manager: WatchManager
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button(action: close) { Label("Back", systemImage: "chevron.left") }
                    .buttonStyle(.borderless)
                Spacer()
                Text("Settings").font(.headline)
                Spacer()
                Color.clear.frame(width: 44, height: 1)
            }
            Divider()
            CheckRateRow()
            ShortcutRow()
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Chime when done", isOn: $manager.soundOn)
                Toggle("Show frames on screen", isOn: $manager.showFrames)
                Toggle("Keep watching after an alert", isOn: $manager.keepWatching)
                Toggle("Show recent alerts in the menu", isOn: $manager.showHistory)
                if manager.canLaunchAtLogin {
                    Toggle("Open at login", isOn: Binding(
                        get: { manager.launchAtLogin },
                        set: { manager.setLaunchAtLogin($0) }))
                }
            }
            .toggleStyle(.switch)
            .controlSize(.small)
            .font(.caption)
            Text("Keep watching starts a watch again a few seconds after it alerts, so the next change is caught too. Each new watch begins with the settings you used last.")
                .font(.caption2).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
