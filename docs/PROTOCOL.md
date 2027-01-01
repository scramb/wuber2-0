# The messages

Addon prefix `Wuber2`, fields separated by `;`, at most 250 bytes. The channel is `Wuber2A` (Alliance) or `Wuber2H` (Horde). A message that comes another way than listed is dropped. The sender is always the one the game server names.

## On the channel, for everybody

| Message | Meaning |
|---|---|
| `D;1;state;start;price;map;queue;place` | I am on duty. `1` is the protocol version, state `o` open or `p` on a break, start in server time (s), price in copper, map the uiMapID, queue the number of riders waiting, place the subzone. Once a minute and after changes |
| `X` | I am off duty |
| `H` | I am new here, who is on duty? Each driver answers with a `D` at a random moment |
| `R;driver;stars;driver;stars;...` | My own votes, 1 to 5 |

A `D` has no field for a rating: drivers cannot say anything about their own.

## By addon whisper, for one ride

`id` is a number the rider picks. Answers with another id are ignored.

| Message | From | Meaning |
|---|---|---|
| `Q;id;price` | rider | A ride, please, at this price |
| `A;id;position` | driver | You are in the queue, at this position |
| `N;id;reason` | driver | No: `off`, `paused`, `full`, `price` (it has changed), `removed`, `timeout` |
| `S;id;invited` / `S;id;summoning` | driver | The group invite is out / the summon is being cast |
| `L;id` | rider | The summon is accepted, I am there |
| `C;id` | rider | Cancelled |
