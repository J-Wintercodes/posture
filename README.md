# Posture

[![iOS Build](https://github.com/J-Wintercodes/posture/actions/workflows/ios-build.yml/badge.svg)](https://github.com/J-Wintercodes/posture/actions/workflows/ios-build.yml)
[![Build and test](https://github.com/J-Wintercodes/posture/actions/workflows/ci.yml/badge.svg)](https://github.com/J-Wintercodes/posture/actions/workflows/ci.yml)

iOS-App für eine bessere Haltung am Schreibtisch. Die Bewegungssensoren der
AirPods messen, wie der Kopf steht. Wer langsam zusammensackt, hört einen leisen
Ton, das iPhone bleibt dabei gesperrt in der Tasche.

*iOS app that uses the motion sensors in AirPods to notice when you slouch at your desk.*

<p align="center">
  <img src="docs/screenshots/live.png" width="24%" alt="Laufende Session mit Haltungsanzeige">
  <img src="docs/screenshots/home.png" width="24%" alt="Startseite mit aktueller Haltung und Tagesdurchschnitt">
  <img src="docs/screenshots/insights.png" width="24%" alt="Auswertung der letzten sieben Tage">
  <img src="docs/screenshots/routines.png" width="24%" alt="Übungen für zwischendurch">
</p>
<p align="center"><sub>Bilder aus dem Simulator mit Beispieldaten</sub></p>

## Funktionen

- **Haltung messen:** erkennt langsames Einsacken und unterscheidet es von kurzen Blicken nach unten oder aufs Handy.
- **Lernmodus ohne AirPods:** zählt die Sitzzeit und zieht Wege ab, die das iPhone aufgezeichnet hat.
- **Automatik:** startet in gespeicherten Bibliotheken von selbst und endet beim Verlassen.
- **Passende Pausen:** Übungsvorschläge richten sich nach Kalender, Ort und Tageszeit.
- **Sperrbildschirm und Siri:** Live Activity mit Score und Laufzeit, Start per Sprachbefehl.
- **Journal:** Sitzzeit und Schmerzwert der letzten drei Wochen, nur auf dem Gerät gespeichert.

## Wie die Erkennung funktioniert

Gemessen wird der Schwerkraftvektor im Koordinatensystem der Kopfhörer, relativ
zu einer kalibrierten aufrechten Position. Stuhldrehen verändert ihn nicht. Ob
ein Ton kommt, entscheidet kein fester Winkel, sondern eine Last, die sich bei
schlechter Haltung füllt und bei guter wieder leert. Kurze Ausreißer lösen
deshalb nichts aus.

Schwellen, Akkuverbrauch und alle Regeln beschreibt [docs/KONZEPT.md](docs/KONZEPT.md).

## Technik

- **Swift und SwiftUI**, ab iOS 17, ohne externe Abhängigkeiten
- **Apple-Frameworks:** CoreMotion, CoreLocation, EventKit, ActivityKit, WidgetKit, App Intents, AVFoundation
- **Testbarer Kern:** Haltungserkennung und Tagesplan sind reines Swift ohne UI. 86 Unit-Tests prüfen sie mit synthetischen Bewegungsdaten.
- **CI:** GitHub Actions baut die App für echte Geräte und führt die Tests im Simulator aus.

```
Posture/
  App/          Einstieg, AppModel (Verdrahtung), Siri-Befehle
  Core/         Haltung, Sensoren, Tagesplan, Orte und Akku, Audio, Sessions
  Features/     Home, Live, Insights, Journal, Routinen, Onboarding, Profil
  Design/       Theme, Komponenten, Diagramme, Illustrationen
PostureWidgets/ Live Activity für Sperrbildschirm und Dynamic Island
PostureTests/   Unit-Tests
PostureUITests/ macht die Screenshots für dieses README
```

## Bauen

Benötigt macOS mit Xcode 16 oder neuer und [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
brew install xcodegen
xcodegen generate
open Posture.xcodeproj
```

In Xcode unter *Signing & Capabilities* das eigene Team wählen und den Bundle
Identifier anpassen. Der Simulator spielt eine geskriptete Schreibtisch-Szene ab.
Für echte Messungen braucht es ein iPhone mit AirPods Pro, AirPods 3 oder neuer,
AirPods Max oder Beats Fit Pro.

## Stand

Die Schwellen sind aus der Biomechanik hergeleitet und gegen synthetische Signale
getestet, noch nicht gegen echte Aufnahmen. Offene Punkte stehen im
[Konzept](docs/KONZEPT.md#vor-dem-ersten-echten-einsatz-prüfen). Die App ist kein
Medizinprodukt und ersetzt keine Physiotherapie.

## Sprachaufnahmen

Die Stimme des Coaches wurde mit Piper erzeugt. Deutsch: „Thorsten“ (CC0).
Englisch: „Ryan“ ([CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)),
die englischen Dateien dürfen daher nicht kommerziell genutzt werden.
