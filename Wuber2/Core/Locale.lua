-- The words on the screen. The key is the English text; a missing translation shows the key.
local _, ns = ...
local L = setmetatable({}, { __index = function(_, key) return key end })
ns.L = L

L.RANKING_TEXT = [[
|cffffd100The order|r
1. The higher rating stands higher. New drivers without votes come after all rated ones.
2. Same rating: whoever has been on duty longer stands higher.
3. Same rating and the same second on duty: sorted by name.
That is all. Price, place, queue, breaks, the number of votes, friends, guild: nothing else counts. Nobody can buy, unlock or set a better place, the authors of this addon included.

|cffffd100The rating|r
The plain average of all votes, to two decimals. The list compares exactly the number you see. Every rider has one vote per driver, from 1 to 5 stars, and can change it. Click a driver to see every vote and the name behind it.

|cffffd100Where votes come from|r
After a summon the rider's own client sends the vote to everybody. The game server says who sent it, so nobody can vote in another player's name. Drivers never send their own rating. Your client collects the votes it hears and repeats only your own.

|cffffd100On duty since|r
The time runs from "Go on duty". A break does not stop it, a /reload keeps it, a logout ends it. Your client does not simply believe the time: it checks it against what it heard itself.

|cffffd100Everybody is listed|r
All drivers your client hears are in the list, with their rating, also those on a break. There is no filter and nobody is hidden. A driver leaves the list when they go off duty or have been silent for three and a half minutes.

|cffffd100The limits|r
There is no central server. Your client knows the votes it has heard, so two players can see slightly different ratings. Votes from second characters and manipulated addons cannot be ruled out. That is why every vote is shown with its name. The details are in docs/RANKING.md of the source code.]]

if GetLocale() ~= "deDE" then return end

for key, text in pairs({
	["free"] = "gratis", ["new"] = "neu",
	["You already have a ride. Cancel it first."] = "Du hast schon eine Fahrt. Brich sie zuerst ab.",
	["You cannot ride with yourself."] = "Du kannst nicht mit dir selbst fahren.",
	["%s did not answer. Pick another driver."] = "%s hat nicht geantwortet. Wähle einen anderen Fahrer.",
	["Ride cancelled."] = "Fahrt abgebrochen.",
	["%s is no longer on duty."] = "%s ist nicht mehr im Dienst.",
	["%s is taking a break."] = "%s macht gerade Pause.",
	["The queue of %s is full."] = "Die Warteschlange von %s ist voll.",
	["%s has changed the price. Have another look."] = "%s hat den Preis geändert. Schau noch einmal hin.",
	["%s has taken you off the queue."] = "%s hat dich aus der Warteschlange genommen.",
	["%s invited you, but you did not join."] = "%s hat dich eingeladen, aber du bist nicht beigetreten.",
	["%s has invited you. Accept the group invite."] = "%s hat dich eingeladen. Nimm die Gruppeneinladung an.",
	["You have arrived. Pay %s %s and rate the ride."] = "Du bist da. Bezahle %s %s und bewerte die Fahrt.",
	["You have arrived. The ride with %s was free. Please rate it."] = "Du bist da. Die Fahrt mit %s war gratis. Bitte bewerte sie.",
	["Only a Warlock who knows Ritual of Summoning can drive."] = "Nur Hexenmeister mit Ritual der Beschwörung können fahren.",
	["%s wants a summon."] = "%s möchte beschworen werden.",
	["Ride"] = "Mitfahren", ["Ride (%d)"] = "Mitfahren (%d)", ["Break"] = "Pause",
	["Cancel ride"] = "Abbrechen", ["Driver"] = "Fahrer", ["Rating (votes)"] = "Bewertung", ["On duty"] = "Im Dienst",
	["Summons to"] = "Beschwört nach", ["Price"] = "Preis",
	["Asking %s ..."] = "%s wird gefragt ...",
	["%s has accepted. Your place in the queue: %d"] = "%s hat angenommen. Dein Platz in der Warteschlange: %d",
	["%s is summoning you. Accept the summon."] = "%s beschwört dich. Nimm die Beschwörung an.",
	["The only driver on duty."] = "Der einzige Fahrer im Dienst.",
	["First: the highest rating."] = "Ganz oben: die höchste Bewertung.",
	["First: same rating as the next one, but longer on duty."] = "Ganz oben: gleiche Bewertung wie der Nächste, aber länger im Dienst.",
	["First: same rating and duty time as the next one, sorted by name."] = "Ganz oben: Bewertung und Dienstzeit wie beim Nächsten, nach Name sortiert.",
	["Below %s: no votes yet."] = "Unter %s: noch keine Stimmen.",
	["Below %s: lower rating."] = "Unter %s: niedrigere Bewertung.",
	["Below %s: same rating, shorter on duty."] = "Unter %s: gleiche Bewertung, kürzer im Dienst.",
	["Below %s: same rating and duty time, sorted by name."] = "Unter %s: gleiche Bewertung und Dienstzeit, nach Name sortiert.",
	["Connecting to the Wuber 2 channel ..."] = "Verbinde mit dem Kanal von Wuber 2 ...",
	["%d drivers on duty. All of them, best rated first."] = "%d Fahrer im Dienst. Alle, die besten zuerst.",
	["Click a driver to see why they stand there and who gave which stars."] = "Klicke auf einen Fahrer: warum er dort steht und wer wie viele Sterne gab.",
	["No votes yet."] = "Noch keine Stimmen.",
	["waiting"] = "wartet", ["invited"] = "eingeladen", ["in the group"] = "in der Gruppe",
	["Remove"] = "Entfernen", ["Set price"] = "Preis setzen",
	["Type a price such as 1g 50s. 0 is free."] = "Gib einen Preis ein, z. B. 1g 50s. 0 ist gratis.",
	["Riders are summoned to where you stand. You need two more players in your group to click the portal. Riders are invited by themselves, in the order they asked."] =
		"Fahrgäste kommen dorthin, wo du stehst. Zwei weitere Spieler deiner Gruppe müssen das Portal anklicken. Fahrgäste werden automatisch eingeladen, in der Reihenfolge ihrer Anfrage.",
	["Drive"] = "Fahren", ["Go off duty"] = "Dienst beenden", ["Go on duty"] = "Dienst beginnen",
	["End break"] = "Pause beenden", ["Take a break"] = "Pause machen", ["Off duty"] = "Nicht im Dienst",
	["On a break, on duty for %s"] = "Pause, im Dienst seit %s", ["On duty for %s"] = "Im Dienst seit %s",
	["Your price: %s"] = "Dein Preis: %s", ["Earned: %s"] = "Verdient: %s",
	["Trips"] = "Fahrten",
	["Rate your driver. You have one vote per driver and can change it here. Everybody sees your name and your stars."] =
		"Bewerte deinen Fahrer. Du hast eine Stimme pro Fahrer und kannst sie hier ändern. Alle sehen deinen Namen und deine Sterne.",
	["How the ranking works"] = "So geht das Ranking",
	["Summon %s"] = "%s beschwören", ["Nobody to summon"] = "Niemand zu beschwören",
	["Click to open, drag to move."] = "Klicken zum Öffnen, ziehen zum Verschieben.",
	RANKING_TEXT = [[
|cffffd100Die Reihenfolge|r
1. Die höhere Bewertung steht weiter oben. Neue Fahrer ohne Stimmen kommen nach allen bewerteten.
2. Gleiche Bewertung: Wer länger im Dienst ist, steht weiter oben.
3. Gleiche Bewertung und dieselbe Sekunde Dienstbeginn: nach Name.
Das ist alles. Preis, Ort, Warteschlange, Pausen, Zahl der Stimmen, Freunde, Gilde: Nichts anderes zählt. Niemand kann einen besseren Platz kaufen, freischalten oder einstellen, auch nicht die Autoren dieses Addons.

|cffffd100Die Bewertung|r
Der einfache Durchschnitt aller Stimmen mit zwei Nachkommastellen. Verglichen wird genau die Zahl, die du siehst. Jeder Fahrgast hat eine Stimme pro Fahrer, 1 bis 5 Sterne, und kann sie ändern. Klicke auf einen Fahrer, um jede Stimme mit Namen zu sehen.

|cffffd100Woher die Stimmen kommen|r
Nach einer Beschwörung schickt das Addon des Fahrgasts die Stimme an alle. Der Spielserver sagt, wer sie geschickt hat. Niemand kann also im Namen eines anderen abstimmen. Fahrer senden nie ihre eigene Bewertung. Dein Addon sammelt die Stimmen, die es hört, und wiederholt nur deine eigenen.

|cffffd100Im Dienst seit|r
Die Zeit läuft ab "Dienst beginnen". Eine Pause hält sie nicht an, ein /reload behält sie, ein Logout beendet sie. Dein Addon glaubt die Zeit nicht einfach, sondern prüft sie an dem, was es selbst gehört hat.

|cffffd100Alle stehen in der Liste|r
Alle Fahrer, die dein Addon hört, stehen mit ihrer Bewertung in der Liste, auch in der Pause. Es gibt keinen Filter und niemand wird versteckt. Ein Fahrer verschwindet, wenn er den Dienst beendet oder dreieinhalb Minuten still war.

|cffffd100Die Grenzen|r
Es gibt keinen zentralen Server. Dein Addon kennt die Stimmen, die es gehört hat. Zwei Spieler können deshalb leicht verschiedene Bewertungen sehen. Stimmen von Zweitcharakteren und manipulierte Addons lassen sich nicht ausschließen. Darum steht an jeder Stimme ein Name. Einzelheiten stehen in docs/RANKING.de.md im Quellcode.]],
}) do L[key] = text end
