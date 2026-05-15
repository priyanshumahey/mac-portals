import SwiftUI

struct ControlPanel: View {
    @ObservedObject var manager: PortalManager

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Portals")
                    .font(.title2.weight(.semibold))
                Text("Place two portals on screen, then move your mouse into one to come out the other.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Shortcuts")
                    .font(.headline)

                shortcutRow(symbolColor: .orange, label: "Place portal A at cursor", keys: "⌘⇧1")
                shortcutRow(symbolColor: .cyan,   label: "Place portal B at cursor", keys: "⌘⇧2")
                shortcutRow(symbolColor: .gray,   label: "Clear both portals",       keys: "⌘⇧R")
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Status")
                    .font(.headline)
                statusRow(name: "A", color: .orange, portal: manager.portalA)
                statusRow(name: "B", color: .cyan,   portal: manager.portalB)
            }

            Spacer(minLength: 0)

            HStack {
                Spacer()
                Button("Reset") { manager.reset() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .frame(width: 320, height: 320, alignment: .topLeading)
    }

    private func shortcutRow(symbolColor: Color, label: String, keys: String) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(symbolColor)
                .frame(width: 10, height: 10)
            Text(label)
                .font(.callout)
            Spacer()
            Text(keys)
                .font(.system(.caption, design: .monospaced))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.15), in: RoundedRectangle(cornerRadius: 4))
        }
    }

    private func statusRow(name: String, color: Color, portal: Portal?) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(portal == nil ? Color.secondary.opacity(0.3) : color)
                .frame(width: 10, height: 10)
            Text("Portal \(name)")
                .font(.callout)
            Spacer()
            if let p = portal {
                Text(String(format: "(%.0f, %.0f)", p.position.x, p.position.y))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
            } else {
                Text("not placed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
