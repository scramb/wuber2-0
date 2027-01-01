-- Since when has a driver been on duty? This is the tie-break of the ranking, so the
-- driver's word alone is not enough. Each client checks it against what it heard itself.
--
-- RULES (docs/RANKING.md):
--  1. A start in the future counts as now.
--  2. A start more than 24 hours ago is not believed and counts as now.
--  3. Once I have heard a start, that driver can only ever move it later, never earlier.
--  4. Going off duty ends it. The next shift cannot start before I heard the last one end.
--  5. If I have been listening for longer than GRACE and this driver is new to me, they
--     cannot have been on duty much longer than GRACE: I would have heard them.
--
-- This file is pure: times come in as arguments (server time, seconds).
local _, ns = ...
local Duty = {}
ns.Duty = Duty

Duty.GRACE = 180         -- three missed announcements
Duty.MAX_AGE = 24 * 3600

-- known: what I remember of this driver: { start = accepted start, ended = when I heard them stop }, or nil
-- listening: since when I have been on the channel without a break
function Duty.Accept(known, claimed, now, listening)
	local start = claimed
	if start > now or now - start > Duty.MAX_AGE then start = now end
	if known and known.ended then
		start = math.max(start, known.ended)
	elseif known then
		start = math.max(start, known.start)
	elseif now - listening > Duty.GRACE then
		start = math.max(start, now - Duty.GRACE)
	end
	return start
end
