import SwiftUI
import UIKit

struct SettingsView: View {
    @AppStorage("winnerCount") private var winnerCount: Int = 1
    
    private var maxWinnersForDevice: Int {
        switch UIDevice.current.userInterfaceIdiom {
        case .phone:
            return 4
        default:
            return 10
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Choose To Lose")
                            .font(.headline.weight(.semibold))
                        Text("Minimal finger-based picker.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Selection") {
                    Stepper(value: $winnerCount, in: 1...maxWinnersForDevice) {
                        HStack {
                            Text("Winners")
                            Spacer()
                            Text("\(winnerCount)")
                                .foregroundStyle(.secondary)
                        }
                    }
                    Text("To start a round you need at least \(winnerCount + 1) fingers on the screen (one more than the number of winners).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    
                    if UIDevice.current.userInterfaceIdiom == .phone {
                        Text("Note: Most iPhones only support up to 5 simultaneous touches, so the maximum winners is 4.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .tint(.accentColor)
            .onAppear {
                winnerCount = min(max(1, winnerCount), maxWinnersForDevice)
            }
        }
    }
}


