import AppKit
import SwiftUI

struct PortalOverlay: View {
    @ObservedObject var manager: PortalManager
    let screenFrame: CGRect

    var body: some View {
        ZStack {
            Color.clear

            if let a = manager.portalA {
                PortalShape(slot: a.slot, radius: manager.radius)
                    .position(viewPoint(from: a.position))
                    .transition(.scale.combined(with: .opacity))
            }
            if let b = manager.portalB {
                PortalShape(slot: b.slot, radius: manager.radius)
                    .position(viewPoint(from: b.position))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: screenFrame.width, height: screenFrame.height)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    /// Convert a Cocoa-global point (Y up) into this view's local coords (Y down).
    private func viewPoint(from cocoa: CGPoint) -> CGPoint {
        CGPoint(
            x: cocoa.x - screenFrame.origin.x,
            y: screenFrame.origin.y + screenFrame.height - cocoa.y
        )
    }
}

/// A single portal: PNG artwork sized relative to the interaction radius,
/// with a soft colored glow behind it.
struct PortalShape: View {
    let slot: PortalSlot
    let radius: CGFloat

    private static let orangeImage: NSImage? = loadImage(named: "PortalOrange")
    private static let blueImage: NSImage?   = loadImage(named: "PortalBlue")

    private static func loadImage(named name: String) -> NSImage? {
        guard let url = Bundle.module.url(forResource: name, withExtension: "png") else {
            NSLog("[Portals] Could not find resource \(name).png in Bundle.module (path=\(Bundle.module.bundlePath))")
            return nil
        }
        guard let image = NSImage(contentsOf: url) else {
            NSLog("[Portals] Found \(name).png at \(url.path) but NSImage failed to decode it")
            return nil
        }
        return image
    }

    var body: some View {
        let side = radius * 3.0

        Group {
            if let nsImage = nsImage {
                Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
            } else {
                Circle()
                    .strokeBorder(glowColor, lineWidth: 6)
                    .background(Circle().fill(glowColor.opacity(0.25)))
            }
        }
        .frame(width: side, height: side)
        .shadow(color: glowColor.opacity(0.55), radius: 22)
    }

    private var nsImage: NSImage? {
        switch slot {
        case .a: return Self.orangeImage
        case .b: return Self.blueImage
        }
    }

    private var glowColor: Color {
        switch slot {
        case .a: return .orange
        case .b: return .blue
        }
    }
}
