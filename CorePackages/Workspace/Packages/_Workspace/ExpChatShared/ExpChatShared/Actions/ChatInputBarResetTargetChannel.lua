local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(isGlobalTabActive: boolean?)
	return { isGlobalTabActive = isGlobalTabActive }
end)