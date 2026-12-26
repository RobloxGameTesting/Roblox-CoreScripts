local CommonMark = script:FindFirstAncestor("CommonMark")
local CaseFolding = require(CommonMark.internal.data.CaseFolding)
local Html5Entities = require(CommonMark.internal.util.Html5Entities)
local Utf8 = require(CommonMark.internal.port.Utf8)

local byte, find, gsub, sub = string.byte, string.find, string.gsub, string.sub

local Escaping = {}

Escaping.ESCAPABLE = "[!\"#$%%&'()*+,./:;<=>?@%[\\%]^_`{|}~%-]"

local pattern = "^\\" .. Escaping.ESCAPABLE

local function findPattern(text: string, pattern: string, p: number) -- 5 equivalent calls inferred from this helper
	local start = find(text, pattern, p + 1)
	return if start then start - 1 else -1
end

local function matchEntity(text: string, pattern: number)
	local v = pattern + 1
	local _, finish = find(text, "^#[Xx][0-9A-Fa-f]*;", v + 1)
	if finish ~= nil then
		local v2 = finish - v - 3
		return if v2 >= 1 and v2 <= 6 then finish else nil
	end
	local _, finish2 = find(text, "^#[0-9]*;", v + 1)
	if finish2 ~= nil then
		local v2 = finish2 - v - 2
		return if v2 >= 1 and v2 <= 7 then finish2 else nil
	end
	local _, finish3 = find(text, "^[A-Za-z][A-Za-z0-9]*;", v + 1)
	if finish3 ~= nil then
		local v2 = finish3 - v - 2
		return if v2 >= 1 and v2 <= 31 then finish3 else nil
	end
	return nil
end

local function findEntityOrEscapedChar(text: string, p: number)
	local pattern2 = findPattern(text, "[\\&]", p) -- inferred equivalent call
	while pattern2 ~= -1 do
		local v

		if byte(text, pattern2 + 1) == 92 then
			local _, finish = find(text, pattern, pattern2 + 1)
			v = finish
		else
			v = matchEntity(text, pattern2)
		end
		if v ~= nil then
			return pattern2, v
		end
		pattern2 = findPattern(text, "[\\&]", pattern2 + 1) -- inferred equivalent call
	end
	return -1, -1
end

local function encodedLength(codePointAt: number): number -- 2 equivalent calls inferred from this helper
	if codePointAt < 128 then
		return 1
	elseif codePointAt < 2048 then
		return 2
	elseif codePointAt < 65536 then
		return 3
	end
	return 4
end

local function findEscapeInUri(text: string, p: number)
	local pattern = findPattern(text, "[^:/?#@!$&'()*+,;=A-Za-z0-9%-._~]", p) -- inferred equivalent call
	if pattern == -1 then
		return -1, -1
	end
	if byte(text, pattern + 1) == 37 then
		local _, finish = find(text, "^[0-9A-Fa-f]?[0-9A-Fa-f]?", pattern + 2)
		return pattern, finish
	end
	return pattern, pattern + encodedLength(Utf8.codePointAt(text, pattern)) -- inferred equivalent call
end

local list = { "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D", "E", "F" }

local function fn(text)
	if byte(text, 1) == 92 then
		return (sub(text, 2, #text))
	end
	return Html5Entities.entityToString(text)
end

local function fn2(text)
	if byte(text, 1) == 37 then
		if #text == 3 then
			return text
		end

		return "%25" .. sub(text, 2, #text)
	end

	local texts = {}
	for i = 1, #text do
		local byte2 = byte(text, i)
		texts[i] = "%" .. list[byte2 // 16 + 1] .. list[byte2 % 16 + 1]
	end
	return table.concat(texts)
end

local replacement = {
	["&"] = "&amp;",
	["<"] = "&lt;",
	[">"] = "&gt;",
	['"'] = "&quot;",
}

function Escaping.escapeHtml(text: string)
	if find(text, '[&<>"]') == nil then
		return text
	end
	return (gsub(text, '[&<>"]', replacement))
end

local function replaceAll(callback, text: string, callback2): string
	local v, v2 = callback(text, 0)

	if v == -1 then
		return text
	end

	local list = {}
	local i = 0
	local v3 = 0
	repeat
		i += 1
		list[i] = sub(text, v3 + 1, v)
		i += 1
		list[i] = callback2((sub(text, v + 1, v2)))
		v3 = v2
		v, v2 = callback(text, v3)
	until v == -1

	if v3 ~= #text then
		i += 1
		list[i] = sub(text, v3 + 1, #text)
	end
	return table.concat(list)
end

function Escaping.unescapeString(text: string)
	if find(text, "[\\&]") ~= nil then
		return replaceAll(findEntityOrEscapedChar, text, fn)
	end
	return text
end

function Escaping.percentEncodeUrl(text: string)
	return replaceAll(findEscapeInUri, text, fn2)
end

local function trim(text: string): string
	local count = 0
	local count2 = #text
	while count < count2 and byte(text, count + 1) <= 32 do
		count += 1
	end
	while count < count2 and byte(text, count2 - 1 + 1) <= 32 do
		count2 -= 1
	end
	return (sub(text, count + 1, count2))
end

local function caseFold(text: string): string
	local pattern = findPattern(text, "[A-Z\128-\255]", 0) -- inferred equivalent call
	if pattern == -1 then
		return text
	end

	local list = {}
	local i = 0
	local v = 0
	while pattern ~= -1 do
		local codePointAt = Utf8.codePointAt(text, pattern)
		local encodedLength2 = encodedLength(codePointAt) -- inferred equivalent call
		local entry = CaseFolding[codePointAt]
		if entry ~= nil then
			i += 1
			list[i] = sub(text, v + 1, pattern)
			i += 1
			list[i] = entry
			v = pattern + encodedLength2
		end
		pattern = findPattern(text, "[A-Z\128-\255]", pattern + encodedLength2) -- inferred equivalent call
	end
	list[i + 1] = sub(text, v + 1, #text)
	return table.concat(list)
end

function Escaping.normalizeLabelContent(text: string)
	local text2 = trim(text)

	local text3 = caseFold(text2)

	return (gsub(text3, "[ \t\r\n]+", " "))
end

Escaping._findEntityOrEscapedChar = findEntityOrEscapedChar
Escaping._findEscapeInUri = findEscapeInUri

return Escaping