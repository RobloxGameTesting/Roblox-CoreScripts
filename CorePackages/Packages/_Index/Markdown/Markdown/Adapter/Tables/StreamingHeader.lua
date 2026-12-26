local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)

local byte = string.byte
local find = string.find
local gsub = string.gsub
local match = string.match
local rep = string.rep
local split = string.split

local function cellCount(text: string)
	local text2 = match(text, "^%s*(.-)%s*$") or ""
	text2 = gsub(text2, "^|", "")
	text2 = gsub(text2, "|$", "")
	text2 = gsub(text2, "\\|", "")
	local _, count = gsub(text2, "|", "")
	return count + 1
end

local function isBlank(text: string): boolean -- 3 equivalent calls inferred from this helper
	return find(text, "%S") == nil
end

local function isDelimiterRow(text: string): boolean
	if not find(text, "|", 1, true) then
		return false
	end
	local text2 = match(text, "^%s*(.-)%s*$") or ""
	text2 = gsub(text2, "^|", "")
	text2 = gsub(text2, "|$", "")
	for text3 in string.gmatch(text2 .. "|", "([^|]*)|") do
		if not match(text3, "^%s*:?%-+:?%s*$") then
			return false
		end
	end
	return true
end

local function couldBecomeDelimiterRow(text: string, count: number) -- 1 equivalent call inferred from this helper
	return find(text, "^[%s|:%-]*$") ~= nil
		and (isBlank(text) or find(text, "|", 1, true) ~= nil) -- inferred equivalent call
		and cellCount(text) <= count
end

local function delimiterRow(count: number): string -- 2 equivalent calls inferred from this helper
	return "|" .. rep(" --- |", count)
end

local function startsHeader(parts, key: number) -- 2 equivalent calls inferred from this helper
	return byte(parts[key], 1) == 124 and (key == 1 or isBlank(parts[key - 1])) -- inferred equivalent call
end

local object = setmetatable({}, { __mode = "k" })

local function withBlockSpans(key) -- 1 equivalent call inferred from this helper
	local v = object[key]
	if v == nil then
		local clone = table.clone(key)
		clone.includeSourceSpans = "BLOCKS"
		v = table.freeze(clone)
		object[key] = v
	end
	return v
end

local function endsInParagraph(text: string, p: number, p2: number, p3): boolean
	local lastChild = CommonMark.parse(text, withBlockSpans(p3)):getLastChild() -- inferred equivalent call
	if lastChild == nil or lastChild.kind ~= "Paragraph" then
		return false
	end
	local sourceSpans = lastChild:getSourceSpans()
	return #sourceSpans == p2 - p + 1
		and sourceSpans[1]:getLineIndex() == p
		and sourceSpans[#sourceSpans]:getLineIndex() == p2
end

local StreamingHeader = {}

local function lineStart(text: string, p: number) -- 2 equivalent calls inferred from this helper
	local v = p
	while v > 1 and byte(text, v - 1) ~= 10 do
		v -= 1
	end
	return v
end

local function endsNearPipe(text: string): boolean -- 1 equivalent call inferred from this helper
	local v = #text + 1
	local i = lineStart(text, v) -- inferred equivalent call

	if byte(text, i) == 124 then
		return true
	end
	return i > 1 and byte(text, lineStart(text, i - 1)) == 124 -- inferred equivalent call
end

function StreamingHeader.complete(text: string, p)
	local text2 = if find(text, "\r", 1, true) ~= nil then gsub(text, "\r\n?", "\n") else text
	if not endsNearPipe(text2) then -- inferred equivalent call
		return text
	end
	local parts = split(text2, "\n")
	local len = #parts

	if len >= 2 and startsHeader(parts, len - 1) then -- inferred equivalent call
		local part = parts[len - 1]
		local count = cellCount(part)
		local part2 = parts[len]

		local v = if isBlank(part2) then len - 2 else len - 1 -- inferred equivalent call
		if
			couldBecomeDelimiterRow(part2, count) -- inferred equivalent call
			and (not isDelimiterRow(part2) or cellCount(part2) ~= count)
			and endsInParagraph(text2, len - 2, v, p)
		then
			parts[len] = delimiterRow(count) -- inferred equivalent call
			return table.concat(parts, "\n")
		end
		return text
	elseif startsHeader(parts, len) and endsInParagraph(text2, len - 1, len - 1, p) then -- inferred equivalent call
		return text2 .. "\n" .. delimiterRow(cellCount(parts[len])) -- inferred equivalent call
	end
	return text
end

return StreamingHeader