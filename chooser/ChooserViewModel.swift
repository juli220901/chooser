import Foundation
import Combine
import UIKit

@MainActor
final class ChooserViewModel: ObservableObject {
    enum Phase: Equatable {
        case idle
        case countingDown(startedAt: Date)
        case selected(winnerIDs: Set<ObjectIdentifier>)
    }

    @Published private(set) var touchPoints: [TouchPoint] = []
    @Published private(set) var phase: Phase = .idle

    private var countdownTask: Task<Void, Never>?
    private var lastTouchIDs: Set<ObjectIdentifier> = []

    private let selectionHaptic = UINotificationFeedbackGenerator()

    func updateTouchPoints(
        _ points: [TouchPoint],
        winnersRequested: Int,
        cheatEnabled: Bool,
        cheatIndex: Int
    ) {
        touchPoints = points
        let ids = Set(points.map(\.id))
        let requiredFingerCount = requiredFingerCountForSelection(winnersRequested: winnersRequested)

        switch phase {
        case .idle:
            if points.count >= requiredFingerCount {
                startCountdown(
                    ids: ids,
                    winnersRequested: winnersRequested,
                    cheatEnabled: cheatEnabled,
                    cheatIndex: cheatIndex
                )
            }

        case .countingDown:
            if points.count < requiredFingerCount {
                cancelCountdown()
                phase = .idle
            } else if ids != lastTouchIDs {
                // Touch set changed while holding; restart 3s hold.
                startCountdown(
                    ids: ids,
                    winnersRequested: winnersRequested,
                    cheatEnabled: cheatEnabled,
                    cheatIndex: cheatIndex
                )
            }

        case .selected:
            // Require all fingers lifted to reset.
            if points.isEmpty {
                phase = .idle
                lastTouchIDs = []
            }
        }
    }

    private func startCountdown(
        ids: Set<ObjectIdentifier>,
        winnersRequested: Int,
        cheatEnabled: Bool,
        cheatIndex: Int
    ) {
        cancelCountdown()
        lastTouchIDs = ids
        phase = .countingDown(startedAt: Date())

        countdownTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: 2_000_000_000)
            } catch {
                // Cancelled countdowns must not proceed to selecting winners.
                return
            }
            await self?.finishCountdown(
                winnersRequested: winnersRequested,
                cheatEnabled: cheatEnabled,
                cheatIndex: cheatIndex
            )
        }
    }

    private func finishCountdown(
        winnersRequested: Int,
        cheatEnabled: Bool,
        cheatIndex: Int
    ) {
        guard case .countingDown = phase else { return }
        let requiredFingerCount = requiredFingerCountForSelection(winnersRequested: winnersRequested)
        guard touchPoints.count >= requiredFingerCount else {
            phase = .idle
            return
        }

        // Enforced rule: need at least one more finger than winners.
        let winnerCount = max(0, min(winnersRequested, touchPoints.count - 1))
        let winnerIDs: Set<ObjectIdentifier>
        if cheatEnabled, winnerCount > 0 {
            let clampedIndex = min(max(1, cheatIndex), touchPoints.count)
            let guaranteed = touchPoints[clampedIndex - 1]
            var selected: Set<ObjectIdentifier> = [guaranteed.id]
            if winnerCount > 1 {
                let remaining = touchPoints.filter { $0.id != guaranteed.id }.shuffled()
                let extraCount = min(winnerCount - 1, remaining.count)
                selected.formUnion(remaining.prefix(extraCount).map(\.id))
            }
            winnerIDs = selected
        } else {
            let shuffled = touchPoints.shuffled()
            winnerIDs = Set(shuffled.prefix(winnerCount).map(\.id))
        }

        selectionHaptic.prepare()
        selectionHaptic.notificationOccurred(.success)

        phase = .selected(winnerIDs: winnerIDs)
        countdownTask = nil
    }

    private func cancelCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
    }

    private func requiredFingerCountForSelection(winnersRequested: Int) -> Int {
        // At least one more finger than the number of winners.
        // Winner count is expected to be >= 1 from Settings, but keep it safe anyway.
        max(1, winnersRequested) + 1
    }

    #if DEBUG
    /// Placeholder objects that stand in for UITouch instances, so demo points get stable identities.
    private var demoTouchTokens: [NSObject] = []

    /// Shows a fixed scene without real fingers, for screenshots in the simulator
    /// (which can't produce more than two touches). Debug builds only.
    func showDemo(_ demo: DemoScene, in size: CGSize) {
        cancelCountdown()
        let layout: [(x: CGFloat, y: CGFloat, hue: Double)] = [
            (0.28, 0.30, 0.58), (0.72, 0.36, 0.93), (0.34, 0.62, 0.12), (0.70, 0.70, 0.36)
        ]
        demoTouchTokens = layout.map { _ in NSObject() }
        touchPoints = zip(demoTouchTokens, layout).map { token, spot in
            TouchPoint(
                id: ObjectIdentifier(token),
                location: CGPoint(x: size.width * spot.x, y: size.height * spot.y),
                color: .fromHSB(h: spot.hue, s: 0.85, b: 0.95)
            )
        }
        lastTouchIDs = Set(touchPoints.map(\.id))

        switch demo {
        case .countdown:
            phase = .countingDown(startedAt: Date())
        case .winner:
            phase = .selected(winnerIDs: [touchPoints[2].id])
        }
    }

    enum DemoScene: String {
        case countdown, winner
    }
    #endif
}


