local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local DataHydration = require(parent.DataHydration)
local SignalsReact = require(parent.SignalsReact)

local function useExperienceDetails(p: string)
	local signalState = SignalsReact.useSignalState(DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfo(p).data)
	return signalState
end

return useExperienceDetails