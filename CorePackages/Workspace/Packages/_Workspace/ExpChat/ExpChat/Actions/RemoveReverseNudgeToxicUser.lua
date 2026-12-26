local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(toxicUserId)
	return { toxicUserId = tostring(toxicUserId) }
end)