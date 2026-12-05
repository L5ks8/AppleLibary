--!nocheck
-- Utils/Search.lua: Fuzzy + Substring scoring and safe RichText match highlighting

local Search = {}

function Search.Trim(str)
	if str == nil then
		return ""
	end
	return (tostring(str):gsub("^%s+", ""):gsub("%s+$", ""))
end

function Search.EscapeRichText(str)
	if str == nil then
		return ""
	end
	local s = tostring(str)
	s = s:gsub("&", "&amp;")
	s = s:gsub("<", "&lt;")
	s = s:gsub(">", "&gt;")
	return s
end

function Search.ColorToHex(c3)
	local r = math.clamp(math.round(c3.R * 255), 0, 255)
	local g = math.clamp(math.round(c3.G * 255), 0, 255)
	local b = math.clamp(math.round(c3.B * 255), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

local function isWordBoundary(lowerStr, pos)
	if pos <= 1 then
		return true
	end
	local prev = string.sub(lowerStr, pos - 1, pos - 1)
	return prev == " " or prev == "-" or prev == "_" or prev == "/" or prev == ":"
end

-- Returns { Score, SpanStart, SpanEnd } if all chars of q appear in order in target, else nil
local function fuzzySubsequence(lowerTarget, lowerQuery)
	local qLen = #lowerQuery
	local tLen = #lowerTarget
	if qLen == 0 or qLen > tLen then
		return nil
	end
	local firstIdx = nil
	local lastIdx = nil
	local cursor = 1
	local positions = {}
	for qi = 1, qLen do
		local ch = string.sub(lowerQuery, qi, qi)
		local found = string.find(lowerTarget, ch, cursor, true)
		if not found then
			return nil
		end
		if not firstIdx then
			firstIdx = found
		end
		lastIdx = found
		table.insert(positions, found)
		cursor = found + 1
	end
	return {
		First = firstIdx,
		Last = lastIdx,
		Positions = positions,
	}
end

function Search.Score(query, title, desc, tabTitle, sectionTitle)
	local q = string.lower(Search.Trim(query))
	if q == "" then
		return 0
	end

	local lTitle = string.lower(tostring(title or ""))
	local lDesc = string.lower(tostring(desc or ""))
	local lTab = string.lower(tostring(tabTitle or ""))
	local lSection = string.lower(tostring(sectionTitle or ""))

	local best = 0

	-- 1. Exact literal substring in Title
	local tPos = string.find(lTitle, q, 1, true)
	if tPos then
		local ratio = math.clamp(#q / math.max(1, #lTitle), 0, 1)
		if tPos == 1 then
			best = math.max(best, math.clamp(math.round(98 + ratio), 98, 99))
		elseif isWordBoundary(lTitle, tPos) then
			best = math.max(best, math.clamp(math.round(97 + ratio), 97, 98))
		else
			local s = math.clamp(97 - math.floor((tPos - 1) / 4), 90, 97)
			best = math.max(best, s)
		end
	end

	-- 2. Exact literal substring in Description
	local dPos = string.find(lDesc, q, 1, true)
	if dPos then
		local bonus = (#q >= 3 and isWordBoundary(lDesc, dPos)) and 2 or 0
		local s = math.clamp(84 - math.floor((dPos - 1) / 8) + bonus, 78, 88)
		best = math.max(best, s)
	end

	-- 3. Exact literal substring in Tab or Section title
	if string.find(lTab, q, 1, true) or string.find(lSection, q, 1, true) then
		best = math.max(best, 75)
	end

	-- 4. Ordered fuzzy subsequence in Title (only if not already matched as substring in Title)
	if not tPos and #q >= 2 then
		local sub = fuzzySubsequence(lTitle, q)
		if sub then
			local span = math.max(1, sub.Last - sub.First + 1)
			local s = math.clamp(math.floor(54 + (21 * (#q / span))), 54, 75)
			best = math.max(best, s)
		end
	end

	-- 5. Ordered fuzzy subsequence in Description
	if best == 0 and #q >= 2 then
		local subD = fuzzySubsequence(lDesc, q)
		if subD then
			local span = math.max(1, subD.Last - subD.First + 1)
			local s = math.clamp(math.floor(48 + (18 * (#q / span))), 48, 66)
			best = math.max(best, s)
		end
	end

	return best
end

local function wrapHighlight(rawSlice, colorHex, strokeHex, strokeThickness)
	local escaped = Search.EscapeRichText(rawSlice)
	return string.format(
		'<b><font color="%s"><stroke color="%s" thickness="%s">%s</stroke></font></b>',
		colorHex,
		strokeHex,
		tostring(strokeThickness or "0.8"),
		escaped
	)
end

function Search.HighlightRichText(text, query, colorHex, strokeHex, strokeThickness)
	local raw = tostring(text or "")
	local q = Search.Trim(query)
	if raw == "" or q == "" then
		return Search.EscapeRichText(raw)
	end

	colorHex = colorHex or "#FFFFFF"
	strokeHex = strokeHex or "#7A7A84"
	strokeThickness = strokeThickness or "0.8"

	local lowerRaw = string.lower(raw)
	local lowerQ = string.lower(q)
	local qLen = #lowerQ

	-- First pass: exact literal substring occurrences
	local out = {}
	local cursor = 1
	local matchedAny = false
	while cursor <= #raw do
		local sIdx, eIdx = string.find(lowerRaw, lowerQ, cursor, true)
		if not sIdx then
			break
		end
		matchedAny = true
		if sIdx > cursor then
			table.insert(out, Search.EscapeRichText(string.sub(raw, cursor, sIdx - 1)))
		end
		table.insert(out, wrapHighlight(string.sub(raw, sIdx, eIdx), colorHex, strokeHex, strokeThickness))
		cursor = eIdx + 1
	end

	if matchedAny then
		if cursor <= #raw then
			table.insert(out, Search.EscapeRichText(string.sub(raw, cursor)))
		end
		return table.concat(out)
	end

	-- Second pass: ordered fuzzy subsequence characters (grouped into contiguous runs)
	local sub = fuzzySubsequence(lowerRaw, lowerQ)
	if not sub or #sub.Positions ~= qLen then
		return Search.EscapeRichText(raw)
	end

	local posSet = {}
	for _, idx in ipairs(sub.Positions) do
		posSet[idx] = true
	end

	local fOut = {}
	local i = 1
	local n = #raw
	while i <= n do
		local isHit = posSet[i] == true
		local j = i
		while j < n and (posSet[j + 1] == true) == isHit do
			j += 1
		end
		local slice = string.sub(raw, i, j)
		if isHit then
			table.insert(fOut, wrapHighlight(slice, colorHex, strokeHex, strokeThickness))
		else
			table.insert(fOut, Search.EscapeRichText(slice))
		end
		i = j + 1
	end

	return table.concat(fOut)
end

return Search
