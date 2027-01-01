# So funktioniert das Ranking

*[English](RANKING.md)*

Diese Seite beschreibt vollständig, wie die Liste der Hexenmeister („Fahrer“) sortiert wird, woher die Zahlen kommen und was das System nicht verhindern kann. Tut der Code etwas, das hier nicht steht, ist das ein Fehler.

## 1. Die Reihenfolge

Zwei Fahrer werden so verglichen. Die erste Regel, die einen Unterschied findet, entscheidet:

| | Regel | Wer weiter oben steht |
|---|---|---|
| 1 | Bewertung | die höhere. Fahrer ohne Stimme kommen nach allen bewerteten |
| 2 | Im Dienst seit | wer länger im Dienst ist |
| 3 | Name | alphabetisch, nur damit ein exakter Gleichstand nicht flackert |

Das ist alles, aus [`Core/Ranking.lua`](../Wuber2/Core/Ranking.lua):

```lua
function Ranking.Above(a, b)
	local ra, rb = a.rating or 0, b.rating or 0
	if ra ~= rb then return ra > rb, "rating" end
	if a.start ~= b.start then return a.start < b.start, "duty" end
	return a.key < b.key, "name"
end
```

### Beispiel

| Platz | Fahrer | Bewertung | Stimmen | Im Dienst | Warum hier |
|---|---|---|---|---|---|
| 1 | Aldra | 4.90 | 10 | 0h 20m | höchste Bewertung |
| 2 | Borin | 4.75 | 4 | 3h 10m | niedriger bewertet als Aldra, die Dienstzeit spielt keine Rolle |
| 3 | Cetra | 4.75 | 80 | 1h 05m | gleich bewertet wie Borin, kürzer im Dienst. Mehr Stimmen helfen nicht |
| 4 | Dorn | 2.00 | 1 | 6h 00m | niedrigere Bewertung |
| 5 | Elin | neu | 0 | 5h 00m | noch keine Stimmen |
| 6 | Fenn | neu | 0 | 0h 10m | noch keine Stimmen, kürzer im Dienst als Elin |

Klicke im Spiel auf einen Fahrer: Das Fenster sagt in einem Satz, warum er dort steht. Der Satz kommt aus derselben Funktion, die auch sortiert.

### Was nicht zählt

Preis, Ort, Länge der Warteschlange, Pausen, Zahl der Stimmen, Zahl der Fahrten, Freunde, Gilde, frühere Fahrten mit dir, Stufe, Version des Addons und wer das Addon geschrieben hat. Es gibt keine Favoriten ganz oben, keine bezahlten oder freigeschalteten Plätze und keine eingebauten Namen. Keine Einstellung und keine Nachricht ändert die Reihenfolge.

[`tests/ranking_test.lua`](../tests/ranking_test.lua) übergibt der Funktion Fahrer, die einen Fehler auslösen, sobald ein anderes Feld als diese drei gelesen wird.

## 2. Alle sind sichtbar

Jeder Fahrer, den dein Addon hört, steht mit Bewertung und Stimmenzahl in der Liste. Du kannst bei jedem eine Fahrt anfragen, egal auf welchem Platz. Es gibt keinen Filter, keine Mindestbewertung und keine „Empfehlungen“.

- Ein Fahrer **in der Pause** bleibt am selben Platz stehen. Auf dem Knopf steht „Pause“, weil er gerade keine Anfragen annimmt.
- Ein Fahrer **verschwindet**, wenn er den Dienst beendet oder dein Addon 210 Sekunden nichts von ihm gehört hat (er meldet sich einmal pro Minute).

## 3. Die Bewertung

- Nach einer abgeschlossenen Fahrt gibt der Fahrgast **1 bis 5 Sterne**.
- **Eine Stimme pro Fahrgast und Fahrer.** Wer zehnmal mit demselben Fahrer fährt, hat eine Stimme. Sie lässt sich unter *Fahrten* jederzeit ändern; die neue ersetzt die alte.
- Die Bewertung ist der **einfache Durchschnitt**: Summe der Sterne geteilt durch Zahl der Stimmen, auf zwei Nachkommastellen gerundet. Keine Gewichtung, kein Bonus für viele Stimmen, kein Verblassen alter Stimmen.
- **Verglichen wird genau die Zahl, die du siehst.** 4.75 und 4.75 sind dieselbe Bewertung, auch wenn es vor dem Runden 4.748 und 4.752 waren. Dann entscheidet die Dienstzeit.

Eine Folge, die wir in Kauf nehmen: Eine einzige 5-Sterne-Stimme ergibt 5.00 und steht über 4.98 aus 200 Stimmen. Jede Korrektur dafür wäre ein verstecktes Gewicht. Stattdessen steht die Stimmenzahl neben jeder Bewertung, und du entscheidest.

## 4. Woher die Stimmen kommen

Es gibt keinen Server. Die Addons sprechen über einen versteckten Chatkanal miteinander.

1. Der Fahrgast nimmt die Beschwörung im Fenster des Spiels an, während er in der Gruppe des Fahrers ist. Erst dann erscheint eine Fahrt in seiner Liste, die er bewerten kann.
2. Das Addon des Fahrgasts schickt die Stimme an alle im Kanal.
3. Jedes Addon prüft und speichert sie: `Fahrer, Fahrgast, Sterne`.
4. Das Addon des Fahrgasts wiederholt seine eigenen Stimmen für Fahrer im Dienst etwa alle fünf bis sechs Minuten, damit auch später Dazugekommene sie hören.

Was das empfangende Addon prüft:

- **Der Fahrgast ist der Absender der Nachricht**, und den nennt der Spielserver. Ein Name im Text wird dafür nie verwendet. Niemand kann im Namen eines anderen abstimmen.
- **Stimmen werden nie für andere weitergegeben.** Dein Addon wiederholt nur deine eigenen. Niemand kann also „ich habe gehört, dass ...“ erfinden.
- **Eine Stimme für sich selbst wird verworfen.**
- **Fahrer senden nie ihre eigene Bewertung.** Ihre Meldung hat dafür kein Feld.
- **Eine Stimme muss öffentlich sein.** Per Flüstern geschickte werden verworfen. So kann niemand auf diesem Weg verschiedenen Spielern verschiedene Stimmen zeigen.
- Ein Absender kann in deinem Addon höchstens 500 Fahrer bewerten. Das begrenzt nur Fluten erfundener Namen.

Stimmen werden in `Wuber2DB` gespeichert und überstehen ein Logout. **Jede einzelne Stimme ist offen**: Klicke auf einen Fahrer, um zu sehen, wer wie viele Sterne gegeben hat. Auch dein Name ist für andere sichtbar, wenn du abstimmst.

## 5. Im Dienst seit

Die Dienstzeit entscheidet bei gleicher Bewertung. Sie darf deshalb keine bloße Behauptung des Fahrers sein.

- Sie beginnt mit *Dienst beginnen*. Eine **Pause** hält sie nicht an, ein **/reload** behält sie, ein **Logout oder Verbindungsabbruch** beendet sie.
- Das Addon des Fahrers sendet den Beginn. Jedes empfangende Addon prüft ihn ([`Core/Duty.lua`](../Wuber2/Core/Duty.lua)):
  1. Ein Beginn in der Zukunft zählt als jetzt.
  2. Ein Beginn vor mehr als 24 Stunden wird nicht geglaubt und zählt als jetzt.
  3. Ein einmal gehörter Beginn kann nur später werden, nie früher.
  4. Nach Dienstende kann die neue Schicht nicht vor dem Ende der letzten beginnen.
  5. Hört ein Addon schon länger als drei Minuten zu und hört einen Fahrer zum ersten Mal, rechnet es ihm höchstens drei Minuten an: Es hätte ihn sonst vorher gehört.

## 6. Was das nicht verhindern kann

Es gibt keine zentrale Instanz, und wir wollen nichts anderes vorgeben.

- **Verschiedene Addons können verschiedene Bewertungen zeigen.** Dein Addon kennt nur die Stimmen, die es gehört hat. Wer neu ist, beginnt ohne Stimmen und sammelt sie, sobald die Abstimmenden online sind. Die Regeln sind für alle gleich, die bekannten Stimmen nicht.
- **Zweitcharaktere.** Eine Person mit fünf Charakteren hat fünf Stimmen. Jeder Name ist sichtbar, es kann also auffallen, lässt sich technisch aber nicht ausschließen.
- **Veränderte Addons.** Der Code ist offen und läuft auf den Rechnern der Spieler. Jemand kann eine Version bauen, die ohne Fahrt abstimmt, oder Stimmen mit Freunden absprechen. Andere Addons können nicht prüfen, ob die Fahrt stattgefunden hat. Was so eine Version nicht kann: unter fremdem Namen abstimmen, unter einem Namen doppelt abstimmen oder die Reihenfolge auf *deinem* Bildschirm anders als durch Stimmen ändern.
- **Eine falsche Dienstzeit** glauben Addons, die sich gerade erst verbunden haben (bis 24 Stunden zurück). Sie zählt nur bei gleicher Bewertung.
- **Alte Stimmen bleiben.** Eine Stimme zählt, bis der Fahrgast sie ändert, auch wenn der Fahrer inzwischen besser oder schlechter geworden ist.

Es gibt keine versteckten Gegenmaßnahmen: keine Sperrlisten, keine „vertrauenswürdigen“ Spieler, keine von Hand aussortierten Stimmen. Jede davon wäre ein Weg, das Ranking zu beeinflussen.

## 7. Selbst nachprüfen

| Frage | Datei |
|---|---|
| Wer steht über wem? | [`Wuber2/Core/Ranking.lua`](../Wuber2/Core/Ranking.lua) |
| Wie entsteht der Durchschnitt? | [`Wuber2/Core/Ratings.lua`](../Wuber2/Core/Ratings.lua) |
| Ist die Dienstzeit plausibel? | [`Wuber2/Core/Duty.lua`](../Wuber2/Core/Duty.lua) |
| Was wird empfangen und gespeichert? | [`Wuber2/Net/Board.lua`](../Wuber2/Net/Board.lua) |
| Was geht über die Leitung? | [`PROTOCOL.md`](PROTOCOL.md) |
| Betrugsversuche als Tests | [`tests/ride_test.lua`](../tests/ride_test.lua) |

## 8. Regeln ändern

Eine Änderung am Ranking braucht einen öffentlichen Pull Request, der diese Seite, die englische Fassung, den Text im Spiel und die Tests gemeinsam ändert. Änderungen, die einzelne Fahrer durch etwas anderes als Stimmen und Dienstzeit nach vorn bringen, werden nicht angenommen.
