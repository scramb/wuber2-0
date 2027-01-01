# How the ranking works

*[Deutsch](RANKING.de.md)*

This page describes completely how the list of Warlocks ("drivers") is ordered, where the numbers come from and what the system cannot prevent. If the code ever does something that is not written here, that is a bug.

## 1. The order

Two drivers are compared like this, and the first rule that finds a difference decides:

| | Rule | Who stands higher |
|---|---|---|
| 1 | Rating | the higher one. Drivers without a vote come after all rated drivers |
| 2 | On duty since | whoever has been on duty longer |
| 3 | Name | alphabetical, only so that an exact tie does not flicker |

The whole of it, from [`Core/Ranking.lua`](../Wuber2/Core/Ranking.lua):

```lua
function Ranking.Above(a, b)
	local ra, rb = a.rating or 0, b.rating or 0
	if ra ~= rb then return ra > rb, "rating" end
	if a.start ~= b.start then return a.start < b.start, "duty" end
	return a.key < b.key, "name"
end
```

### Example

| Place | Driver | Rating | Votes | On duty | Why here |
|---|---|---|---|---|---|
| 1 | Aldra | 4.90 | 10 | 0h 20m | highest rating |
| 2 | Borin | 4.75 | 4 | 3h 10m | lower rating than Aldra, duty time does not matter |
| 3 | Cetra | 4.75 | 80 | 1h 05m | same rating as Borin, shorter on duty. More votes do not help |
| 4 | Dorn | 2.00 | 1 | 6h 00m | lower rating |
| 5 | Elin | new | 0 | 5h 00m | no votes yet |
| 6 | Fenn | new | 0 | 0h 10m | no votes yet, shorter on duty than Elin |

In the game, click a driver: the window says in one sentence why they stand there. The sentence comes from the same function that made the order.

### What does not count

Price, place, length of the queue, breaks, the number of votes, how many rides somebody has given, friends, guild, earlier rides with you, level, the version of the addon, and who wrote the addon. There are no favourites on top, no paid or unlocked places and no built-in names. No setting and no message changes the order.

[`tests/ranking_test.lua`](../tests/ranking_test.lua) hands the function drivers that raise an error when any field other than the three above is read.

## 2. Everybody is visible

Every driver your client hears is in the list with their rating and number of votes, and you can request a ride from any of them, whatever their place. There is no filter, no minimum rating and no "recommended" selection.

- A driver **on a break** stays in the list at the same place. The button says "Break", because they take no requests for the moment.
- A driver **leaves the list** when they go off duty, or when your client has heard nothing from them for 210 seconds (an announcement comes once a minute).

## 3. The rating

- After a finished ride the rider gives **1 to 5 stars**.
- **One vote per rider and driver.** Whoever rides ten times with the same driver has one vote. It can be changed at any time under *Trips*; the new one replaces the old one.
- The rating is the **plain average**: the sum of the stars divided by the number of votes, rounded to two decimals. No weighting, no bonus for many votes, no fading of old votes.
- **The list compares exactly the number you see.** 4.75 and 4.75 are the same rating, even if they were 4.748 and 4.752 before rounding. Then the time on duty decides.

A consequence we accept: a single 5-star vote makes 5.00 and stands above 4.98 from 200 votes. Any correction for this would be a hidden weight. Instead, the number of votes stands beside every rating, and you choose.

## 4. Where votes come from

There is no server. The clients talk over a hidden chat channel.

1. The rider accepts the summon in the game's own box while in the driver's group. Only then does a trip appear in their list that can be rated.
2. The rider's client sends the vote to everybody on the channel.
3. Every client checks it and stores it: `driver, rider, stars`.
4. The rider's client repeats its own votes for drivers on duty about every five to six minutes, so that players who come later hear them too.

What a receiving client checks:

- **The rider is the sender of the message**, and the sender is named by the game server. A name inside the message is never used for it. Nobody can vote in another player's name.
- **Votes are never passed on for others.** Your client repeats only your own votes, so nobody can invent "I heard that ...".
- **A vote for oneself is dropped.**
- **Drivers never send their own rating.** The announcement of a driver has no field for it.
- **A vote has to be public.** One sent by whisper is dropped, so nobody can show different players different votes that way.
- One sender can rate at most 500 drivers on your client. This only limits floods of invented names.

Votes are saved in `Wuber2DB` and survive a logout. **Every single vote is open**: click a driver to see who gave how many stars. Your name is visible to others too when you vote.

## 5. On duty since

The time decides between equal ratings, so it must not simply be a claim of the driver.

- It starts with *Go on duty*. A **break** does not stop it, a **/reload** keeps it, a **logout or disconnect** ends it.
- The driver's client sends the start time. Each receiving client checks it ([`Core/Duty.lua`](../Wuber2/Core/Duty.lua)):
  1. A start in the future counts as now.
  2. A start more than 24 hours ago is not believed and counts as now.
  3. Once a start has been heard, it can only move later, never earlier.
  4. After going off duty, a new shift cannot start before the end of the last one.
  5. A client that has been listening for more than three minutes and hears a driver for the first time credits them with at most three minutes: it would have heard them before.

## 6. What this cannot prevent

There is no central authority, and we do not want to pretend otherwise.

- **Different clients can show different ratings.** Your client only knows the votes it has heard. A newcomer starts with none and collects them as the voters come online. The order rules are the same for everybody, the known votes are not.
- **Second characters.** One person with five characters has five votes. Every name is visible, so this can be noticed, but not technically ruled out.
- **Changed addons.** The code is open and runs on players' computers. Somebody can build a version that votes without a ride, or arrange votes with friends. Other clients cannot check whether the ride took place. What such a version cannot do: vote under another name, vote twice under one name, or change the order on *your* screen other than by votes.
- **A false duty time** is believed by clients that have only just connected (up to 24 hours back). It matters only between equal ratings.
- **Old votes stay.** A vote counts until the rider changes it, even if the driver has become better or worse since.

We have no hidden countermeasures: no block lists, no "trusted" players, no votes sorted out by hand. Each of these would be a way to influence the ranking.

## 7. Check it yourself

| Question | File |
|---|---|
| Who stands above whom? | [`Wuber2/Core/Ranking.lua`](../Wuber2/Core/Ranking.lua) |
| How is the average made? | [`Wuber2/Core/Ratings.lua`](../Wuber2/Core/Ratings.lua) |
| Is the duty time plausible? | [`Wuber2/Core/Duty.lua`](../Wuber2/Core/Duty.lua) |
| What is received and stored? | [`Wuber2/Net/Board.lua`](../Wuber2/Net/Board.lua) |
| What goes over the wire? | [`PROTOCOL.md`](PROTOCOL.md) |
| Attempts to cheat, as tests | [`tests/ride_test.lua`](../tests/ride_test.lua) |

## 8. Changing the rules

A change to the ranking needs a public pull request that changes this page, its German version, the text in the game and the tests together. Changes that put individual drivers ahead by anything other than votes and time on duty are not accepted.
