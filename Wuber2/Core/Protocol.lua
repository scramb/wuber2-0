-- The messages between two clients: building, reading and checking them.
-- Pure functions, no game API. The full list is in docs/PROTOCOL.md.
local _, ns = ...
local Protocol = {}
ns.Protocol = Protocol

Protocol.PREFIX = "Wuber2"
Protocol.VERSION = 1
Protocol.MAX_BYTES = 250
Protocol.MAX_PRICE = 100000000 -- 10,000 gold
local MAX_PLACE = 48

-- Free text: no separators, no colour codes, no control characters, never cut inside a letter.
function Protocol.CleanText(text, max)
	text = tostring(text or ""):gsub("[%c;|]", "")
	max = max or MAX_PLACE
	if #text > max then
		while max > 0 and text:byte(max + 1) >= 128 and text:byte(max + 1) < 192 do max = max - 1 end
		text = text:sub(1, max)
	end
	return text
end

function Protocol.Split(text)
	local fields = {}
	for field in (text .. ";"):gmatch("([^;]*);") do fields[#fields + 1] = field end
	return fields
end

-- A whole number from low to high, or nil. Digits only: no "nan", "1e9" or "0x10".
local function whole(text, low, high)
	if type(text) ~= "string" or not text:match("^%d+$") or #text > 12 then return nil end
	local n = tonumber(text)
	return n >= low and n <= high and n or nil
end
Protocol.Whole = whole

-- D: "I am on duty". It carries no rating: a driver has no say in their own.
function Protocol.Duty(d)
	return table.concat({ "D", Protocol.VERSION, d.paused and "p" or "o", d.start, d.price, d.mapID or 0,
		d.queue or 0, Protocol.CleanText(d.place) }, ";")
end

function Protocol.ReadDuty(f)
	if f[2] ~= tostring(Protocol.VERSION) or (f[3] ~= "o" and f[3] ~= "p") then return nil end
	local start, price = whole(f[4], 0, 99999999999), whole(f[5], 0, Protocol.MAX_PRICE)
	local mapID, queue = whole(f[6], 0, 999999), whole(f[7], 0, 99)
	if not (start and price and mapID and queue) then return nil end
	return { paused = f[3] == "p", start = start, price = price, mapID = mapID, queue = queue,
		place = Protocol.CleanText(f[8]) }
end

-- R: the sender's own ratings, as many as fit: "R;driver;stars;driver;stars...".
-- votes: a list of { driver, stars }. Returns a list of messages.
function Protocol.Ratings(votes)
	local out, text = {}, "R"
	for _, v in ipairs(votes) do
		local part = ";" .. Protocol.CleanText(v[1], 120) .. ";" .. v[2]
		if #text + #part > Protocol.MAX_BYTES then
			out[#out + 1] = text
			text = "R"
		end
		text = text .. part
	end
	if text ~= "R" then out[#out + 1] = text end
	return out
end

function Protocol.ReadRatings(f)
	local votes = {}
	for i = 2, #f - 1, 2 do
		local stars = whole(f[i + 1], 1, 5)
		if f[i] ~= "" and stars then votes[#votes + 1] = { f[i], stars } end
	end
	return votes
end
