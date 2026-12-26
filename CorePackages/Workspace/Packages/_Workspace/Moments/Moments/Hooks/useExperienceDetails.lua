local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)

local FFlagMomentsServeEDPVideos = require(parent.SharedFlags).FFlagMomentsServeEDPVideos

local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed

local v = {
	name = nil,
	creatorName = nil,
	isCreatorVerified = false,
	rootPlaceId = nil,
}

local computed = createComputed(function()
	return nil
end)

return function(p: number?)
	local text = if p and p ~= 0 then tostring(p) else nil
	local v2 = if text then GameGetGameInfoStore(false).getAndFetchGameInfo(text).data else computed
	local signalState = useSignalState(v2)

	if signalState == nil then
		return v
	end

	local creator = signalState.creator
	return {
		name = signalState.name,
		creatorName = if creator then creator.name else nil,
		isCreatorVerified = if creator then creator.hasVerifiedBadge == true else false,
		rootPlaceId = if FFlagMomentsServeEDPVideos then tonumber(signalState.rootPlaceId) else nil,
	}
end