import AppKit
import SwiftUI
import Combine

enum PortalSlot { case a, b }

struct Portal: Equatable {
    var position: CGPoint
    var slot: PortalSlot
}

final class PortalManager: ObservableObject {

    // MARK: Public state

    @Published var portalA: Portal?
    @Published var portalB: Portal?
    @Published var mousePosition: CGPoint = .zero

    let radius: CGFloat = 55

    // MARK: Private

    private var timer: Timer?
    private var teleportCooldownUntil: Date = .distantPast

    // MARK: Lifecycle

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 120.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: Mutations

    func placePortalAtMouse(slot: PortalSlot) {
        let pos = NSEvent.mouseLocation
        let portal = Portal(position: pos, slot: slot)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            switch slot {
            case .a: portalA = portal
            case .b: portalB = portal
            }
        }
    }

    func reset() {
        withAnimation(.easeOut(duration: 0.25)) {
            portalA = nil
            portalB = nil
        }
    }

    // MARK: Tick

    private func tick() {
        let mouse = NSEvent.mouseLocation
        mousePosition = mouse

        guard Date() >= teleportCooldownUntil else { return }
        guard let a = portalA, let b = portalB else { return }

        let dA = distance(mouse, a.position)
        let dB = distance(mouse, b.position)

        if dA < radius {
            teleport(fromSource: a, toDest: b, mouse: mouse)
        } else if dB < radius {
            teleport(fromSource: b, toDest: a, mouse: mouse)
        }
    }

    /// Warp the cursor from `source` to `dest`, exiting on the opposite side
    /// from where the cursor entered so motion carries it away.
    private func teleport(fromSource source: Portal, toDest dest: Portal, mouse: CGPoint) {
        let entry = CGPoint(x: mouse.x - source.position.x,
                            y: mouse.y - source.position.y)
        let mag = sqrt(entry.x * entry.x + entry.y * entry.y)

        let dirX: CGFloat
        let dirY: CGFloat
        if mag > 0.001 {
            dirX = entry.x / mag
            dirY = entry.y / mag
        } else {
            dirX = 1
            dirY = 0
        }

        let offset = radius + 8
        let exitCocoa = CGPoint(x: dest.position.x - dirX * offset,
                                y: dest.position.y - dirY * offset)

        warpCursor(toCocoaPoint: exitCocoa)
        teleportCooldownUntil = Date().addingTimeInterval(0.15)
    }

    private func warpCursor(toCocoaPoint cocoaPoint: CGPoint) {
        // CGWarpMouseCursorPosition uses Quartz coords (origin top-left, Y down);
        // NSEvent.mouseLocation uses Cocoa coords (origin bottom-left, Y up).
        guard let primary = NSScreen.screens.first else { return }
        let primaryHeight = primary.frame.height
        let cg = CGPoint(x: cocoaPoint.x, y: primaryHeight - cocoaPoint.y)
        CGWarpMouseCursorPosition(cg)
        // Re-associate so the hardware mouse isn't briefly decoupled after the warp.
        CGAssociateMouseAndMouseCursorPosition(1)
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = a.x - b.x
        let dy = a.y - b.y
        return sqrt(dx * dx + dy * dy)
    }
}
