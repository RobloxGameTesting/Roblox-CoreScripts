local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)

return function(p, p2)
	if p and p.participants then
		return Cryo.List.filter(p.participants, function(participant)
			return tostring(participant) ~= tostring(p2)
		end)
	end
	return {}
end