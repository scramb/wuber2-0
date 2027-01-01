# Wuber 2

Call a Warlock summon like a ride, in World of Warcraft: Forever. You see every Warlock on duty, where they summon to, what they charge and how they are rated, and you pick one.

Wuber 2 is a new, fully open code base modelled on [Wuber](https://github.com/WuberAddon/wuber) by Anita Lift, which ended with version 4.2.0. Thank you for the original.

*Deutsch: Das Addon spricht Deutsch. Wie das Ranking funktioniert, steht ausführlich in [docs/RANKING.de.md](docs/RANKING.de.md).*

## The ranking in three lines

1. **The best rated driver stands first.**
2. **Same rating: whoever has been on duty longer stands higher.**
3. **Every driver is listed, with their rating, and you can pick any of them.**

There is no paid place, no badge that moves anybody, no list of names and no setting that changes the order. The whole ranking is one short file, [`Ranking.lua`](Wuber2/Core/Ranking.lua), and a test fails if it ever looks at anything but the rating, the start of duty and, for an exact tie, the name.

**[How the ranking works, in detail](docs/RANKING.md)** ([deutsch](docs/RANKING.de.md)), including what it cannot prevent.

## Install

1. Download this repository (Code, Download ZIP).
2. Copy the folder `Wuber2` into `World of Warcraft\_forever_\Interface\AddOns`.
3. Restart the game and type `/wuber2`.

Status: version 0.1.0. The tests run whole clients against each other outside the game; **it has not been played in the real client yet**. Please report what you find in the issues.

## Use

| | |
|---|---|
| `/wuber2` or `/w2` | open or close the window |
| `/wuber2 drive` | the driver's page |
| `/wuber2 ranking` | the rules of the ranking |
| `/wuber2 minimap` | show or hide the minimap button |

**Riders.** Click *Ride* beside a driver. The driver's addon puts you in the queue and invites you when there is room. Accept the invite, accept the summon, pay in the trade window, rate the ride under *Trips*. Click a driver's row to see why they stand where they stand and who gave which stars.

**Drivers.** Any Warlock who knows Ritual of Summoning. Set a price (0 is free), press *Go on duty*, stand where you want to summon to and have two players in your group to click the portal. Riders are invited in the order they asked. The separate *Summon* button targets the next rider and casts; it can be dragged.

Wuber 2 never moves gold, never writes in chat and never accepts anything for you.

## What is different from Wuber

Wuber 2 covers the heart of it: the list, booking, queue, invites, summoning, trips and ratings. It does not have food and water delivery, raid mode, clicker search, flight maps, themes or riders by chat whisper. It uses its own channel and does **not** see drivers or riders who still use Wuber; the two can be installed side by side.

## Code

| Folder | What is in it |
|---|---|
| `Wuber2/Core` | the ranking, ratings, duty time and messages: pure functions without the game |
| `Wuber2/Net` | the channel, the outgoing queue, the board of drivers and votes |
| `Wuber2/Ride` | the rider's and the driver's side of a ride |
| `Wuber2/UI` | window, tabs, summon button |
| `tests` | a small stand-in for the game and the tests |

    sh tests/check.sh         # syntax and stray globals (needs luac5.1)
    lua5.1 tests/run.lua      # all tests

The messages between clients are described in [docs/PROTOCOL.md](docs/PROTOCOL.md). Issues and pull requests are welcome. A change that gives anybody a better place by other means than votes and time on duty will not be merged.

## Licence

[GPL-3.0-only](LICENSE), credits in [NOTICE](NOTICE). World of Warcraft is a trademark of Blizzard Entertainment; this project is not affiliated with Blizzard.
