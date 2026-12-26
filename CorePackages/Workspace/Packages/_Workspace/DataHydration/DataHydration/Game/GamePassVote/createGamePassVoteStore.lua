local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DiscoveryUtils = require(parent.DiscoveryUtils)
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local Signals = require(parent.Signals)
local StatusCodes = require(parent.Http).StatusCodes

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local GamePassVoteDerivedFields = require(script.Parent.GamePassVoteDerivedFields)
local GamePassVoteStoreTypes = require(script.Parent.GamePassVoteStoreTypes)
local requestGamePassVote = require(script.Parent.requestGamePassVote)

local function countFor(userVote: boolean?, flag: boolean): number -- 4 equivalent calls inferred from this helper
	return if userVote == flag then 1 else 0
end

local function applyUserVote(data, userVote: boolean?)
	return {
		totalUpVotes = math.max(0, data.totalUpVotes - countFor(data.userVote, true) + countFor(userVote, true)), -- inferred equivalent call
		totalDownVotes = math.max(
			0,
			data.totalDownVotes - countFor(data.userVote, false) + countFor(userVote, false) -- inferred equivalent call
		),

		userVote = userVote,
	}
end

local function createGamePassVoteStore(p)
	local observeLocalPlayerUserId = p and p.observeLocalPlayerUserId or DataHydrationUtils.observeLocalPlayerUserId

	local dataCache = createDataCache(
		nil,
		nil,
		if FFlagDataHydrationAccountReset then { observeLocalUser = false } else nil
	)

	local valuesByKey = {}
	local sequencesByGamePassId = {}
	local gamePassIdSet = {}
	local dict = {}
	local dict2 = {}

	local count = 0

	local function nextSequence(key: string) -- 4 equivalent calls inferred from this helper
		local sequence = (valuesByKey[key] or 0) + 1
		valuesByKey[key] = sequence
		return sequence
	end

	local function confirm(key: string, p, sequence: number) -- 2 equivalent calls inferred from this helper
		if (dict2[key] or 0) < sequence then
			dict[key] = p
			dict2[key] = sequence
		end
	end

	local function showConfirmedUnlessPending(gamePassId: string) -- 1 equivalent call inferred from this helper
		local entry = dict[gamePassId]
		if entry and not gamePassIdSet[gamePassId] then
			dataCache.replaceItem(gamePassId, entry)
		end
	end

	local function updateGamePassVotes(items)
		local dict = {}
		for k, item in items do
			confirm(k, item, nextSequence(k)) -- inferred equivalent call
			if not gamePassIdSet[k] then
				dict[k] = item
			end
		end
		dataCache.replaceItems(dict)
	end

	local function markGamePassVoteUnavailable(key: string)
		dict[key] = nil
		dict2[key] = nextSequence(key) -- inferred equivalent call
		dataCache.replaceItem(key, nil)
	end

	local function updateUserVote(gamePassId: string, userVote: boolean?, flag: boolean?)
		local signal, fn = Signals.createSignal(nil)
		local sequence = nextSequence(gamePassId) -- inferred equivalent call
		local thisCount = count
		sequencesByGamePassId[gamePassId] = sequence
		gamePassIdSet[gamePassId] = true
		local function settle() -- 2 equivalent calls inferred from this helper
			if sequencesByGamePassId[gamePassId] == sequence then
				gamePassIdSet[gamePassId] = nil
			end
			showConfirmedUnlessPending(gamePassId) -- inferred equivalent call
		end

		local data = dataCache.getItem(gamePassId).data(false)
		if data and not flag then
			dataCache.replaceItem(gamePassId, applyUserVote(data, userVote))
		end

		requestGamePassVote(gamePassId, userVote):andThen(function(p)
			local flag = sequencesByGamePassId[gamePassId] == sequence
			confirm(gamePassId, { -- inferred equivalent call
				totalUpVotes = p.upVotes,
				totalDownVotes = p.downVotes,
				userVote = userVote,
			}, if flag then nextSequence(gamePassId) else sequence) -- inferred equivalent call

			settle() -- inferred equivalent call
			fn({ type = "success" })
		end, function(data)
			local flag = sequencesByGamePassId[gamePassId] == sequence
			local refused = type(data) == "table" and data.refused == true
			local statusCode = if type(data) == "table" then data.StatusCode else nil
			local reasonForNotVoteable
			if statusCode == StatusCodes.TOO_MANY_REQUESTS then
				reasonForNotVoteable = "FloodCheckThresholdMet"
			elseif type(data) == "table" then
				reasonForNotVoteable = data.reasonForNotVoteable
			end

			if not refused then
				logResponseError("voting-api/vote/game-pass", { StatusCode = statusCode })
				DiscoveryEventErrorLogger.reportError("GamePassVoteStore", "Failed to update game pass vote", {
					gamePassId = gamePassId,
					statusCode = statusCode,
				})
			end
			settle() -- inferred equivalent call

			if thisCount ~= count then
				fn({ type = "superseded" })
			elseif refused or flag then
				fn({ type = "error", reasonForNotVoteable = reasonForNotVoteable })
			else
				fn({ type = "superseded" })
			end
		end)

		return signal
	end

	local function clear()
		count += 1
		for k, value in valuesByKey do
			valuesByKey[k] = value + 1
			dict2[k] = value + 1
		end
		table.clear(dict)
		table.clear(sequencesByGamePassId)
		table.clear(gamePassIdSet)
		dataCache.clear()
	end

	local fn = observeLocalPlayerUserId(clear)

	local function dispose()
		fn()
		dataCache.dispose()
	end

	return {
		getGamePassVote = function(p: string)
			return (dataCache.getItem(p))
		end,
		updateGamePassVotes = updateGamePassVotes,
		markGamePassVoteUnavailable = markGamePassVoteUnavailable,
		updateUserVote = updateUserVote,
		calculateDerivedField = GamePassVoteDerivedFields.calculateDerivedField,

		clear = clear,
		dispose = dispose,
	}
end

return createGamePassVoteStore