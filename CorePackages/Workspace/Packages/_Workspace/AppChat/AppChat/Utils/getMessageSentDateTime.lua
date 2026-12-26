local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local parseIsoDateUnixMillis = require(AppChat.Utils.parseIsoDateUnixMillis)

local function parseIsoDate(value: string?): DateTime? -- 2 equivalent calls inferred from this helper
	if type(value) ~= "string" then
		return nil
	end
	local isoDateUnixMillis = parseIsoDateUnixMillis(value)
	return if isoDateUnixMillis ~= nil then DateTime.fromUnixTimestampMillis(isoDateUnixMillis) else nil
end

local function getMessageSentDateTime(data)
	local sent = data.sent
	if sent ~= nil then
		if type(sent) == "string" then
			return parseIsoDate(sent) -- inferred equivalent call
		end
		return sent
	end

	return parseIsoDate(data.created_at or data.createdAt) -- inferred equivalent call
end

return getMessageSentDateTime