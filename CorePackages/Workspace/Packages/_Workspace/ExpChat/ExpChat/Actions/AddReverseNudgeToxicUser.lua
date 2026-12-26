local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(toxicUserId, reverseNudgeType: string)
	return {
		toxicUserId = tostring(toxicUserId),
		reverseNudgeType = reverseNudgeType,
	}
end)