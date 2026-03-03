import SwiftUI

struct SettingsView: View {
    @AppStorage("winnerCount") private var winnerCount: Int = 1
    @AppStorage("cheatEnabled") private var cheatEnabled: Bool = false
    @AppStorage("cheatIndex") private var cheatIndex: Int = 1
    @AppStorage("languageCode") private var languageCode: String = "en"

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Choose To Lose")
                            .font(.headline.weight(.semibold))
                        Text(copy(en: "Minimal finger-based picker.", de: "Minimaler Finger-Auswähler."))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section(copy(en: "Selection", de: "Auswahl")) {
                    Stepper(value: $winnerCount, in: 1...4) {
                        HStack {
                            Text(copy(en: "Winners", de: "Gewinner"))
                            Spacer()
                            Text("\(winnerCount)")
                                .foregroundStyle(.secondary)
                        }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(copy(
                            en: "To start a round you need at least \(winnerCount + 1) fingers on the screen (one more than the number of winners).",
                            de: "Zum Start brauchst du mindestens \(winnerCount + 1) Finger auf dem Bildschirm (einen mehr als die Anzahl der Gewinner)."
                        ))
                        Text(copy(
                            en: "Maximum is 4 winners because iPhones only recognize up to 5 touches at once.",
                            de: "Maximal 4 Gewinner, weil iPhones nur bis zu 5 gleichzeitige Berührungen erkennen."
                        ))
                            .font(.caption)
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }

                Section(copy(en: "Cheat Mode", de: "Cheat-Modus")) {
                    Toggle(copy(en: "Enable cheat mode", de: "Cheat-Modus aktivieren"), isOn: $cheatEnabled)
                    if cheatEnabled {
                        Stepper(value: $cheatIndex, in: 1...5) {
                            HStack {
                                Text(copy(en: "Guaranteed finger", de: "Garantierter Finger"))
                                Spacer()
                                Text("\(cheatIndex)")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(copy(
                                en: "The x-th finger (touch order) always wins.",
                                de: "Der x-te Finger (Berührungsreihenfolge) gewinnt immer."
                            ))
                            Text(copy(
                                en: "If fewer fingers are on screen, the last finger wins.",
                                de: "Wenn weniger Finger auf dem Bildschirm sind, gewinnt der letzte Finger."
                            ))
                                .font(.caption)
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                }

                Section(copy(en: "Language", de: "Sprache")) {
                    Toggle(copy(en: "German", de: "Deutsch"), isOn: germanBinding)
                }
            }
            .navigationTitle(copy(en: "Settings", de: "Einstellungen"))
            .navigationBarTitleDisplayMode(.inline)
            .tint(.accentColor)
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
    }

    private var isGerman: Bool {
        languageCode == "de"
    }

    private var germanBinding: Binding<Bool> {
        Binding(
            get: { isGerman },
            set: { languageCode = $0 ? "de" : "en" }
        )
    }

    private func copy(en: String, de: String) -> String {
        isGerman ? de : en
    }
}
