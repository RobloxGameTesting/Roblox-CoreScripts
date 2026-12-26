local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

return function(p)
	local result = useSelector(function(p)
		return tonumber(p.LocalUserId)
	end)
	local participants = p and p.participants or {}
	local result2 = {}
	for _, participant in participants do
		local number = tonumber(participant)
		if number and number ~= result then
			table.insert(result2, number)
		end
	end

	return result2
end