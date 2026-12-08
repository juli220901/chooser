//
//  ContentView.swift
//  chooser
//
//  Created by Julius Großmann on 26.12.25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var vm = ChooserViewModel()
    @AppStorage("winnerCount") private var winnerCount: Int = 1
    @AppStorage("cheatEnabled") private var cheatEnabled: Bool = false
    @AppStorage("cheatIndex") private var cheatIndex: Int = 1
    @AppStorage("languageCode") private var languageCode: String = "en"

    @State private var isSettingsPresented: Bool = false
    private let appName = "Choose To Lose"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            MultiTouchSurfaceRepresentable(touchPoints: Binding(
                get: { vm.touchPoints },
                set: { newPoints in
                    vm.updateTouchPoints(
                        newPoints,
                        winnersRequested: winnerCount,
                        cheatEnabled: cheatEnabled,
                        cheatIndex: cheatIndex
                    )
                }
            ))
            .ignoresSafeArea()
            .overlay {
                touchOverlay
            }
            #if DEBUG
            .background {
                GeometryReader { geo in
                    Color.clear.onAppear { startDemoIfRequested(size: geo.size) }
                }
            }
            #endif

            overlayChrome
        }
        .sheet(isPresented: $isSettingsPresented) {
            SettingsView()
        }
        .onAppear {
            if winnerCount > 4 {
                winnerCount = 4
            }
        }
        .onChange(of: winnerCount) { oldValue, newValue in
            if newValue > 4 {
                winnerCount = 4
            }
        }
    }

    @ViewBuilder
    private var overlayChrome: some View {
        VStack {
            HStack {
                appBrand
                    .padding(.leading, 14)
                    .padding(.top, 10)

                Spacer()
                Button {
                    isSettingsPresented = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(10)
                        .background(.black.opacity(0.35), in: Circle())
                        .overlay {
                            Circle()
                                .strokeBorder(Color.accentColor.opacity(0.25), lineWidth: 1)
                        }
                }
                .accessibilityLabel(copy(en: "Settings", de: "Einstellungen"))
                .padding(.trailing, 14)
                .padding(.top, 10)
            }
            Spacer()
            statusText
                .padding(.bottom, 28)
        }
        .allowsHitTesting(true)
    }

    private var appBrand: some View {
        Text(appName)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.65))
            .shadow(color: .black.opacity(0.35), radius: 6, x: 0, y: 2)
            // Important: don't steal touches from the multi-touch surface; user can still place a finger "over" the title.
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private var statusText: some View {
        let required = max(1, winnerCount) + 1
        let needed = max(0, required - vm.touchPoints.count)

        let text: String = {
            switch vm.phase {
            case .idle:
                if vm.touchPoints.isEmpty {
                    return copy(en: "Place fingers and hold to choose", de: "Finger auflegen und halten, um zu wählen")
                }
                if needed > 0 {
                    return needed == 1
                        ? copy(en: "Add 1 more finger", de: "Noch 1 Finger hinzufügen")
                        : copy(en: "Add \(needed) more fingers", de: "Noch \(needed) Finger hinzufügen")
                }
                return ""
            case .countingDown:
                return ""
            case .selected:
                return copy(en: "Selected! Lift all fingers to reset", de: "Ausgewählt! Alle Finger anheben zum Zurücksetzen")
            }
        }()

        if text.isEmpty {
            EmptyView()
        } else {
        Text(text)
            .font(.callout.weight(.semibold))
            .foregroundStyle(.white.opacity(0.75))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.black.opacity(0.35), in: Capsule())
            .opacity(vm.touchPoints.isEmpty ? 1.0 : 0.95)
            .animation(.easeInOut(duration: 0.2), value: vm.phase)
        }
    }

    @ViewBuilder
    private var touchOverlay: some View {
        ZStack {
            ForEach(vm.touchPoints) { point in
                FingerCircle(
                    color: point.color.swiftUIColor,
                    isWinner: isWinner(pointID: point.id),
                    isRevealed: isSelectionRevealed,
                    isCountingDown: isCountingDown
                )
                .position(x: point.location.x, y: point.location.y)
            }
        }
        .allowsHitTesting(false)
        .animation(.spring(response: 0.22, dampingFraction: 0.8), value: vm.touchPoints)
        .animation(.easeInOut(duration: 0.25), value: vm.phase)
    }

    private var isCountingDown: Bool {
        if case .countingDown = vm.phase { return true }
        return false
    }

    private var isSelectionRevealed: Bool {
        if case .selected = vm.phase { return true }
        return false
    }

    private func isWinner(pointID: ObjectIdentifier) -> Bool {
        guard case let .selected(winnerIDs) = vm.phase else { return false }
        return winnerIDs.contains(pointID)
    }

    private var isGerman: Bool {
        languageCode == "de"
    }

    private func copy(en: String, de: String) -> String {
        isGerman ? de : en
    }

    #if DEBUG
    /// Launch argument `-demo countdown|winner|settings` sets up a fixed scene for screenshots.
    private func startDemoIfRequested(size: CGSize) {
        guard let value = UserDefaults.standard.string(forKey: "demo") else { return }
        if value == "settings" {
            isSettingsPresented = true
        } else if let scene = ChooserViewModel.DemoScene(rawValue: value) {
            vm.showDemo(scene, in: size)
        }
    }
    #endif
}

#Preview {
    ContentView()
}
private struct FingerCircle: View {
    let color: Color
    let isWinner: Bool
    let isRevealed: Bool
    let isCountingDown: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            // Slow, smooth pulse while counting down (instead of jitter).
            let pulseEnabled = isCountingDown && !isRevealed && !reduceMotion
            let pulseFrequencyHz = 0.85
            let pulseAmplitude: CGFloat = 0.06
            let pulse = pulseEnabled ? (1.0 + pulseAmplitude * CGFloat(sin(t * 2.0 * Double.pi * pulseFrequencyHz))) : 1.0

            Circle()
                .fill(color)
                .overlay {
                    if isRevealed && isWinner {
                        Circle()
                            .stroke(.white.opacity(0.9), lineWidth: 4)
                    }
                }
                .frame(width: diameter, height: diameter)
                .opacity(opacity)
                .shadow(color: color.opacity(isWinner && isRevealed ? 0.75 : 0.45), radius: isWinner && isRevealed ? 22 : 14)
                .scaleEffect(scale * pulse)
        }
    }

    private var diameter: CGFloat {
        // Slightly larger by default so fingers are easier to see.
        (isWinner && isRevealed) ? 160 : 140
    }

    private var opacity: Double {
        guard isRevealed else { return 0.9 }
        return isWinner ? 1.0 : 0.18
    }

    private var scale: CGFloat {
        guard isRevealed else { return 1.0 }
        return isWinner ? 1.05 : 0.92
    }
}

