local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(channelName: string, isUserInitiated: boolean?)
	return {
		channelName = channelName,
		isUserInitiated = isUserInitiated,
	}
end)