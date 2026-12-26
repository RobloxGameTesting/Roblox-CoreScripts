local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Dictionary = require(parent.llama).Dictionary

local function getPlayersFromCommand(data, text: string?)
	if not text then
		return {}
	end
	assert(text, "will exist")

	text = string.lower(text)
	if text and string.sub(text, 1, 1) == "@" then
		local text2 = string.sub(text, 2)
		local key = data.byUsername[text2]
		if key then
			return { Dictionary.join(data.byUserId[key], { nameToDisplay = "@" .. data.byUserId[key].username }) }
		end
	end

	return Dictionary.map(data.byDisplayName[text] or {}, function(key)
		return Dictionary.join(data.byUserId[key], { nameToDisplay = data.byUserId[key].displayName })
	end)
end

return getPlayersFromCommand