local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local function expressionKey(data)
	if data.kind == "preset" then
		return "preset:" .. data.presetId
	elseif data.kind == "emoji" then
		return "emoji:" .. data.emojiId
	elseif data.kind == "asset" then
		return "asset:" .. data.assetId
	end
	return "plain-text"
end

return { expressionKey = expressionKey }