<p align="center">
  <img src="docs/icon.png" alt="App-Icon" width="96">
</p>

<h1 align="center">Choose To Lose</h1>

<p align="center">
  Wer zahlt die Runde, wer fängt an, wer muss abwaschen?<br>
  Alle legen einen Finger aufs iPhone, die App wählt nach kurzem Halten zufällig aus.
</p>

<p align="center">
  <img src="docs/screenshots/countdown.jpg" alt="Vier Finger liegen auf, der Countdown läuft" width="30%">
  &nbsp;
  <img src="docs/screenshots/winner.jpg" alt="Ein Finger wurde ausgewählt und leuchtet, die anderen sind abgedunkelt" width="30%">
  &nbsp;
  <img src="docs/screenshots/settings.jpg" alt="Einstellungen mit Gewinnerzahl, Cheat-Modus und Sprache" width="30%">
</p>

## So funktioniert's

1. Alle Beteiligten legen gleichzeitig einen Finger auf den Bildschirm. Jeder Finger bekommt einen eigenen farbigen Kreis.
2. Sobald genug Finger aufliegen, startet ein Countdown von zwei Sekunden, die Kreise pulsieren. Kommt ein Finger dazu oder geht einer weg, beginnt der Countdown von vorn.
3. Die App wählt zufällig aus. Die ausgewählten Kreise werden größer und leuchten, die übrigen werden abgedunkelt, dazu gibt es eine spürbare Vibration.
4. Sobald alle Finger losgelassen haben, ist die nächste Runde bereit.

## Funktionen

- **1 bis 4 Gewinner pro Runde.** Es braucht immer mindestens einen Finger mehr als Gewinner, sonst wäre die Auswahl keine. Mehr als 4 geht nicht, weil das iPhone höchstens 5 gleichzeitige Berührungen meldet.
- **Cheat-Modus.** In den Einstellungen lässt sich festlegen, dass der x-te aufgelegte Finger immer gewinnt. Für alle, die beim Abwasch lieber nichts dem Zufall überlassen.
- **Deutsch und Englisch,** umschaltbar direkt in der App.
- **Haptisches Feedback** beim Auflegen und bei der Auswahl.
- **Reduzierte Bewegung:** Ist die entsprechende Bedienungshilfe in iOS aktiv, pulsieren die Kreise nicht.

## Aufbau

Die App ist in SwiftUI geschrieben und hat keine externen Abhängigkeiten.

| Datei | Aufgabe |
|---|---|
| [`MultiTouchView.swift`](chooser/MultiTouchView.swift) | Eine `UIView`, die alle Berührungen einzeln verfolgt. SwiftUI-Gesten können mehrere gleichzeitige Finger nicht zuverlässig unterscheiden, deshalb übernimmt das UIKit. |
| [`MultiTouchSurfaceRepresentable.swift`](chooser/MultiTouchSurfaceRepresentable.swift) | Bindet die UIKit-Ansicht in SwiftUI ein. |
| [`ChooserViewModel.swift`](chooser/ChooserViewModel.swift) | Der Ablauf einer Runde als Zustandsmodell mit den Phasen *warten*, *Countdown* und *ausgewählt*, inklusive Zufallsauswahl und Cheat-Modus. |
| [`ContentView.swift`](chooser/ContentView.swift) | Hauptbildschirm mit den Fingerkreisen und ihren Animationen. |
| [`SettingsView.swift`](chooser/SettingsView.swift) | Einstellungen. Sie werden mit `@AppStorage` gespeichert. |
| [`TouchPoint.swift`](chooser/TouchPoint.swift) | Datenmodell für einen Finger, Erzeugung gut sichtbarer Zufallsfarben. |

## Bauen und starten

Voraussetzungen: Xcode 16 oder neuer, iOS 17 oder neuer.

1. `chooser.xcodeproj` in Xcode öffnen.
2. Unter *Signing & Capabilities* das eigene Team auswählen.
3. Auf einem iPhone starten.

Am besten testet man auf einem echten Gerät. Der Simulator kann höchstens zwei Finger gleichzeitig nachahmen, mit gedrückter Wahltaste.

### Demo-Modus für Screenshots

Damit sich trotzdem im Simulator zeigen lässt, wie eine Runde aussieht, gibt es in Debug-Builds einen Startparameter, der feste Fingerpositionen einblendet:

```bash
xcrun simctl launch booted LFDevelop.chooser -demo winner -languageCode de
```

Mögliche Werte für `-demo` sind `countdown`, `winner` und `settings`. Mit diesem Parameter sind die Screenshots oben entstanden. In Release-Builds ist der Code nicht enthalten.
