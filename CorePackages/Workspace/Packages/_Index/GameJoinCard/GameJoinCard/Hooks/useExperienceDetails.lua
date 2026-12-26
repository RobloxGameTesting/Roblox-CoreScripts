local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)
local GameGetPlayabilityStore = require(parent.DataHydration.GameGetPlayabilityStore)

local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed
local DataStatus = DataHydration.DataStatus

local computed = createComputed(function()
	return nil
end)

local function useExperienceDetails(kind: string?, flag: boolean?)
	local v = if kind ~= "" then kind else nil
	local fetchGameInfo = if v then GameGetGameInfoStore(false).getAndFetchGameInfo(v) else nil
	local fetchPlayability
	if v and flag == true then
		fetchPlayability = GameGetPlayabilityStore(false).getAndFetchPlayability(v)
	end

	local signalState = useSignalState(if fetchGameInfo then fetchGameInfo.data else computed)
	local signalState2 = useSignalState(if fetchGameInfo then fetchGameInfo.status else computed)
	local signalState3 = useSignalState(if fetchPlayability then fetchPlayability.data else computed)

	local signalState4 = if signalState and signalState.isUnavailable ~= true then signalState else nil
	return {
		name = if signalState4 then signalState4.name else nil,
		isLoading = signalState2 == DataStatus.NotReady,
		rootPlaceId = if signalState4 then signalState4.rootPlaceId else nil,
		playabilityStatus = if signalState3 then signalState3.playabilityStatus else nil,
	}
end

return useExperienceDetails