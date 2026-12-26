local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local getUniverseId = require(InExperienceSideSheet.Utils.getUniverseId)

local function useExperienceDetails()
	local universeId = getUniverseId()

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if universeId then
				local fetchGameInfo = DataHydration.Game.getGameInfoStore(p).getAndFetchGameInfo(universeId)

				return {
					data = fetchGameInfo.data(p),
					isLoading = fetchGameInfo.status(p) == DataHydration.DataStatus.NotReady,
				}
			end
			return { data = nil, isLoading = false }
		end)
	end, { universeId })

	local signalState = SignalsReact.useSignalState(computed)
	local data = signalState.data
	local name = if data then data.name else nil
	local creator = if data then data.creator else nil

	return name, creator, signalState.isLoading
end

return useExperienceDetails