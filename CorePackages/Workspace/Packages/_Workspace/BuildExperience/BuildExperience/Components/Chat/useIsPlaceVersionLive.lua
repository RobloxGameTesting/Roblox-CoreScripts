local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local function useIsPlaceVersionLive(p: number?, p2: number?): boolean
	local placeVersionHistoryStore = PlaceVersionHistory.getPlaceVersionHistoryStore()
	local v = if p2 ~= nil then p else nil
	local result = React.useMemo(function()
		if v == nil then
			local signal = Signals.createSignal(nil)
			return signal
		end
		return placeVersionHistoryStore.getLiveVersion(v).data
	end, { v, placeVersionHistoryStore })
	local signalState = SignalsReact.useSignalState(result)

	React.useEffect(function()
		if v ~= nil then
			placeVersionHistoryStore.fetchLiveVersion(v)
		end
	end, { v, placeVersionHistoryStore })

	local placeVersion = if signalState ~= nil then signalState.placeVersion else nil
	return p2 ~= nil and placeVersion ~= nil and tonumber(placeVersion.version) == p2
end

return useIsPlaceVersionLive