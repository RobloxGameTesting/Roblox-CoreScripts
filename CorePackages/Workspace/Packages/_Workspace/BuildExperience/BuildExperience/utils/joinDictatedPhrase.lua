local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local joinPhrase = require(parent.DictationCore.joinPhrase)

local set = {
	[46] = true,
	[33] = true,
	[63] = true,
	[65294] = true,
	[65281] = true,
	[65311] = true,
	[12290] = true,
	[65377] = true,
	[8230] = true,
	[10] = true,
	[13] = true,
}

local function codepointAt(p: string, result: number) -- 2 equivalent calls inferred from this helper
	local success, result2 = pcall(utf8.codepoint, p, result)
	return if success then result2 else nil
end

local function firstCodepoint(p: string) -- 1 equivalent call inferred from this helper
	return codepointAt(p, 1) -- inferred equivalent call
end

local function lastCodepoint(p: string) -- 3 equivalent calls inferred from this helper
	local success, result = pcall(utf8.offset, p, -1)
	if not success or result == nil then
		return nil
	end
	return codepointAt(p, result) -- inferred equivalent call
end

local function isUnspacedScript(p: number?): boolean
	if p == nil then
		return false
	end
	return p >= 12288 and p <= 12351
		or p >= 12352 and p <= 12543
		or p >= 12784 and p <= 12799
		or p >= 13312 and p <= 19903
		or p >= 19968 and p <= 40959
		or p >= 63744 and p <= 64255
		or p >= 65281 and p <= 65295
		or p >= 65306 and p <= 65312
		or p >= 65339 and p <= 65344
		or p >= 65371 and p <= 65439
		or p >= 131072 and p <= 195103
end

local set2 = {
	[34] = true,
	[39] = true,
	[41] = true,
	[93] = true,
	[187] = true,
	[8217] = true,
	[8221] = true,
	[12301] = true,
	[12303] = true,
	[65289] = true,
}

local function lastVisibleCodepoint(text: string) -- 1 equivalent call inferred from this helper
	return lastCodepoint(string.match(text, "^(.-)[ \t]*$") or text) -- inferred equivalent call
end

local function endsSentence(text: string)
	local text2 = string.match(text, "^(.-)[ \t]*$") or text
	while true do
		local lastCodepoint2 = lastCodepoint(text2) -- inferred equivalent call
		if lastCodepoint2 == nil then
			return false
		end
		if not set2[lastCodepoint2] then
			return set[lastCodepoint2] == true
		end
		text2 = string.sub(text2, 1, utf8.offset(text2, -1) - 1)
	end
end

local function lowerFirstLetter(joinedPhrase: string): string
	local text = string.match(joinedPhrase, "^%a+")
	if text == nil or text == "I" then
		return joinedPhrase
	end
	local char = string.sub(text, 1, 1)
	if char ~= string.upper(char) or char == string.lower(char) then
		return joinedPhrase
	end
	if string.find(text, "%u", 2) ~= nil then
		return joinedPhrase
	end
	local text2 = string.sub(joinedPhrase, #text + 1, #text + 2)
	if string.find(text2, "^%d") ~= nil or string.find(text2, "^%.%a") ~= nil then
		return joinedPhrase
	end
	return string.lower(char) .. string.sub(joinedPhrase, 2)
end

local patterns = { "。", "！", "？", "．", "｡", "…" }
local list = { "。", "．", "｡" }

local function dropClosingFullStop(text: string)
	local text2
	if string.sub(text, -1) == "." and string.sub(text, -2, -2) ~= "." then
		text2 = string.sub(text, 1, -2)
	else
		for _, item in list do
			if string.sub(text, -#item) == item then
				text2 = string.sub(text, 1, -#item - 1)
				break
			end
		end
	end

	if text2 == nil or string.find(text2, "%S") == nil then
		return text
	end
	if string.find(text2, "[%.!%?]%s+%S") ~= nil or string.find(text2, "[!%?][^%s]") ~= nil then
		return text
	end

	for _, pattern in patterns do
		if string.find(text2, pattern, 1, true) ~= nil then
			return text
		end
	end
	return text2
end

local function attach(text: string, p: string)
	local byte = string.byte(text, -1)
	local flag = byte == 32 or byte ~= nil and byte >= 9 and byte <= 13
	if not flag and isUnspacedScript(lastCodepoint(text)) and isUnspacedScript(firstCodepoint(p)) then -- inferred equivalent call
		return text .. p
	end
	return joinPhrase(text, p)
end

local function joinDictatedPhrase(text: string, p: string)
	if string.find(text, "%S") == nil then
		return joinPhrase(text, p)
	end
	local joinedPhrase = joinPhrase("", p)
	if joinedPhrase == "" then
		return text
	end

	if string.find(joinedPhrase, "^[%.!%?]+$") ~= nil or joinedPhrase == utf8.char(12290) then
		return if endsSentence(text) then text else string.gsub(text, "[ \t]+$", "") .. joinedPhrase
	end
	if endsSentence(text) then
		return attach(text, joinedPhrase)
	end

	local text2 = if isUnspacedScript(lastVisibleCodepoint(text)) then joinedPhrase else lowerFirstLetter(joinedPhrase) -- inferred equivalent call
	return attach(text, dropClosingFullStop(text2))
end

return joinDictatedPhrase