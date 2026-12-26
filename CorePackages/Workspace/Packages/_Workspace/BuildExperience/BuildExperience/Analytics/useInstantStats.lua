local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local getGameInfoStore = DataHydration.Game.getGameInfoStore
local getVotesStore = DataHydration.Game.getVotesStore
local DataStatus = DataHydration.DataStatus

local function useInstantStats(p: number)
	local text = tostring(p)
	local fetchGameInfo = getGameInfoStore(false).getAndFetchGameInfo(text)
	local fetchVote = getVotesStore(false).getAndFetchVote(text)
	local signalState = SignalsReact.useSignalState(fetchGameInfo.data)
	local signalState2 = SignalsReact.useSignalState(fetchGameInfo.status)
	local signalState3 = SignalsReact.useSignalState(fetchVote.data)
	local signalState4 = SignalsReact.useSignalState(fetchVote.status)

	local isNotReady = signalState2 == DataStatus.NotReady
	local isNotReady2 = signalState4 == DataStatus.NotReady

	return {
		visits = if signalState ~= nil then signalState.totalVisits else nil,
		players = if signalState ~= nil then signalState.playerCount else nil,
		likes = if signalState3 ~= nil then signalState3.upVotes else nil,
		visitsLoading = isNotReady,
		playersLoading = isNotReady,
		likesLoading = isNotReady2,
	}
end

return useInstantStats