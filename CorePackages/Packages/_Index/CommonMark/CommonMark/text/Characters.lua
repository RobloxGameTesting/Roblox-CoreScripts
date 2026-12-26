local CommonMark = script:FindFirstAncestor("CommonMark")
local UnicodeLetters = require(CommonMark.internal.data.UnicodeLetters)
local UnicodePunctuation = require(CommonMark.internal.data.UnicodePunctuation)
local UnicodeSpaceSeparators = require(CommonMark.internal.data.UnicodeSpaceSeparators)
local Utf8 = require(CommonMark.internal.port.Utf8)

local byte, char, find = string.byte, string.char, string.find

local Characters = {}

function Characters.find(p: number, text: string, p2: number)
	local start = find(text, char(p), p2 + 1, true)
	return if start then start - 1 else -1
end

function Characters.findLineBreak(text: string, p: number)
	local start = find(text, "[\n\r]", p + 1)
	return if start then start - 1 else -1
end

function Characters.isBlank(text: string): boolean
	return Characters.skipSpaceTab(text, 0, #text) == #text
end

function Characters.hasNonSpace(text: string): boolean
	local len = #text
	local skip = Characters.skip(32, text, 0, len)
	return skip ~= len
end

local function isInRanges(list, p: number): boolean
	local v, v2 = 1, #list // 2
	while v <= v2 do
		local v3 = (v + v2) // 2
		if p < list[v3 * 2 - 1] then
			v2 = v3 - 1
		elseif list[v3 * 2] < p then
			v = v3 + 1
		else
			return true
		end
	end
	return false
end

function Characters.isLetter(p: string, p2: number)
	local codePointAt = Utf8.codePointAt(p, p2)

	return isInRanges(UnicodeLetters, codePointAt)
end

function Characters.isSpaceOrTab(text: string, p: number): boolean
	if p < #text then
		local byte2 = byte(text, p + 1)
		if byte2 == 32 or byte2 == 9 then
			return true
		end
	end
	return false
end

function Characters.isPunctuationCodePoint(p: number): boolean
	if isInRanges(UnicodePunctuation, p) then
		return true
	end
	return p == 36 or p == 43 or p == 60 or p == 61 or p == 62 or p == 94 or p == 96 or p == 124 or p == 126
end

function Characters.isWhitespaceCodePoint(key: number): boolean
	if key == 32 or key == 9 or key == 10 or key == 12 or key == 13 then
		return true
	end

	return UnicodeSpaceSeparators[key] == true
end

function Characters.skip(p: number, text: string, start: number, len: number): number
	for i = start, len - 1 do
		if byte(text, i + 1) ~= p then
			return i
		end
	end
	return len
end

function Characters.skipBackwards(p: number, text: string, start: number, limit: number): number
	for i = start, limit, -1 do
		if byte(text, i + 1) ~= p then
			return i
		end
	end
	return limit - 1
end

function Characters.skipSpaceTab(text: string, start: number, len: number): number
	for i = start, len - 1 do
		local byte2 = byte(text, i + 1)
		if byte2 ~= 32 and byte2 ~= 9 then
			return i
		end
	end
	return len
end

function Characters.skipSpaceTabBackwards(text: string, start: number, limit: number): number
	for i = start, limit, -1 do
		local byte2 = byte(text, i + 1)
		if byte2 ~= 32 and byte2 ~= 9 then
			return i
		end
	end
	return limit - 1
end

return Characters