local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local React = require(parent.React)

local Traversal = CoreScriptsRoactCommon.Traversal
local default = require(Traversal.LocalTraversalHistory).default

local getGameInfoStore = DataHydration.Game.getGameInfoStore
local getVotesStore = DataHydration.Game.getVotesStore

local function getNMostRecentUniqueUniverseIds(nMostRecentUniqueUniverseIds, _: number?)
	local nMostRecentUniqueUniverseIds2 = {}

	local nMostRecentUniqueUniverseIdSet = {}
	for _, nMostRecentUniqueUniverseId in nMostRecentUniqueUniverseIds do
		if not nMostRecentUniqueUniverseIdSet[nMostRecentUniqueUniverseId] then
			nMostRecentUniqueUniverseIdSet[nMostRecentUniqueUniverseId] = true
			table.insert(nMostRecentUniqueUniverseIds2, nMostRecentUniqueUniverseId)
		end
	end
	return nMostRecentUniqueUniverseIds2
end

local function getHistoryInfo(data, data2) -- 1 equivalent call inferred from this helper
	return {
		name = data.name,
		placeId = tonumber(data.rootPlaceId),
		universeId = tonumber(data.universeId),
		rating = data2.rating,
	}
end

local function useHistoryItems(value: number?)
	local v = value or 2
	local computed = React.useMemo(function()
		local computed = Signals.createComputed(function(p)
			local historyInfos = {}

			local universeHistorySignal = default:getUniverseHistorySignal(v)
			local items = universeHistorySignal(p)
			local nMostRecentUniqueUniverseIds = getNMostRecentUniqueUniverseIds(items, v)
			local fetchGameInfos = getGameInfoStore(p).getAndFetchGameInfos(nMostRecentUniqueUniverseIds)
			local fetchVotes = getVotesStore(p).getAndFetchVotes(nMostRecentUniqueUniverseIds)
			for _, nMostRecentUniqueUniverseId in nMostRecentUniqueUniverseIds do
				local data
				if fetchGameInfos[nMostRecentUniqueUniverseId] and fetchGameInfos[nMostRecentUniqueUniverseId].data then
					data = fetchGameInfos[nMostRecentUniqueUniverseId].data(p)
				end

				local data2
				if fetchVotes[nMostRecentUniqueUniverseId] and fetchVotes[nMostRecentUniqueUniverseId].data then
					data2 = fetchVotes[nMostRecentUniqueUniverseId].data(p)
				end

				if data and data2 then
					local historyInfo = getHistoryInfo(data, data2) -- inferred equivalent call
					table.insert(historyInfos, historyInfo)
				end
			end
			return historyInfos
		end)
		return computed
	end, { v, getGameInfoStore, getVotesStore })

	local signalState = SignalsReact.useSignalState(computed)
	return signalState
end

return useHistoryItems