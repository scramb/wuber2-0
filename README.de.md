# Wuber 2

**Hexenmeister-Beschwörungen für World of Warcraft: Forever. Der bestbewertete Fahrer steht ganz oben. Immer.**

*[English](README.md)*

Du siehst jeden Hexenmeister im Dienst, wohin er beschwört, was er verlangt und wie er bewertet ist. Du suchst dir einen aus, wirst eingeladen und beschworen.

## Wer steht oben?

1. **Die beste Bewertung steht oben.**
2. **Gleiche Bewertung: wer länger im Dienst ist.**
3. **Alle stehen in der Liste**, mit Bewertung, und du wählst frei.

| # | Fahrer | Bewertung (Stimmen) | Im Dienst | Warum hier |
|---|---|---|---|---|
| 1 | Aldra | 4.90 (10) | 0h 20m | höchste Bewertung |
| 2 | Borin | 4.75 (4) | 3h 10m | gleich bewertet wie Cetra, länger im Dienst |
| 3 | Cetra | 4.75 (80) | 1h 05m | gleich bewertet wie Borin, kürzer im Dienst |
| 4 | Elin | neu (0) | 5h 00m | noch keine Stimmen |

**Niemand kann einen besseren Platz kaufen, freischalten oder einstellen, auch nicht die Autoren.** Keine bezahlten Plätze, keine Gründer-Vorteile, keine Favoriten ganz oben, keine versteckten Listen. Klicke im Spiel auf einen Fahrer: Du siehst, warum er dort steht und wer wie viele Sterne gab.

Prüf es nach: Die ganze Sortierung ist eine kurze Datei, [`Ranking.lua`](Wuber2/Core/Ranking.lua). Alles über Stimmen, Dienstzeit und **was das System nicht verhindern kann** (Zweitcharaktere, veränderte Addons) steht in **[So funktioniert das Ranking](docs/RANKING.de.md)**.

## Installieren

1. Die neueste `Wuber2-...-forever.zip` bei den [Releases](https://github.com/scramb/wuber2-0/releases) herunterladen.
2. Entpacken und den Ordner `Wuber2` nach `World of Warcraft\_forever_\Interface\AddOns` kopieren.
3. Das Spiel neu starten und `/wuber2` eingeben.

Stand: Version 0.1.0. Die Tests lassen ganze Clients außerhalb des Spiels gegeneinander laufen; **im echten Spiel wurde es bisher nur kurz ausprobiert**. Fehler bitte als Issue melden.

## Benutzen

**Fahrgäste:** Neben einem Fahrer auf *Mitfahren* klicken. Sobald Platz ist, wirst du eingeladen. Einladung annehmen, Beschwörung annehmen, im Handelsfenster bezahlen und unter *Fahrten* bewerten.

**Fahrer:** Jeder Hexenmeister mit Ritual der Beschwörung. Preis setzen (0 ist gratis), *Dienst beginnen* drücken und dort stehen, wohin du beschwören willst. Zwei weitere Spieler deiner Gruppe müssen das Portal anklicken. Fahrgäste werden in der Reihenfolge ihrer Anfrage eingeladen. Der eigene Beschwören-Knopf nimmt den nächsten Fahrgast ins Ziel und zaubert.

Wuber 2 bewegt nie Gold, schreibt nie in den Chat und nimmt nie etwas für dich an.

## Unterschiede zu Wuber

Enthalten sind Liste, Buchung, Warteschlange, Einladungen, Beschwörung, Fahrten und Bewertungen. Es fehlen Essen und Wasser, Raidmodus, Suche nach Portalhelfern, Flugkarten, Themes und Buchungen per Flüstern. Wuber 2 hat einen eigenen Kanal und sieht **keine** Spieler, die noch Wuber nutzen. Beide können nebeneinander installiert sein.

## Herkunft und Lizenz

Neue Codebasis nach dem Vorbild von [Wuber](https://github.com/WuberAddon/wuber) von Anita Lift, das mit Version 4.2.0 endete. Danke für das Original. Wuber 2 ist ein unabhängiges Projekt unter [GPL-3.0](LICENSE), siehe [NOTICE](NOTICE). Keine Verbindung zu Blizzard Entertainment.

Aufbau des Codes und Tests: siehe [englische README](README.md#code).
