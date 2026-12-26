local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ArgCheck = require(parent.ArgCheck)

return function(list, kind, flag: boolean?)
	ArgCheck.isType(list, "table", "addMessage.messages")
	ArgCheck.isType(kind, "string", "addMessage.value")

	if kind == "" then
		return list
	end

	table.insert(list, flag and { placeId = kind } or { content = kind })

	return list
end