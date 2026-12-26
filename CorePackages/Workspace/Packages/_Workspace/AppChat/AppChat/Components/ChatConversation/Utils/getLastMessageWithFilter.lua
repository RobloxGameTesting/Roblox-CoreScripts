local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Cryo = require(parent.Cryo)

local function getLastMessageWithFilter(list, callback)
	if not list or #list == 0 then
		return nil
	end

	local key = Cryo.List.findWhere(list, callback)
	return key and list[key].messageId or nil
end

return getLastMessageWithFilter