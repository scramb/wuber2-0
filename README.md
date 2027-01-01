# Wuber 2

**Warlock summons for World of Warcraft: Forever. The best rated driver stands first. Always.**

*[Deutsch](README.de.md)*

You see every Warlock on duty, where they summon to, what they charge and how they are rated. You pick one, get invited and get summoned.

## Who stands first?

1. **The best rating stands first.**
2. **Same rating: whoever has been on duty longer.**
3. **Everybody is listed**, with their rating, and you choose freely.

| # | Driver | Rating (votes) | On duty | Why here |
|---|---|---|---|---|
| 1 | Aldra | 4.90 (10) | 0h 20m | highest rating |
| 2 | Borin | 4.75 (4) | 3h 10m | same rating as Cetra, longer on duty |
| 3 | Cetra | 4.75 (80) | 1h 05m | same rating as Borin, shorter on duty |
| 4 | Elin | new (0) | 5h 00m | no votes yet |

**Nobody can buy, unlock or set a better place, the authors included.** No paid places, no founder perks, no favourites on top, no hidden lists. Click a driver in the game to see why they stand there and who gave which stars.

See for yourself: the whole order is one short file, [`Ranking.lua`](Wuber2/Core/Ranking.lua). Everything about votes, duty time and **what the system cannot prevent** (second characters, modified addons) is in **[How the ranking works](docs/RANKING.md)**.

## Install

1. Download the newest `Wuber2-...-forever.zip` from the [releases](https://github.com/scramb/wuber2-0/releases).
2. Unzip it and copy the folder `Wuber2` into `World of Warcraft\_forever_\Interface\AddOns`.
3. Restart the game and type `/wuber2`.

Status: version 0.1.0. The tests run whole clients against each other outside the game; **it has only been tried briefly in the real client so far**. Please report what you find in the issues.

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

## Where it comes from

Wuber 2 is a new code base modelled on [Wuber](https://github.com/WuberAddon/wuber) by Anita Lift, which ended with version 4.2.0. Thank you for the original. Wuber 2 is an independent project.

## Licence

[GPL-3.0-only](LICENSE), credits in [NOTICE](NOTICE). World of Warcraft is a trademark of Blizzard Entertainment; this project is not affiliated with Blizzard.
