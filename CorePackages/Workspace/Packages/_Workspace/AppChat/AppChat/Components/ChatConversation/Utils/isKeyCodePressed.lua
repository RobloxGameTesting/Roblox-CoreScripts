local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ArgCheck = require(parent.ArgCheck)

return function(list, ...): boolean
	ArgCheck.isType(list, "table", "isKeyCodePressed.pressedKeys")

	local args = { ... }

	for _, item in ipairs(list) do
		for _, arg in ipairs(args) do
			if item.KeyCode == arg then
				return true
			end
		end
	end

	return false
end