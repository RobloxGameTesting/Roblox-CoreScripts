local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local HttpService = game:GetService("HttpService")

local FFlagDebugSquadLogsEnabled = require(parent.SharedFlags).FFlagDebugSquadLogsEnabled

return function(value)
	if FFlagDebugSquadLogsEnabled then
		return HttpService:JSONEncode(value)
	end

	return value
end