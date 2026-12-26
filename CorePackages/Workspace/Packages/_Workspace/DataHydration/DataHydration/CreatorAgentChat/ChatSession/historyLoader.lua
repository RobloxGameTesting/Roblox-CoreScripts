local types = require(script.Parent.Parent.types)
local sessionHistoryMerge = require(script.Parent.Parent.sessionHistoryMerge)

local constants = require(script.Parent.constants)
local historyPageUtils = require(script.Parent.historyPageUtils)
local sessionDeps = require(script.Parent.sessionDeps)

local function createHistoryLoader(data, callback)
	local count = 0
	local lastCasSessionId
	local currentState

	local function isRefreshGenerationStale(p: number): boolean -- 1 equivalent call inferred from this helper
		return p ~= data.getRefreshGeneration()
	end

	local function clearHistoryLoadInFlightIfOwned(casSessionId: string) -- 5 equivalent calls inferred from this helper
		if lastCasSessionId == casSessionId then
			data.setHistoryLoadInFlight(false)
			lastCasSessionId = nil
		end
	end

	local function tryAcquireHistoryLoad(casSessionId: string): boolean -- 2 equivalent calls inferred from this helper
		if data.getHistoryLoadInFlight() then
			if lastCasSessionId == casSessionId then
				return false
			end
			data.setHistoryLoadInFlight(false)
			lastCasSessionId = nil
		end
		lastCasSessionId = casSessionId
		data.setHistoryLoadInFlight(true)
		return true
	end

	local function loadHistoryPage(p: string, historyPageToken: string?, callback2)
		local result

		if callback ~= nil then
			result = callback(p, historyPageToken, callback2, math.huge)
		else
			local sessionLoad = data.deps.sessionLoad(p, { historyPageToken = historyPageToken })
			result = historyPageUtils.awaitRequestStateCancelled(sessionLoad.state, callback2)
		end
		if callback2() or result.status ~= "succeeded" then
			return false, {}, nil
		end
		if historyPageToken == nil and callback == nil then
			data.onInitialSessionLoad(p, result.result)
		end

		return
			true,
			historyPageUtils.getSessionLoadHistory(result.result),
			historyPageUtils.getNextHistoryPageToken(result.result)
	end

	local function isSessionLoadStale(p: string, p2: number, callback) -- 6 equivalent calls inferred from this helper
		return callback() or data.getCasSessionId() ~= p or isRefreshGenerationStale(p2) -- inferred equivalent call
	end

	local function isPrefetchStale(p: string, p2: number, p3: number, callback) -- 2 equivalent calls inferred from this helper
		return isSessionLoadStale(p, p3, callback) or p2 ~= count -- inferred equivalent call
	end

	local function commitRefreshedHistory(
		casSessionId: string,
		refreshGeneration: number,
		p,
		nextHistoryPageToken: string?,
		callback
	): boolean
		if isSessionLoadStale(casSessionId, refreshGeneration, callback) then -- inferred equivalent call
			return false
		end

		local loadedBySequenceId = {}
		local overlayBySequenceId = {}
		sessionHistoryMerge.mergeHistoryIntoMap(loadedBySequenceId, p, overlayBySequenceId)

		for k, v in data.getOverlayBySequenceId() do
			if loadedBySequenceId[k] == nil then
				overlayBySequenceId[k] = v
			end
		end
		data.setLoadedBySequenceId(loadedBySequenceId)
		data.setOverlayBySequenceId(overlayBySequenceId)
		data.setNextHistoryPageToken(nextHistoryPageToken)
		data.noteHistorySequenceIds(p)
		data.notifyMergedHistoryChanged()
		data.markHistoryLoaded()
		return true
	end

	local function prefetchOlderHistoryPagesInBackground(
		casSessionId: string,
		p: string?,
		callback,
		count: number,
		refreshGeneration: number
	) -- 2 equivalent calls inferred from this helper
		task.spawn(function()
			local v = p
			local prefetchHistoryPagesOnRefresh = constants.getPrefetchHistoryPagesOnRefresh()
			while prefetchHistoryPagesOnRefresh > 0 and v ~= nil do
				if isPrefetchStale(casSessionId, count, refreshGeneration, callback) then -- inferred equivalent call
					return
				end
				local historyPage, v2, v3 = loadHistoryPage(casSessionId, v, callback)
				if not historyPage or isPrefetchStale(casSessionId, count, refreshGeneration, callback) then -- inferred equivalent call
					return
				end
				data.mergeHistoryPage(v2, v3)
				v = v3
				prefetchHistoryPagesOnRefresh -= 1
			end
		end)
	end

	local function beginPrefetchGeneration() -- 2 equivalent calls inferred from this helper
		count += 1
		return count
	end

	local fn
	local function refreshSession(callback, flag: boolean?): boolean
		local casSessionId = data.getCasSessionId()
		if casSessionId == nil or casSessionId == "" then
			return false
		end
		local refreshGeneration = data.getRefreshGeneration()
		if not tryAcquireHistoryLoad(casSessionId) then -- inferred equivalent call
			return false
		end

		local mergedHistory = data.buildMergedHistory()
		local sequenceIds = historyPageUtils.collectSequenceIds(mergedHistory)
		local flag2 = #mergedHistory > 0
		local flag3 = not flag2
		local v = {}
		local v2 = {}
		local v3
		local count = 0

		repeat
			count += 1
			local historyPage, v4, v5 = loadHistoryPage(casSessionId, v3, callback)
			if not historyPage or isSessionLoadStale(casSessionId, refreshGeneration, callback) then -- inferred equivalent call
				clearHistoryLoadInFlightIfOwned(casSessionId) -- inferred equivalent call
				return false
			end

			if flag2 and historyPageUtils.historyOverlapsSequenceIds(v4, sequenceIds) then
				flag3 = true
			end
			historyPageUtils.appendUniqueHistoryBySequenceId(v, v4, v2)
			v3 = v5
		until not flag2 or flag3 or v3 == nil or count >= constants.getMaxReconciliationHistoryPages()

		if flag2 and flag3 then
			local result = historyPageUtils.appendUniqueHistoryBySequenceId(v, mergedHistory, v2)
			if result > 0 then
				v3 = data.getNextHistoryPageToken()
			end
		elseif flag2 then
			historyPageUtils.appendUniqueHistoryBySequenceId(v, mergedHistory, v2)
		end

		if not commitRefreshedHistory(casSessionId, refreshGeneration, v, v3, callback) then
			clearHistoryLoadInFlightIfOwned(casSessionId) -- inferred equivalent call
			return false
		end
		clearHistoryLoadInFlightIfOwned(casSessionId) -- inferred equivalent call

		if not flag2 and v3 ~= nil then
			if flag then
				fn(constants.getPrefetchHistoryPagesOnRefresh(), callback, nil)
			else
				local count2 = beginPrefetchGeneration() -- inferred equivalent call
				task.defer(function()
					prefetchOlderHistoryPagesInBackground(casSessionId, v3, callback, count2, refreshGeneration) -- inferred equivalent call
				end)
			end
		end

		return true
	end

	local function loadOlderHistoryPage(callback)
		local casSessionId = data.getCasSessionId()
		local nextHistoryPageToken = data.getNextHistoryPageToken()
		if casSessionId == nil or nextHistoryPageToken == nil then
			return false, nil, nil, nil
		end
		local refreshGeneration = data.getRefreshGeneration()
		if not tryAcquireHistoryLoad(casSessionId) then -- inferred equivalent call
			return false, nil, nil, nil
		end

		local historyPage, v, v2 = loadHistoryPage(casSessionId, nextHistoryPageToken, callback)
		if not historyPage or isSessionLoadStale(casSessionId, refreshGeneration, callback) then -- inferred equivalent call
			clearHistoryLoadInFlightIfOwned(casSessionId) -- inferred equivalent call
			return false, nil, nil, nil
		end

		data.mergeHistoryPage(v, v2)
		clearHistoryLoadInFlightIfOwned(casSessionId) -- inferred equivalent call
		if isSessionLoadStale(casSessionId, refreshGeneration, callback) then -- inferred equivalent call
			return false, nil, nil, nil
		end

		return true, casSessionId, refreshGeneration, v2
	end

	fn = function(minimumPagesRemaining: number, isCancelled, shouldContinue)
		local casSessionId = data.getCasSessionId()
		if casSessionId == nil or data.getNextHistoryPageToken() == nil then
			return
		end
		local refreshGeneration = data.getRefreshGeneration()
		local currentState2 = currentState
		if
			currentState2 ~= nil
			and currentState2.sessionId == casSessionId
			and currentState2.refreshGeneration == refreshGeneration
		then
			currentState2.minimumPagesRemaining = math.max(currentState2.minimumPagesRemaining, minimumPagesRemaining)
			currentState2.isCancelled = isCancelled
			if shouldContinue ~= nil then
				currentState2.shouldContinue = shouldContinue
			end
			return
		end

		local state = {
			sessionId = casSessionId,
			refreshGeneration = refreshGeneration,
			minimumPagesRemaining = minimumPagesRemaining,
			isCancelled = isCancelled,
			shouldContinue = shouldContinue,
		}
		currentState = state
		task.defer(function()
			local success, result = xpcall(function()
				while
					not isSessionLoadStale(state.sessionId, state.refreshGeneration, state.isCancelled) -- inferred equivalent call
					and data.getNextHistoryPageToken() ~= nil
					and (state.minimumPagesRemaining > 0 or state.shouldContinue ~= nil and state.shouldContinue())
					and loadOlderHistoryPage(function()
						return state.isCancelled() or currentState ~= state
					end)
				do
					if state.minimumPagesRemaining > 0 then
						state.minimumPagesRemaining -= 1
					end
					task.wait()
				end
			end, debug.traceback)
			if currentState == state then
				currentState = nil
			end
			if not success then
				error(result)
			end
		end)
	end

	local function requestOlderHistoryWhile(isCancelled, shouldContinue)
		fn(0, isCancelled, shouldContinue)
	end

	local function loadOlderHistory(callback)
		local olderHistoryPage, casSessionId, refreshGeneration, v = loadOlderHistoryPage(callback)
		if olderHistoryPage and casSessionId ~= nil and refreshGeneration ~= nil and v ~= nil then
			local count = beginPrefetchGeneration() -- inferred equivalent call
			task.defer(function()
				prefetchOlderHistoryPagesInBackground(casSessionId, v, callback, count, refreshGeneration) -- inferred equivalent call
			end)
		end
		return olderHistoryPage
	end

	return {
		refreshSession = refreshSession,
		loadOlderHistory = loadOlderHistory,
		requestOlderHistoryWhile = requestOlderHistoryWhile,
	}
end

return { createHistoryLoader = createHistoryLoader }