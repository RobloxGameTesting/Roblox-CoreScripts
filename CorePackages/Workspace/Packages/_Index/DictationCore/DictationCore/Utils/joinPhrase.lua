local function isSpaceByte(byte: number?): boolean -- 3 equivalent calls inferred from this helper
	return byte == 32 or byte ~= nil and byte >= 9 and byte <= 13
end

local function isBlank(text: string): boolean -- 1 equivalent call inferred from this helper
	return string.find(text, "%S") == nil
end

local function trim(text: string) -- 1 equivalent call inferred from this helper
	if not isSpaceByte(string.byte(text, 1)) and not isSpaceByte(string.byte(text, -1)) then -- inferred equivalent call
		return text
	elseif isBlank(text) then -- inferred equivalent call
		return ""
	end
	return string.match(text, "^%s*(.*%S)") or ""
end

local function joinPhrase(text: string, text2: string)
	local trimmed = trim(text2) -- inferred equivalent call
	if trimmed == "" then
		return text
	end

	if text == "" or isSpaceByte(string.byte(text, -1)) then -- inferred equivalent call
		return text .. trimmed
	end
	return text .. " " .. trimmed
end

return joinPhrase