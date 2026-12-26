local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local LocalizationService = game:GetService("LocalizationService")

local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)
local FFlagBuildExperienceUnreadService = require(parent.SharedFlags).FFlagBuildExperienceUnreadService
local SignalsUtils = require(parent.SignalsUtils)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local getUnreadStore = require(DataHydration.CreatorAgentChat.getUnreadStore)
local requestBuildContentRating = require(DataHydration.CreatorAgentChat.BuildContentRating.requestBuildContentRating)

local function createBuildContentRatingStore(data)
	local network = if data ~= nil then data.network else nil
	local unreadStore = if data ~= nil then data.unreadStore else nil
	local dataCache = createDataCache()

	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal({})

	local sessionScopedSignal2, fn2 = SignalsUtils.createSessionScopedSignal(nil)

	local sessionScopedSignal3, fn3 = SignalsUtils.createSessionScopedSignal({})
	local tracks = {}

	local count = 0
	(data and data.observeLocalPlayerUserId or DataHydrationUtils.observeLocalPlayerUserId)(function()
		count += 1
	end)

	local set = {}

	local function isRatingListedAsUnread(p, universeId: number): boolean
		local data = p.getCategory("game").data(false)
		if data == nil then
			return false
		end
		local universeId2 = tostring(universeId)
		for _, entry in data.entries do
			if
				entry.universeId == universeId2
				and entry.reasons ~= nil
				and table.find(entry.reasons, "content_rating") ~= nil
			then
				return true
			end
		end
		return false
	end

	local function observe(p, callback)
		local flag = false
		local effect

		local function fn()
			flag = true
			set[fn] = nil
			if effect ~= nil then
				effect()
			end
			p.dispose()
		end
		local function settle(state) -- 2 equivalent calls inferred from this helper
			if flag or state.status == "pending" then
				return
			end
			fn()
			callback(state)
		end
		local state = p.state(false)
		if state.status ~= "pending" then
			settle(state) -- inferred equivalent call
			return fn
		end
		set[fn] = true
		effect = Signals.createEffect(function(p2)
			settle(p.state(p2)) -- inferred equivalent call
		end)
		return fn
	end

	local function getTrack(key: number)
		local track = tracks[key]
		if track == nil then
			track = {
				issuedSeq = 0,
				appliedSeq = 0,
				watchers = 0,
				chatObservers = 0,
				pollThread = nil,
				capThread = nil,
				isPollCapped = false,
				isExpecting = false,
				staleRunId = nil,
				rejectedRunId = nil,
				isApplyPending = false,
				isAppliedUnconsumed = false,
				pollGeneration = 0,
				watchRequests = {},
				hasReadUnreadWithoutList = false,
			}
			tracks[key] = track
		end
		return track
	end

	local function setAccepting(universeId: number, accepting: boolean) -- 2 equivalent calls inferred from this helper
		local clone = table.clone(sessionScopedSignal(false))
		if accepting then
			clone[universeId] = true
		else
			clone[universeId] = nil
		end
		fn(clone)
	end

	local function getLatestRating(p: number) -- 3 equivalent calls inferred from this helper
		return dataCache.getItem(tostring(p)).data(false)
	end

	local function requestRating(universeId: number, markViewed: boolean, callback)
		local track = getTrack(universeId)
		track.issuedSeq += 1
		local issuedSeq = track.issuedSeq
		local thisCount = count
		local text = tostring(universeId)
		local get = requestBuildContentRating.requestGet({
			universeId = universeId,
			localeCode = LocalizationService.RobloxLocaleId,
			markViewed = markViewed,
			network = network,
		})

		local v = FFlagBuildExperienceUnreadService and markViewed
		local flag = false
		local fn = observe(get, function(data)
			local isRating = data.status == "succeeded" and data.result ~= nil and data.result.state == "rating"
			if v and not isRating then
				local v2 = unreadStore or getUnreadStore(false)

				local flag2 = v2.getCategory("game").data(false) == nil and not track.hasReadUnreadWithoutList
				if flag2 then
					track.hasReadUnreadWithoutList = true
				end
				if flag2 or isRatingListedAsUnread(v2, universeId) then
					v2.refreshCategory("game", "Rating")
					v2.refreshSummary("Rating")
				end
			end
			if flag then
				if not isRating and getTrack(universeId).watchers == 0 then
					requestRating(universeId, false, nil)
				end
				return
			end
			if thisCount == count and issuedSeq >= track.appliedSeq then
				if data.status == "succeeded" and data.result ~= nil then
					track.appliedSeq = issuedSeq

					if track.isApplyPending and data.result.state == "applied" then
						track.isApplyPending = false
						track.isAppliedUnconsumed = true
					end
					dataCache.replaceItem(text, data.result)
				else
					dataCache.markItemsAsFailed({ text })
				end
			end
			if callback ~= nil then
				local statusCode = if data.response ~= nil then data.response.statusCode else nil
				local flag2 = data.status ~= "succeeded"
					and statusCode ~= nil
					and statusCode >= 400
					and statusCode < 500
					and statusCode ~= 408
					and statusCode ~= 429
				callback(getLatestRating(universeId), flag2) -- inferred equivalent call
			end
		end)
		if not v then
			return fn
		end

		return function()
			flag = true
		end
	end

	local function cancelPollTimers(track) -- 4 equivalent calls inferred from this helper
		if track.pollThread ~= nil then
			task.cancel(track.pollThread)
			track.pollThread = nil
		end
		if track.capThread ~= nil then
			task.cancel(track.capThread)
			track.capThread = nil
		end
	end

	local function stopPolling(track) -- 2 equivalent calls inferred from this helper
		cancelPollTimers(track) -- inferred equivalent call
		track.pollGeneration += 1
		for k in track.watchRequests do
			k()
		end
		table.clear(track.watchRequests)
	end

	local fn4

	local function isAwaitingNewRun(track, data): boolean -- 2 equivalent calls inferred from this helper
		if not track.isExpecting then
			return false
		end
		if data.state == "none" then
			return true
		end
		return data.runId ~= nil and data.runId == track.staleRunId
	end

	local function isObserved(track): boolean -- 4 equivalent calls inferred from this helper
		return track.watchers > 0 or track.chatObservers > 0
	end

	local function scheduleNextPoll(universeId: number, data)
		local track = getTrack(universeId)
		if data ~= nil and not isAwaitingNewRun(track, data) then -- inferred equivalent call
			track.isExpecting = false
		end

		local flag = track.watchers > 0
		local isRejectedRun = data ~= nil
			and data.state == "ready"
			and data.runId ~= nil
			and data.runId == track.rejectedRunId
		if data ~= nil and not isRejectedRun then
			track.rejectedRunId = nil
		end

		local v = data == nil
			or data.state == "rating"
			or data.state == "applying"
			or flag and data.state == "ready" and not data.viewed
			or isAwaitingNewRun(track, data) -- inferred equivalent call
			or flag and isRejectedRun
		if not isObserved(track) or track.isPollCapped or not v then -- inferred equivalent call
			cancelPollTimers(track) -- inferred equivalent call
		else
			track.pollThread = task.delay(5, function()
				track.pollThread = nil
				fn4(universeId)
			end)
		end
	end

	fn4 = function(universeId: number)
		local track = getTrack(universeId)
		local pollGeneration = track.pollGeneration
		local rating
		local flag = false
		rating = requestRating(universeId, track.watchers > 0, function(data, flag2)
			flag = true
			if rating ~= nil then
				track.watchRequests[rating] = nil
			end
			if pollGeneration ~= track.pollGeneration then
				return
			end
			if flag2 then
				cancelPollTimers(track) -- inferred equivalent call
			else
				scheduleNextPoll(universeId, data)
			end
		end)
		if not flag and rating ~= nil then
			track.watchRequests[rating] = true
		end
	end

	local function startPolling(universeId: number, data)
		local track = getTrack(universeId)
		if not isObserved(track) then -- inferred equivalent call
			return
		end
		cancelPollTimers(track) -- inferred equivalent call
		track.pollGeneration += 1
		track.isPollCapped = false
		track.capThread = task.delay(180, function()
			track.capThread = nil
			track.isPollCapped = true
			track.isExpecting = false
			track.rejectedRunId = nil
			if track.pollThread ~= nil then
				task.cancel(track.pollThread)
				track.pollThread = nil
			end
		end)
		if data ~= nil then
			scheduleNextPoll(universeId, data)
		else
			fn4(universeId)
		end
	end

	local function watch(universeId: number)
		local track = getTrack(universeId)
		track.watchers += 1
		if track.watchers == 1 then
			startPolling(universeId, nil)
		end
		local done = false
		return function()
			if done then
				return
			end
			done = true
			track.watchers -= 1
			if track.watchers > 0 then
				return
			end
			stopPolling(track) -- inferred equivalent call
			local result = sessionScopedSignal2(false)
			if result ~= nil and result.universeId == universeId then
				fn2(nil)
			end
		end
	end

	local function observeInChat(p: number)
		local track = getTrack(p)
		track.chatObservers += 1
		local done = false
		return function()
			if done then
				return
			end
			done = true
			track.chatObservers -= 1
			if isObserved(track) then -- inferred equivalent call
				return
			end
			stopPolling(track) -- inferred equivalent call
		end
	end

	local function refresh(universeId: number, callback)
		return requestRating(universeId, false, function(p, flag)
			local track = getTrack(universeId)

			if
				(p ~= nil or track.isExpecting)
				and not flag
				and isObserved(track) -- inferred equivalent call
				and track.pollThread == nil
				and next(track.watchRequests) == nil
			then
				local flag2 = track.watchers > 0 and p ~= nil and p.state == "ready" and not p.viewed
				startPolling(universeId, if flag2 then nil else p)
			end
			if callback ~= nil then
				callback()
			end
		end)
	end

	local function expectRating(p: number)
		local track = getTrack(p)
		local latestRating = getLatestRating(p) -- inferred equivalent call
		track.isExpecting = true
		track.staleRunId = if latestRating ~= nil then latestRating.runId else nil

		startPolling(p, nil)
	end

	local function accept(universeId: number, callback)
		local latestRating = getLatestRating(universeId) -- inferred equivalent call
		if sessionScopedSignal(false)[universeId] or latestRating == nil or latestRating.state ~= "ready" then
			return
		end
		setAccepting(universeId, true) -- inferred equivalent call
		getTrack(universeId).isExpecting = false

		local function settle(outcome: string, statusCode: number?, data) -- 6 equivalent calls inferred from this helper
			setAccepting(universeId, false) -- inferred equivalent call

			if outcome ~= "accepted" and getTrack(universeId).watchers > 0 then
				fn2({ universeId = universeId, outcome = outcome })
			end
			if callback ~= nil then
				callback(outcome, statusCode)
			end
			if data ~= nil then
				startPolling(universeId, data)
			end
		end

		local thisCount = count
		local apply = requestBuildContentRating.requestApply({
			universeId = universeId,
			runId = latestRating.runId,
			network = network,
		})
		observe(apply, function(p)
			if thisCount ~= count then
				return
			end
			if p.status == "succeeded" then
				local v = {
					state = "applying",
					runId = latestRating.runId,
					displayName = latestRating.displayName,
					viewed = true,
				}

				local track = getTrack(universeId)
				track.issuedSeq += 1
				track.appliedSeq = track.issuedSeq
				track.isApplyPending = true
				dataCache.replaceItem(tostring(universeId), v)
				settle("accepted", nil, v) -- inferred equivalent call
			else
				local statusCode = if p.response ~= nil then p.response.statusCode else nil
				if statusCode == 504 or statusCode == nil then
					local function reconcile(n: number) -- 1 equivalent call inferred from this helper
						requestRating(universeId, getTrack(universeId).watchers > 0, function(p)
							if thisCount ~= count then
								return
							end
							local isReady = dataCache.getItem(tostring(universeId)).status(false) == DataHydrationTypes.DataStatus.Ready
							if isReady and p ~= nil and (p.state == "applying" or p.state == "applied") then
								settle("accepted", statusCode, p) -- inferred equivalent call
							elseif not isReady and n < 3 then
								task.delay(5, function()
									if thisCount ~= count then
										return
									end
									reconcile(n + 1)
								end)
							else
								if isReady then
									getTrack(universeId).isApplyPending = false
								end
								settle("error", statusCode) -- inferred equivalent call
							end
						end)
					end

					getTrack(universeId).isApplyPending = true
					reconcile(1) -- inferred equivalent call
				elseif statusCode == 409 then
					getTrack(universeId).rejectedRunId = latestRating.runId
					settle("stale", statusCode) -- inferred equivalent call
					startPolling(universeId, nil)
				elseif statusCode == 403 then
					local clone = table.clone(sessionScopedSignal3(false))
					clone[universeId] = true
					fn3(clone)
					settle("forbidden", statusCode) -- inferred equivalent call
				else
					settle("error", statusCode) -- inferred equivalent call
				end
			end
		end)
	end

	return {
		getRating = function(p: number)
			return (dataCache.getItem(tostring(p)))
		end,
		getIsAccepting = sessionScopedSignal,
		getAcceptFailure = sessionScopedSignal2,
		clearAcceptFailure = function()
			fn2(nil)
		end,
		getIsForbidden = sessionScopedSignal3,
		refresh = refresh,
		expectRating = expectRating,
		takeAppliedAfterAccept = function(p: number)
			local track = getTrack(p)
			local isAppliedUnconsumed = track.isAppliedUnconsumed
			track.isAppliedUnconsumed = false
			return isAppliedUnconsumed
		end,
		watch = watch,
		observeInChat = observeInChat,
		accept = accept,
	}
end

return createBuildContentRatingStore