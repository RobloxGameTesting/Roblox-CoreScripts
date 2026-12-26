local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpClient = require(parent.HttpClient)
local MomentsCommon = require(parent.MomentsCommon)
local EventNames = MomentsCommon.Analytics.EventNames
local createCommentsAnalyticsSession = require(Moments.Components.Comments.createCommentsAnalyticsSession)
local createCommentsRecommendationSession = require(Moments.Components.Comments.createCommentsRecommendationSession)
local getCommentsFailureReason = require(Moments.Analytics.getCommentsFailureReason)

local MomentsComments = require(parent.DataHydration.MomentsComments)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local createCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore.createCommentCollectionStore)

local createCommentSessionFiltersStore = require(Moments.Components.Comments.GetCommentSessionFiltersStore.createCommentSessionFiltersStore)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentActionsRealtime = require(Moments.Flags.FFlagMomentsCommentActionsRealtime)
local FFlagMomentsCommentsCountAnalytics = require(Moments.Flags.FFlagMomentsCommentsCountAnalytics)
local FFlagMomentsCommentsListCountRefresh = SharedFlags.FFlagMomentsCommentsListCountRefresh
local FFlagMomentsCommentDeepLinks = SharedFlags.FFlagMomentsCommentDeepLinks
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)

local MomentsResolveEmoteId =
	if FFlagMomentsCommentLevelEvents then require(parent.DataHydration.MomentsResolveEmoteId) else nil

local CommentCollectionTypes = require(Moments.Components.Comments.GetCommentCollectionStore.CommentCollectionTypes)
local createCommentReactionsStore = require(Moments.Stores.GetCommentReactionsStore.createCommentReactionsStore)

local LoadStatus = CommentCollectionTypes.LoadStatus

local list = { 250, 500 }

local set = {
	AuthenticationRequired = true,
	CommentsEndpointDisabled = true,
	ViewerNotEligibleToReact = true,
}

local set2 = {
	CommentsDisabledByCreator = true,
	MomentUnavailable = true,
	ViewerNotEligibleToRead = true,
}

local set3 = {
	CommentsDisabledByCreator = true,
	MomentNotFound = true,
	MomentNotVisible = true,
	ViewerNotEligibleToRead = true,
	ViewerNotEligibleToWrite = true,
}

local dict = {
	Jan = 1,
	Feb = 2,
	Mar = 3,
	Apr = 4,
	May = 5,
	Jun = 6,
	Jul = 7,
	Aug = 8,
	Sep = 9,
	Oct = 10,
	Nov = 11,
	Dec = 12,
}

local function cursorKey(cursor: string?): string -- 5 equivalent calls inferred from this helper
	return cursor or "<initial>"
end

local function defaultSchedule(p: number, callback)
	local thread = task.delay(p / 1000, callback)
	return function()
		pcall(task.cancel, thread)
	end
end

local function defaultReadStatusCode(p, p2: number?)
	if p2 ~= nil then
		return p2
	end
	if p.response ~= nil then
		return p.response.statusCode
	end
	return p.errorCode
end

local function defaultReadRetryAfter(p)
	if p.headers == nil then
		return nil
	end
	return p.headers["retry-after"] or p.headers["Retry-After"]
end

local function parseHttpDateMs(text: string)
	local match, match2, match3, match4, match5, match6 = string.match(
		text,
		"^%a%a%a, (%d%d) (%a%a%a) (%d%d%d%d) (%d%d):(%d%d):(%d%d) GMT$"
	)
	local v = if match2 ~= nil then dict[match2] else nil
	if match == nil or v == nil or match3 == nil or match4 == nil or match5 == nil or match6 == nil then
		return nil
	end
	local success, result = pcall(
		DateTime.fromUniversalTime,
		tonumber(match3),
		v,
		tonumber(match),
		tonumber(match4),
		tonumber(match5),
		tonumber(match6)
	)

	return if success then result.UnixTimestampMillis else nil
end

local function retryAfterDelayMs(retryAfter: string?, p: number) -- 2 equivalent calls inferred from this helper
	if retryAfter == nil then
		return 5000
	end
	local number = tonumber(retryAfter)
	local v = if number ~= nil then number * 1000 else nil
	if v == nil then
		local httpDateMs = parseHttpDateMs(retryAfter)
		v = if httpDateMs ~= nil then math.max(0, httpDateMs - p) else nil
	end
	if v == nil or v < 0 or v > 60000 then
		return 5000
	end
	return v
end

local function definitePostRejectionCode(statusCode: number?, errorCode: string?): string? -- 1 equivalent call inferred from this helper
	if errorCode == "CommentsUnavailable" then
		return nil
	end
	if errorCode ~= nil then
		return errorCode
	end
	if statusCode == nil or statusCode == 408 or statusCode < 400 or statusCode >= 500 then
		return nil
	end
	if statusCode == 429 then
		return "RateLimited"
	end
	if statusCode == 401 then
		return "AuthenticationRequired"
	end
	return "PostRejected"
end

local function selectedEmoteId(reactions) -- 3 equivalent calls inferred from this helper
	return if reactions ~= nil and reactions.userReaction ~= nil then reactions.userReaction.emoteId else nil
end

local function isUncertainStatus(statusCode: number?): boolean -- 1 equivalent call inferred from this helper
	return statusCode == nil or statusCode == 408 or statusCode ~= nil and statusCode >= 500 and statusCode <= 599
end

local function errorCodeFrom(p) -- 3 equivalent calls inferred from this helper
	local commentsError = MomentsComments.parseCommentsError(p.error)
	return if commentsError ~= nil then commentsError.errorCode else "CommentsUnavailable"
end

local function observeRequest(p, callback)
	local flag = false
	local effect

	local function stop()
		if flag then
			return
		end
		flag = true
		if effect ~= nil then
			effect()
			effect = nil
		end
		p.dispose()
	end

	local function settle(state) -- 2 equivalent calls inferred from this helper
		if flag or state.status == "pending" then
			return
		end
		flag = true
		if effect ~= nil then
			effect()
			effect = nil
		end
		p.dispose()
		callback(state)
	end

	local state = p.state(false)
	if state.status ~= "pending" then
		settle(state) -- inferred equivalent call
		return stop
	end

	effect = Signals.createEffect(function(p2)
		settle(p.state(p2)) -- inferred equivalent call
	end)
	if flag and effect ~= nil then
		effect()
		effect = nil
	end

	return stop
end

local function rejectReactionMutation(_: string, _: string, _: string, _): boolean
	return false
end

local function noOp() end

local function createCommentsListCoordinator(data)
	local collectionStore = data.collectionStore
	local commentsStore = data.commentsStore

	local reactionStore = data.reactionStore
	local catalogStore = data.catalogStore
	local fetchPage = data.fetchPage or MomentsComments.fetchMomentComments
	local fetchComment = data.fetchComment or MomentsComments.fetchMomentComment
	local postComment = data.postComment or MomentsComments.postMomentComment
	local putReaction = data.putReaction or MomentsComments.putMomentCommentReaction
	local deleteReaction = data.deleteReaction or MomentsComments.deleteMomentCommentReaction
	local deleteComment2 = data.deleteComment or MomentsComments.deleteMomentComment
	local sessionFilters = data.sessionFilters
	local nowMs = data.nowMs or function()
		return DateTime.now().UnixTimestampMillis
	end
	local schedule = data.schedule or defaultSchedule
	local readStatusCode = data.readStatusCode or defaultReadStatusCode
	local readRetryAfter = data.readRetryAfter or defaultReadRetryAfter
	local reactionDebounceMs = data.reactionDebounceMs or 500
	local v
	local currentValue
	local valuesByKey = {}
	local valuesByKey2 = {}
	local valuesByKey3 = {}
	local feedItemIdsByCommentId = {}
	local fn
	local signal, fn2 = Signals.createSignal(0)
	local fn3
	local lastOwnerGeneration = commentsStore.getOwnerGeneration(false)
	local flag = false
	local commentPostedCallback
	local analyticsSession

	local function cancelActivePage(state) -- 4 equivalent calls inferred from this helper
		local activePageRequest = state.activePageRequest
		state.activePageRequest = nil
		if activePageRequest ~= nil then
			activePageRequest.cancel()
		end
		local activePinnedRequest = state.activePinnedRequest
		state.activePinnedRequest = nil
		if activePinnedRequest ~= nil then
			state.hasRequestedPinnedComment = false
			activePinnedRequest.cancel()
		end
	end

	local function getSession(feedItemId: string, sessionId: number) -- 8 equivalent calls inferred from this helper
		local v2 = v

		if
			flag
			or v2 == nil
			or v2.feedItemId ~= feedItemId
			or v2.sessionId ~= sessionId
			or v2.ownerGeneration ~= commentsStore.getOwnerGeneration(false)
			or v2.refCount == 0
		then
			return nil
		end
		return v2
	end

	local function isCurrentRequestSession(
		session,
		feedItemId: string,
		sessionId: number,
		ownerGeneration: number
	): boolean -- 5 equivalent calls inferred from this helper
		return not flag
			and v == session
			and session.feedItemId == feedItemId
			and session.sessionId == sessionId
			and session.ownerGeneration == ownerGeneration
			and commentsStore.getOwnerGeneration(false) == ownerGeneration
	end

	local function cancelIntentExpiry(key: string) -- 9 equivalent calls inferred from this helper
		local value = valuesByKey3[key]
		valuesByKey3[key] = nil
		if value ~= nil then
			value()
		end
	end

	local function scheduleIntentExpiry(commentId: string, generation: number) -- 4 equivalent calls inferred from this helper
		cancelIntentExpiry(commentId) -- inferred equivalent call
		valuesByKey3[commentId] = schedule(10000, function()
			valuesByKey3[commentId] = nil
			if reactionStore.expireIntent(commentId, generation) then
				feedItemIdsByCommentId[commentId] = nil
			end
		end)
	end

	local function cancelReactionRequest(key: string)
		local value = valuesByKey[key]
		valuesByKey[key] = nil
		if value == nil then
			return
		end
		if value.cancelRequest ~= nil then
			value.cancelRequest()
			value.cancelRequest = nil
		end
		if value.cancelRetry ~= nil then
			value.cancelRetry()
			value.cancelRetry = nil
		end
		if value.cancelDebounce ~= nil then
			value.cancelDebounce()
			value.cancelDebounce = nil
		end
	end

	local function hardResetReaction(
		feedItemId: string,
		commentId: string,
		globalRestriction: string?,
		generation: number
	) -- 1 equivalent call inferred from this helper
		cancelReactionRequest(commentId)
		cancelIntentExpiry(commentId) -- inferred equivalent call
		feedItemIdsByCommentId[commentId] = nil
		reactionStore.clearComment(commentId)
		if globalRestriction ~= nil then
			reactionStore.setCommentRestriction(feedItemId, commentId, globalRestriction, generation)
		end
	end

	local function clearReactionState()
		local keys = {}
		for key in valuesByKey do
			table.insert(keys, key)
		end
		for _, key in keys do
			cancelReactionRequest(key)
		end
		local keys2 = {}
		for key in valuesByKey3 do
			table.insert(keys2, key)
		end
		for _, key in keys2 do
			cancelIntentExpiry(key) -- inferred equivalent call
		end

		if fn ~= nil then
			fn()
			fn = nil
		end
		table.clear(feedItemIdsByCommentId)
		reactionStore.clear()
	end

	local function clearReactionsForFeed(feedItemId: string, p: string?)
		local keys = {}
		for key, feedItemId2 in feedItemIdsByCommentId do
			if feedItemId2 == feedItemId then
				table.insert(keys, key)
			end
		end
		for _, key in keys do
			cancelReactionRequest(key)
			cancelIntentExpiry(key) -- inferred equivalent call
			feedItemIdsByCommentId[key] = nil
		end
		reactionStore.clearFeed(feedItemId)
		reactionStore.setFeedRestriction(feedItemId, p)
	end

	local function setReactionCooldown(retryAfter: string?)
		local result = nowMs()
		local cooldownUntilMs = math.max(
			reactionStore.getCooldownUntilMs(false),
			result + retryAfterDelayMs(retryAfter, result) -- inferred equivalent call
		)

		reactionStore.setCooldownUntilMs(cooldownUntilMs)
		if fn ~= nil then
			fn()
		end
		fn = schedule(math.max(0, cooldownUntilMs - result), function()
			fn = nil
			if reactionStore.getCooldownUntilMs(false) == cooldownUntilMs then
				reactionStore.setCooldownUntilMs(0)
			end
		end)
	end

	local function clearPostCooldown() -- 3 equivalent calls inferred from this helper
		if fn3 ~= nil then
			fn3()
			fn3 = nil
		end
		fn2(0)
	end

	local function setPostCooldown(retryAfter: string?)
		local result = nowMs()

		local max = math.max(signal(false), result + retryAfterDelayMs(retryAfter, result)) -- inferred equivalent call
		fn2(max)
		if fn3 ~= nil then
			fn3()
		end
		fn3 = schedule(math.max(0, max - result), function()
			fn3 = nil
			if signal(false) == max then
				fn2(0)
			end
		end)
	end

	local function isPostCoolingDown(): boolean -- 2 equivalent calls inferred from this helper
		local result = signal(false)
		if result == 0 then
			return false
		end
		if nowMs() < result then
			return true
		end
		clearPostCooldown() -- inferred equivalent call
		return false
	end

	local function markFeedUnavailable(feedItemId: string, p: string)
		local state = v
		if
			state == nil
			or state.feedItemId ~= feedItemId
			or state.ownerGeneration ~= commentsStore.getOwnerGeneration(false)
		then
			return
		end
		cancelActivePage(state) -- inferred equivalent call
		local result = collectionStore.getState(feedItemId)(false)
		local text = result.initialLoadStatus == LoadStatus.Success and "more" or "initial"
		collectionStore.failLoad(feedItemId, text, p)
	end

	local function getOpenAnalyticsSession(feedItemId: string) -- 2 equivalent calls inferred from this helper
		local v2 = v
		if data.getAnalyticsSession == nil or v2 == nil or v2.feedItemId ~= feedItemId then
			return nil
		end
		return data.getAnalyticsSession(feedItemId, v2.sessionId)
	end

	local function getOpenCommentActionLogger(feedItemId: string) -- 1 equivalent call inferred from this helper
		local v2 = v
		if data.getCommentActionLogger == nil or v2 == nil or v2.feedItemId ~= feedItemId then
			return nil
		end
		return data.getCommentActionLogger(feedItemId, v2.sessionId)
	end

	local function logConfirmedReaction(state, verb: string, logCommentAction)
		if logCommentAction == nil then
			return
		end
		local reactionTypeForEmoteId
		local getCachedEmojiCatalog = if catalogStore ~= nil then catalogStore.getCachedEmojiCatalog else nil
		if getCachedEmojiCatalog ~= nil then
			local cachedEmojiCatalog = getCachedEmojiCatalog(false)
			if cachedEmojiCatalog.source == "cache" and cachedEmojiCatalog.status == "Ready" then
				reactionTypeForEmoteId = MomentsResolveEmoteId.reactionTypeForEmoteId(
					cachedEmojiCatalog.emojis,
					state.emoteId
				)
			end
		end
		local data = commentsStore.getCachedComment(state.commentId).data(false)
		logCommentAction(
			state.commentId,
			verb == "PUT" and "REACTION_ADD" or "REACTION_REMOVE",
			reactionTypeForEmoteId,
			data ~= nil and data.isAuthoredByViewer
		)
	end

	local function logReactionRequest(state, verb: string, status: string, failureReason: string?) -- 3 equivalent calls inferred from this helper
		local analyticsSession = state.analyticsSession
		if analyticsSession == nil then
			return
		end
		local state2 = {
			status = status,
			action = verb == "PUT" and "add" or "remove",
		}
		if failureReason ~= nil then
			state2.failureReason = failureReason
		end
		analyticsSession.logRealtimeEvent("MomentsCommentReaction", state2)
	end

	local function commitProjectedReaction(data)
		local intent = reactionStore.getIntent(data.commentId, false)
		if intent == nil or intent.generation ~= data.generation then
			return false
		end
		local data2 = commentsStore.getCachedComment(data.commentId).data(false)
		if data2 == nil then
			return reactionStore.markLocallyConfirmed(data.commentId, data.generation)
		end

		local reactions = reactionStore.getProjection(data.feedItemId, data.commentId, data2.reactions, false).reactions
		if reactions == nil then
			return reactionStore.markLocallyConfirmed(data.commentId, data.generation)
		end
		local clone = table.clone(data2)
		clone.reactions = reactions
		local confirmAndRebase = false
		SignalsExperimental.batch(function()
			commentsStore.upsertComments({ clone }, data.ownerGeneration)
			confirmAndRebase = reactionStore.confirmAndRebase(data.commentId, data.generation, reactions)
		end)
		return confirmAndRebase
	end

	local function retainUncertainUntilExpiry(state) -- 3 equivalent calls inferred from this helper
		valuesByKey[state.commentId] = nil
		state.cancelRetry = nil
		reactionStore.markUncertain(state.commentId, state.generation)
		scheduleIntentExpiry(state.commentId, state.generation) -- inferred equivalent call
	end

	local function rollbackReaction(data, p: string?)
		cancelIntentExpiry(data.commentId) -- inferred equivalent call
		if not reactionStore.rollback(data.commentId, data.generation, p) then
			return
		end
		local intent = reactionStore.getIntent(data.commentId, false)
		if intent ~= nil and intent.status == "LocallyConfirmed" then
			feedItemIdsByCommentId[data.commentId] = data.feedItemId
			scheduleIntentExpiry(data.commentId, intent.generation) -- inferred equivalent call
		else
			feedItemIdsByCommentId[data.commentId] = nil
		end
	end

	local function applyTerminalFailure(data, statusCode: number?, globalRestriction: string)
		if globalRestriction == "MomentUnavailable" then
			clearReactionsForFeed(data.feedItemId, globalRestriction)
			markFeedUnavailable(data.feedItemId, globalRestriction)
		elseif set[globalRestriction] then
			clearReactionState()
			reactionStore.setGlobalRestriction(globalRestriction)
		elseif set3[globalRestriction] then
			clearReactionsForFeed(data.feedItemId, globalRestriction)
		elseif globalRestriction == "CommentNotFound" or statusCode == 404 then
			hardResetReaction(data.feedItemId, data.commentId, globalRestriction, data.generation) -- inferred equivalent call
		else
			rollbackReaction(data, globalRestriction)
		end
	end

	local function fn4(state)
		if
			flag
			or valuesByKey[state.commentId] ~= state
			or commentsStore.getOwnerGeneration(false) ~= state.ownerGeneration
			or reactionStore.getIntent(state.commentId, false) == nil
		then
			return
		end

		if not state.syncIsUncertain and state.desiredEmoteId == state.syncedEmoteId then
			valuesByKey[state.commentId] = nil
			rollbackReaction(state, nil)
			return
		end

		local startedAtMs = nowMs()
		local cooldownUntilMs = reactionStore.getCooldownUntilMs(false)
		if startedAtMs < cooldownUntilMs then
			reactionStore.markUncertain(state.commentId, state.generation)
			local difference = cooldownUntilMs - startedAtMs
			if startedAtMs - state.startedAtMs + difference <= 2000 then
				state.cancelRetry = schedule(difference, function()
					state.cancelRetry = nil
					fn4(state)
				end)
			else
				retainUncertainUntilExpiry(state) -- inferred equivalent call
			end

			return
		elseif cooldownUntilMs > 0 then
			reactionStore.setCooldownUntilMs(0)
		end

		if state.attemptGeneration ~= state.generation then
			state.attemptGeneration = state.generation
			state.attempt = 0
			state.startedAtMs = startedAtMs
		end
		if state.attempt > 0 and startedAtMs - state.startedAtMs > 2000 then
			retainUncertainUntilExpiry(state) -- inferred equivalent call
			return
		end
		state.attempt += 1
		if not reactionStore.markPending(state.commentId, state.generation) then
			valuesByKey[state.commentId] = nil
			return
		end

		state.readyToCommit = false
		local generation = state.generation
		local desiredEmoteId = state.desiredEmoteId
		local verb = state.verb
		local logCommentAction = state.logCommentAction
		local statusCode
		local retryAfter
		local v = {
			[429] = {
				function(p)
					statusCode = p.statusCode
					retryAfter = readRetryAfter(p)
				end,
			},
		}
		local reaction = if verb == "PUT" then putReaction else deleteReaction
		local result = reaction(state.feedItemId, state.commentId, state.emoteId, data.network, v)
		if FFlagMomentsCommentActionsRealtime then
			logReactionRequest(state, verb, "attempted") -- inferred equivalent call
		end
		state.cancelRequest = observeRequest(result, function(p)
			if
				flag
				or valuesByKey[state.commentId] ~= state
				or commentsStore.getOwnerGeneration(false) ~= state.ownerGeneration
			then
				return
			end
			state.cancelRequest = nil

			if FFlagMomentsCommentActionsRealtime and p.status == "succeeded" then
				logReactionRequest(state, verb, "succeeded") -- inferred equivalent call
			end
			if FFlagMomentsCommentLevelEvents and p.status == "succeeded" then
				logConfirmedReaction(state, verb, logCommentAction)
			end
			if p.status == "succeeded" then
				state.syncedEmoteId = desiredEmoteId
				state.syncIsUncertain = false
				if state.generation ~= generation then
					if state.desiredEmoteId == state.syncedEmoteId then
						valuesByKey[state.commentId] = nil
						if commitProjectedReaction(state) then
							scheduleIntentExpiry(state.commentId, state.generation) -- inferred equivalent call
						end
					elseif state.readyToCommit then
						fn4(state)
					end
					return
				end
				valuesByKey[state.commentId] = nil
				if commitProjectedReaction(state) then
					scheduleIntentExpiry(state.commentId, generation) -- inferred equivalent call
				end
				return
			end

			local statusCode2 = readStatusCode(p, statusCode)
			local commentsError = MomentsComments.parseCommentsError(p.error)
			local errorCode = if commentsError ~= nil then commentsError.errorCode else "CommentsUnavailable"
			if FFlagMomentsCommentActionsRealtime then
				logReactionRequest(state, verb, "failed", getCommentsFailureReason(errorCode, statusCode2)) -- inferred equivalent call
			end
			if statusCode2 == 429 then
				valuesByKey[state.commentId] = nil
				rollbackReaction(state, nil)
				setReactionCooldown(retryAfter)
			elseif isUncertainStatus(statusCode2) then -- inferred equivalent call
				state.syncIsUncertain = true
				if state.generation ~= generation then
					if state.readyToCommit then
						fn4(state)
					end
					return
				end
				reactionStore.markUncertain(state.commentId, generation)
				local item = list[state.attempt]

				if state.attempt <= 2 and item ~= nil and nowMs() - state.startedAtMs + item <= 2000 then
					state.cancelRetry = schedule(item, function()
						state.cancelRetry = nil

						if
							valuesByKey[state.commentId] == state
							and commentsStore.getOwnerGeneration(false) == state.ownerGeneration
						then
							fn4(state)
						end
					end)
				else
					retainUncertainUntilExpiry(state) -- inferred equivalent call
				end
			else
				valuesByKey[state.commentId] = nil
				applyTerminalFailure(state, statusCode2, errorCode)
			end
		end)
	end

	local function scheduleReactionCommit(state)
		if state.cancelDebounce ~= nil then
			state.cancelDebounce()
			state.cancelDebounce = nil
		end
		state.readyToCommit = false
		if reactionDebounceMs <= 0 then
			state.readyToCommit = true
			if state.cancelRequest == nil and state.cancelRetry == nil then
				fn4(state)
			end
			return
		end
		state.cancelDebounce = schedule(reactionDebounceMs, function()
			state.cancelDebounce = nil
			if flag or valuesByKey[state.commentId] ~= state then
				return
			end
			state.readyToCommit = true
			if state.cancelRequest == nil and state.cancelRetry == nil then
				fn4(state)
			end
		end)
	end

	local function beginReactionMutation(
		feedItemId: string,
		commentId: string,
		emoteId: string,
		p,
		desiredEmoteId: string?,
		verb: string,
		syncedEmoteId: string?
	): boolean
		if flag or reactionStore.getRestriction(feedItemId, commentId, false) ~= nil then
			return false
		end
		local startedAtMs = nowMs()
		local cooldownUntilMs = reactionStore.getCooldownUntilMs(false)
		if startedAtMs < cooldownUntilMs then
			return false
		elseif cooldownUntilMs > 0 then
			reactionStore.setCooldownUntilMs(0)
		end
		cancelIntentExpiry(commentId) -- inferred equivalent call

		local result = reactionStore.beginIntent(feedItemId, commentId, p, desiredEmoteId)
		local value = valuesByKey[commentId]
		if value == nil then
			value = {
				feedItemId = feedItemId,
				commentId = commentId,
				emoteId = emoteId,
				verb = verb,
				generation = result,
				ownerGeneration = commentsStore.getOwnerGeneration(false),
				attempt = 0,
				startedAtMs = startedAtMs,
				attemptGeneration = result,
				desiredEmoteId = desiredEmoteId,
				syncedEmoteId = syncedEmoteId,
				syncIsUncertain = false,
				readyToCommit = false,
				cancelRequest = nil,
				cancelRetry = nil,
				cancelDebounce = nil,
			}
			valuesByKey[commentId] = value
		else
			value.verb = verb
			value.generation = result
			value.desiredEmoteId = desiredEmoteId
			if value.cancelRetry ~= nil then
				value.cancelRetry()
				value.cancelRetry = nil
				value.syncIsUncertain = true
			end
		end
		if FFlagMomentsCommentActionsRealtime then
			value.analyticsSession = getOpenAnalyticsSession(feedItemId) -- inferred equivalent call
		end
		if FFlagMomentsCommentLevelEvents then
			value.logCommentAction = getOpenCommentActionLogger(feedItemId) -- inferred equivalent call
		end
		feedItemIdsByCommentId[commentId] = feedItemId
		scheduleReactionCommit(value)
		return true
	end

	local function ensureReactionPresent(feedItemId: string, commentId: string, emoteId: string, p)
		if p == nil then
			return false
		end
		local reactions = reactionStore.getProjection(feedItemId, commentId, p, false).reactions
		if reactions == nil or selectedEmoteId(reactions) ~= nil then -- inferred equivalent call
			return false
		end
		return beginReactionMutation(feedItemId, commentId, emoteId, p, emoteId, "PUT", nil)
	end

	local function ensureReactionAbsent(feedItemId: string, commentId: string, emoteId: string, p)
		if p == nil then
			return false
		end
		local reactions = reactionStore.getProjection(feedItemId, commentId, p, false).reactions
		if reactions == nil or selectedEmoteId(reactions) ~= emoteId then -- inferred equivalent call
			return false
		end
		return beginReactionMutation(feedItemId, commentId, emoteId, p, nil, "DELETE", emoteId)
	end

	local fn5

	local function failInvalidContinuation(feedItemId: string)
		local result = collectionStore.getState(feedItemId)(false)
		if #result.orderedCommentIds > 0 or result.pendingSubmission ~= nil then
			collectionStore.failLoad(feedItemId, "more", "CommentsUnavailable")
		else
			collectionStore.failLoad(feedItemId, "initial", "CommentsUnavailable")
		end
	end

	local function continueAfterMerge(feedItemId: string, sessionId: number, result, shouldContinuePaging: boolean)
		if not result.hasMore then
			return
		end
		local session = getSession(feedItemId, sessionId) -- inferred equivalent call
		if session == nil then
			return
		end

		local nextCursor = result.nextCursor
		if nextCursor == nil or session.requestedCursors[cursorKey(nextCursor)] == true then -- inferred equivalent call
			failInvalidContinuation(feedItemId)
			return
		end

		if shouldContinuePaging then
			fn5(feedItemId, sessionId, "more", nextCursor)
		end
	end

	local function commentsForUpsert(list, generation: number)
		local result = table.create(#list)
		for _, item in list do
			local v = item
			local intent = reactionStore.getIntent(item.commentId, false)
			local flag = item.reactions ~= nil
				and intent ~= nil
				and selectedEmoteId(item.reactions) == intent.desiredEmoteId -- inferred equivalent call
			if intent ~= nil and generation < intent.generation and not flag then
				local data = commentsStore.getCachedComment(item.commentId).data(false)
				if data ~= nil then
					v = table.clone(item)
					v.reactions = data.reactions
				end
			end
			table.insert(result, v)
		end
		return result
	end

	local function requestPinnedComment(session, feedItemId: string, sessionId: number)
		if session.hasRequestedPinnedComment or data.getPinnedCommentId == nil then
			return
		end
		session.hasRequestedPinnedComment = true
		local pinnedCommentId = data.getPinnedCommentId(feedItemId, sessionId)
		if pinnedCommentId == nil or pinnedCommentId == "" then
			return
		end
		local ownerGeneration = commentsStore.getOwnerGeneration(false)
		local generation = reactionStore.getGeneration(false)
		local comment = fetchComment(feedItemId, pinnedCommentId, data.network)
		local activePinnedRequest = {
			cancel = function() end,
		}
		session.activePinnedRequest = activePinnedRequest
		activePinnedRequest.cancel = observeRequest(comment, function(p)
			if
				not isCurrentRequestSession(session, feedItemId, sessionId, ownerGeneration) -- inferred equivalent call
				or session.activePinnedRequest ~= activePinnedRequest
			then
				return
			end
			session.activePinnedRequest = nil
			local result = if p.status == "succeeded" then p.result else nil
			if
				result == nil
				or result.commentId ~= pinnedCommentId
				or result.feedItemId ~= feedItemId
				or result.status ~= "Active"
			then
				return
			end
			local userId = if result.author ~= nil then result.author.userId else nil

			if
				sessionFilters ~= nil
				and (
					sessionFilters.isCommentSessionHidden(pinnedCommentId)
					or userId ~= nil and sessionFilters.isAuthorRecentlyBlocked(userId)
				)
			then
				return
			end

			commentsStore.upsertComments(commentsForUpsert({ result }, generation), ownerGeneration)
			if reactionStore.reconcile(feedItemId, pinnedCommentId, result.reactions, generation) then
				cancelReactionRequest(pinnedCommentId)
				cancelIntentExpiry(pinnedCommentId) -- inferred equivalent call
				feedItemIdsByCommentId[pinnedCommentId] = nil
			end
			collectionStore.setPinnedComment(feedItemId, pinnedCommentId)
		end)
	end

	local function applyListCommentCount(feedItemId: string, result, ownerGeneration: number)
		local commentCount = result.commentCount
		if commentCount == nil then
			return
		end

		if collectionStore.getPendingSubmission(feedItemId) ~= nil then
			return
		end
		for _, value in valuesByKey2 do
			if value.feedItemId == feedItemId then
				return
			end
		end
		local data = commentsStore.getCachedMomentComments(feedItemId).data(false)
		if data == nil then
			return
		end
		local commentCountIsCapped = result.commentCountIsCapped == true
		if data.count == commentCount and (data.countIsCapped == true) == commentCountIsCapped then
			return
		end
		local clone = table.clone(data)
		clone.count = commentCount
		clone.countIsCapped = commentCountIsCapped
		commentsStore.upsertMomentComments({ [feedItemId] = clone }, ownerGeneration)
	end

	fn5 = function(feedItemId: string, sessionId: number, kind: string, cursor: string?): boolean
		local session = getSession(feedItemId, sessionId) -- inferred equivalent call
		if session == nil or session.activePageRequest ~= nil then
			return false
		end
		local ownerGeneration = commentsStore.getOwnerGeneration(false)
		local generation = if FFlagMomentsComments then reactionStore.getGeneration(false) else 0
		if kind == "more" then
			if cursor == nil or session.requestedCursors[cursorKey(cursor)] == true then -- inferred equivalent call
				failInvalidContinuation(feedItemId)
				return false
			end
			session.requestedCursors[cursorKey(cursor)] = true -- inferred equivalent call
		end

		if kind == "initial" then
			collectionStore.beginInitialLoad(feedItemId)
		else
			collectionStore.beginLoadMore(feedItemId)
		end

		local analyticsSession
		local loadType = kind == "more" and "pagination" or session.initialLoadType
		if FFlagMomentsComments and data.getAnalyticsSession ~= nil then
			analyticsSession = data.getAnalyticsSession(feedItemId, sessionId)
			if analyticsSession ~= nil then
				analyticsSession.logEvent(EventNames.MomentCommentsListLoadAttempted, { loadType = loadType })
			end
		end
		local page = fetchPage({
			feedItemId = feedItemId,
			cursor = cursor,
			sort = "newest",
		}, data.network)

		local activePageRequest = {
			cancel = function() end,
		}
		session.activePageRequest = activePageRequest

		activePageRequest.cancel = observeRequest(page, function(p)
			if
				not isCurrentRequestSession(session, feedItemId, sessionId, ownerGeneration) -- inferred equivalent call
				or session.activePageRequest ~= activePageRequest
			then
				return
			end
			session.activePageRequest = nil

			if FFlagMomentsComments and analyticsSession ~= nil then
				if p.status == "succeeded" and p.result ~= nil then
					local v = { loadType = loadType }
					if FFlagMomentsCommentsCountAnalytics then
						v.loadedCommentCount = tostring(#p.result.comments)
					end
					analyticsSession.logEvent(EventNames.MomentCommentsListLoadSucceeded, v)
				else
					analyticsSession.logEvent(EventNames.MomentCommentsListLoadFailed, {
						loadType = loadType,
						failureReason = getCommentsFailureReason(errorCodeFrom(p), readStatusCode(p, nil)), -- inferred equivalent call
					})
				end
			end

			if p.status == "succeeded" and p.result ~= nil then
				if FFlagMomentsComments then
					commentsStore.upsertComments(
						commentsForUpsert(p.result.comments, generation),
						ownerGeneration
					)
					for _, comment in p.result.comments do
						if not reactionStore.reconcile(
							feedItemId,
							comment.commentId,
							comment.reactions,
							generation
						) then
							continue
						end

						cancelReactionRequest(comment.commentId)
						cancelIntentExpiry(comment.commentId) -- inferred equivalent call
						feedItemIdsByCommentId[comment.commentId] = nil
					end
				else
					commentsStore.upsertComments(p.result.comments, ownerGeneration)
				end
				if FFlagMomentsCommentsListCountRefresh and kind == "initial" then
					applyListCommentCount(feedItemId, p.result, ownerGeneration)
				end
				local v
				if kind == "initial" then
					v = collectionStore.completeInitialLoad(feedItemId, p.result)
				else
					v = collectionStore.completeLoadMore(feedItemId, p.result)
				end
				continueAfterMerge(feedItemId, sessionId, p.result, v.shouldContinuePaging)
				return
			end
			local result = errorCodeFrom(p) -- inferred equivalent call
			if FFlagMomentsComments and result == "MomentUnavailable" then
				clearReactionsForFeed(feedItemId, result)
			end
			if kind == "more" and result == "InvalidCursor" then
				if FFlagMomentsComments then
					session.initialLoadType = "refresh"
				end
				collectionStore.resetListSession(feedItemId)
				table.clear(session.requestedCursors)
				fn5(feedItemId, sessionId, "initial", nil)
				return
			end
			if kind == "more" and cursor ~= nil then
				session.requestedCursors[cursorKey(cursor)] = nil -- inferred equivalent call
			end
			collectionStore.failLoad(feedItemId, kind, result)
		end)

		if not isCurrentRequestSession(session, feedItemId, sessionId, ownerGeneration) then -- inferred equivalent call
			if session.activePageRequest == activePageRequest then
				session.activePageRequest = nil
			end
			activePageRequest.cancel()
			return false
		end

		if FFlagMomentsCommentDeepLinks and kind == "initial" then
			requestPinnedComment(session, feedItemId, sessionId)
		end

		return true
	end

	local function revokeViewerWrite(feedItemId: string, ownerGeneration: number)
		local data = commentsStore.getCachedMomentComments(feedItemId).data(false)
		if data == nil then
			markFeedUnavailable(feedItemId, "ViewerNotEligibleToWrite")
			return
		end
		local clone = table.clone(data)
		clone.viewerCanWrite = false
		commentsStore.upsertMomentComments({ [feedItemId] = clone }, ownerGeneration)
	end

	local function incrementMomentCommentCount(feedItemId: string, ownerGeneration: number)
		local data = commentsStore.getCachedMomentComments(feedItemId).data(false)

		if data == nil or data.count == nil or data.countIsCapped == true then
			return
		end
		local clone = table.clone(data)
		clone.count = data.count + 1
		commentsStore.upsertMomentComments({ [feedItemId] = clone }, ownerGeneration)
	end

	local function startPendingPost(
		session,
		feedItemId: string,
		sessionId: number,
		pendingSubmission,
		flag: boolean?
	): boolean
		if currentValue ~= nil then
			return false
		end
		local ownerGeneration = commentsStore.getOwnerGeneration(false)
		local statusCode
		local retryAfter
		local v
		if FFlagMomentsComments then
			v = {
				[429] = {
					function(p)
						statusCode = p.statusCode
						retryAfter = readRetryAfter(p)
					end,
				},
			}
		end

		local analyticsSession2 = analyticsSession
		if FFlagMomentsComments and analyticsSession2 ~= nil then
			analyticsSession2.logEvent(EventNames.MomentCommentPostAttempted)
		end
		local result = postComment(feedItemId, {
			text = pendingSubmission.text,
			clientRequestId = pendingSubmission.clientRequestId,
		}, data.network, v)
		local v2 = {
			analyticsSession = analyticsSession2,
			clientRequestId = pendingSubmission.clientRequestId,
			feedItemId = feedItemId,
			sessionId = sessionId,
			ownerGeneration = ownerGeneration,
			cancel = function() end,
		}
		currentValue = v2
		v2.cancel = observeRequest(result, function(data)
			if
				currentValue ~= v2
				or v2.feedItemId ~= feedItemId
				or v2.sessionId ~= sessionId
				or v2.ownerGeneration ~= ownerGeneration
				or not isCurrentRequestSession(session, feedItemId, sessionId, ownerGeneration) -- inferred equivalent call
			then
				return
			end

			currentValue = nil

			local pendingSubmission = collectionStore.getPendingSubmission(feedItemId)
			if pendingSubmission == nil or pendingSubmission.clientRequestId ~= v2.clientRequestId then
				return
			end

			if data.status == "succeeded" and data.result ~= nil then
				commentsStore.upsertComments({ data.result }, ownerGeneration)
				collectionStore.resolvePendingSubmission(feedItemId, data.result)
				incrementMomentCommentCount(feedItemId, ownerGeneration)
				if FFlagMomentsComments and analyticsSession2 ~= nil then
					analyticsSession2.logEvent(EventNames.MomentCommentPostResult, {
						outcome = "success",
						commentId = data.result.commentId,
					})
				end
				if FFlagMomentsComments then
					local previousCommentPostedCallback = commentPostedCallback
					commentPostedCallback = nil
					if previousCommentPostedCallback ~= nil then
						previousCommentPostedCallback(data.result.text)
					end
				end
				return
			end

			if FFlagMomentsComments then
				local statusCode2 = readStatusCode(data, statusCode)
				local commentsError = MomentsComments.parseCommentsError(data.error)

				local result = definitePostRejectionCode( -- inferred equivalent call
					statusCode2,
					if commentsError ~= nil then commentsError.errorCode else nil
				)
				if flag and result ~= nil and (statusCode2 == 429 or commentsError == nil) then
					result = nil
				end
				if statusCode2 == 429 then
					setPostCooldown(retryAfter)
				end
				if analyticsSession2 ~= nil then
					analyticsSession2.logEvent(EventNames.MomentCommentPostResult, {
						outcome = result ~= nil and "rejected" or "unknown",
						failureReason = getCommentsFailureReason(
							if commentsError ~= nil then commentsError.errorCode else nil,
							statusCode2
						),
					})
				end
				if result ~= nil then
					collectionStore.rejectPendingSubmission(feedItemId, result)
					if set2[result] then
						markFeedUnavailable(feedItemId, result)
					elseif result == "ViewerNotEligibleToWrite" then
						revokeViewerWrite(feedItemId, ownerGeneration)
					end
				else
					collectionStore.markPendingOutcomeUnknown(feedItemId)
				end
				return
			end

			local commentsError = MomentsComments.parseCommentsError(data.error)
			if
				commentsError ~= nil
				and (commentsError.errorCode == "TextFilterRejected" or commentsError.errorCode == "RateLimited")
			then
				collectionStore.rejectPendingSubmission(feedItemId, commentsError.errorCode)
				if FFlagMomentsComments then
					commentPostedCallback = nil
				end
			else
				collectionStore.markPendingOutcomeUnknown(feedItemId)
			end
		end)

		if not isCurrentRequestSession(session, feedItemId, sessionId, ownerGeneration) then -- inferred equivalent call
			if currentValue == v2 then
				currentValue = nil
			end
			v2.cancel()
			return false
		end
		return true
	end

	local function submitComment(feedItemId: string, sessionId: number, p: string)
		local session = getSession(feedItemId, sessionId) -- inferred equivalent call
		if session == nil or currentValue ~= nil or collectionStore.getPendingSubmission(feedItemId) ~= nil then
			return false
		end
		if FFlagMomentsComments and isPostCoolingDown() then -- inferred equivalent call
			return false
		end

		local clientRequestId = collectionStore.beginPendingSubmission(feedItemId, p)
		local pendingSubmission = collectionStore.getPendingSubmission(feedItemId)
		if pendingSubmission == nil or pendingSubmission.clientRequestId ~= clientRequestId then
			return false
		end
		if FFlagMomentsComments and data.getAnalyticsSession ~= nil then
			analyticsSession = data.getAnalyticsSession(feedItemId, sessionId)
		end
		if FFlagMomentsComments and data.getCommentPostedCallback ~= nil then
			commentPostedCallback = data.getCommentPostedCallback(feedItemId, sessionId)
		end
		return startPendingPost(session, feedItemId, sessionId, pendingSubmission)
	end

	local function retryPendingSubmission(feedItemId: string, sessionId: number)
		local session = getSession(feedItemId, sessionId) -- inferred equivalent call
		if session == nil or currentValue ~= nil then
			return false
		end

		local pendingSubmission = collectionStore.getPendingSubmission(feedItemId)
		if pendingSubmission == nil or pendingSubmission.status ~= "OutcomeUnknown" then
			return false
		end
		if FFlagMomentsComments and isPostCoolingDown() then -- inferred equivalent call
			return false
		end
		collectionStore.markPendingSending(feedItemId)
		local pendingSubmission2 = collectionStore.getPendingSubmission(feedItemId)
		if pendingSubmission2 == nil or pendingSubmission2.clientRequestId ~= pendingSubmission.clientRequestId then
			return false
		end
		return startPendingPost(session, feedItemId, sessionId, pendingSubmission2, true)
	end

	local function editPendingSubmission(feedItemId: string, sessionId: number): boolean
		if getSession(feedItemId, sessionId) == nil or currentValue ~= nil then -- inferred equivalent call
			return false
		end
		local pendingSubmission = collectionStore.getPendingSubmission(feedItemId)
		if pendingSubmission == nil or pendingSubmission.status ~= "OutcomeUnknown" then
			return false
		end
		collectionStore.rejectPendingSubmission(feedItemId, "SubmissionOutcomeUnknown")
		return true
	end

	local function decrementMomentCommentCount(feedItemId: string, ownerGeneration: number)
		local data = commentsStore.getCachedMomentComments(feedItemId).data(false)
		if data == nil or data.count == nil or data.countIsCapped == true or data.count <= 0 then
			return
		end
		local clone = table.clone(data)
		clone.count = data.count - 1
		commentsStore.upsertMomentComments({ [feedItemId] = clone }, ownerGeneration)
	end

	local function removeDeletedComment(feedItemId: string, key: string, ownerGeneration: number)
		if sessionFilters ~= nil then
			sessionFilters.hideCommentForSession(key)
		end

		local result = collectionStore.getState(feedItemId)(false)

		if
			table.find(result.orderedCommentIds, key) ~= nil
			or table.find(result.stickyPostedCommentIds, key) ~= nil
		then
			collectionStore.removeCommentId(feedItemId, key)
		end
		if FFlagMomentsComments then
			cancelReactionRequest(key)
			cancelIntentExpiry(key) -- inferred equivalent call
			feedItemIdsByCommentId[key] = nil
			reactionStore.clearComment(key)
		end
		decrementMomentCommentCount(feedItemId, ownerGeneration)
	end

	local function deleteComment(feedItemId: string, key: string, callback, callback2): boolean
		if flag or valuesByKey2[key] ~= nil then
			return false
		end
		local ownerGeneration = commentsStore.getOwnerGeneration(false)
		local commentDeletedCallback
		if FFlagMomentsComments and data.getCommentDeletedCallback ~= nil then
			local v2 = v
			if v2 ~= nil and v2.feedItemId == feedItemId then
				commentDeletedCallback = data.getCommentDeletedCallback(feedItemId, v2.sessionId)
			end
		end
		local openAnalyticsSession
		if FFlagMomentsCommentActionsRealtime then
			openAnalyticsSession = getOpenAnalyticsSession(feedItemId) -- inferred equivalent call
		end
		local result = deleteComment2(feedItemId, key, data.network)
		if FFlagMomentsCommentActionsRealtime and openAnalyticsSession ~= nil then
			openAnalyticsSession.logRealtimeEvent("MomentsCommentDelete", { status = "attempted" })
		end
		local v2 = {
			cancel = function() end,
			feedItemId = if FFlagMomentsCommentsListCountRefresh then feedItemId else nil,
		}
		valuesByKey2[key] = v2
		v2.cancel = observeRequest(result, function(p)
			if valuesByKey2[key] ~= v2 then
				return
			end
			valuesByKey2[key] = nil
			if flag or commentsStore.getOwnerGeneration(false) ~= ownerGeneration then
				return
			end
			local commentsError = MomentsComments.parseCommentsError(p.error)
			local flag2 = readStatusCode(p, nil) == 404
				or commentsError ~= nil and commentsError.errorCode == "CommentNotFound"
			if FFlagMomentsCommentActionsRealtime and openAnalyticsSession ~= nil then
				if p.status == "succeeded" then
					openAnalyticsSession.logRealtimeEvent("MomentsCommentDelete", { status = "succeeded" })
				elseif flag2 then
					openAnalyticsSession.logRealtimeEvent("MomentsCommentDelete", { status = "already_deleted" })
				else
					openAnalyticsSession.logRealtimeEvent("MomentsCommentDelete", {
						status = "failed",
						failureReason = getCommentsFailureReason(errorCodeFrom(p), readStatusCode(p, nil)), -- inferred equivalent call
					})
				end
			end
			if p.status == "succeeded" or flag2 then
				removeDeletedComment(feedItemId, key, ownerGeneration)
				if FFlagMomentsComments and p.status == "succeeded" and callback2 ~= nil then
					callback2()
				end
			elseif callback ~= nil then
				callback()
			end

			if FFlagMomentsComments and p.status == "succeeded" and commentDeletedCallback ~= nil then
				commentDeletedCallback()
			end
		end)
		return true
	end

	local function cancelActiveDeletes() -- 2 equivalent calls inferred from this helper
		local v = valuesByKey2
		valuesByKey2 = {}
		for _, v2 in v do
			v2.cancel()
		end
	end

	local function cancelActivePost(flag: boolean)
		local currentValue2 = currentValue
		currentValue = nil
		if currentValue2 == nil then
			return
		end

		if
			FFlagMomentsComments
			and currentValue2.analyticsSession ~= nil
			and currentValue2.ownerGeneration == commentsStore.getOwnerGeneration(false)
		then
			currentValue2.analyticsSession.logEvent(EventNames.MomentCommentPostResult, {
				outcome = "cancelled",
				failureReason = "cancelled",
			})
		end
		currentValue2.cancel()
		if flag then
			local pendingSubmission = collectionStore.getPendingSubmission(currentValue2.feedItemId)
			if pendingSubmission ~= nil and pendingSubmission.clientRequestId == currentValue2.clientRequestId then
				collectionStore.markPendingOutcomeUnknown(currentValue2.feedItemId)
			end
		end
	end

	local function retireActiveSession(flag: boolean) -- 3 equivalent calls inferred from this helper
		if FFlagMomentsComments and not flag then
			commentPostedCallback = nil
		end
		local state = v
		v = nil
		if state ~= nil then
			cancelActivePage(state) -- inferred equivalent call
		end
		cancelActivePost(flag)
		if FFlagMomentsComments and not flag then
			analyticsSession = nil
		end
	end

	local function acquireSession(feedItemId: string, sessionId: number)
		if flag then
			return function() end
		end
		if FFlagMomentsComments and catalogStore ~= nil and catalogStore.getAndFetchEmojiSets ~= nil then
			catalogStore.getAndFetchEmojiSets()
		end
		local ownerGeneration = commentsStore.getOwnerGeneration(false)
		local v2 = v
		if
			v2 ~= nil
			and v2.feedItemId == feedItemId
			and v2.sessionId == sessionId
			and v2.ownerGeneration == ownerGeneration
		then
			if v2.refCount == 0 then
				collectionStore.resetListSession(feedItemId)
			end
		else
			local flag2 = v2 ~= nil and v2.feedItemId == feedItemId and v2.ownerGeneration == ownerGeneration
			retireActiveSession(flag2) -- inferred equivalent call
			collectionStore.selectFeed(feedItemId, ownerGeneration)
			v2 = {
				feedItemId = feedItemId,
				sessionId = sessionId,
				ownerGeneration = ownerGeneration,
				refCount = 0,
				activePageRequest = nil,
				activePinnedRequest = nil,
				hasRequestedPinnedComment = false,
				requestedCursors = {},
				initialLoadType = "initial",
			}
			v = v2
			collectionStore.beginListSession(feedItemId)
		end
		local v3 = v2
		v3.refCount += 1

		local done = false
		return function()
			if done then
				return
			end
			done = true
			local state = v
			if state == nil or state ~= v3 then
				return
			end
			state.refCount = math.max(0, state.refCount - 1)
			if state.refCount == 0 then
				cancelActivePage(state) -- inferred equivalent call
			end
		end
	end

	local function ensureInitialLoad(feedItemId: string, sessionId: number)
		if getSession(feedItemId, sessionId) == nil then -- inferred equivalent call
			return false
		end
		local result = collectionStore.getState(feedItemId)(false)
		if result.initialLoadStatus ~= LoadStatus.Idle or result.loadMoreStatus == LoadStatus.Loading then
			return false
		end
		return fn5(feedItemId, sessionId, "initial", nil)
	end

	local function loadMore(feedItemId: string, sessionId: number)
		local result = collectionStore.getState(feedItemId)(false)

		if
			result.hasMore ~= true
			or result.initialLoadStatus == LoadStatus.Loading
			or result.loadMoreStatus == LoadStatus.Loading
			or result.loadMoreStatus == LoadStatus.Failed
		then
			return false
		end
		return fn5(feedItemId, sessionId, "more", result.nextCursor)
	end

	local function retryInitial(feedItemId: string, sessionId: number)
		local session = getSession(feedItemId, sessionId) -- inferred equivalent call
		if session == nil then
			return false
		end
		if
			FFlagMomentsComments
			and collectionStore.getState(feedItemId)(false).initialLoadStatus == LoadStatus.Success
		then
			session.initialLoadType = "refresh"
		end
		cancelActivePage(session) -- inferred equivalent call

		table.clear(session.requestedCursors)
		collectionStore.resetListSession(feedItemId)
		return ensureInitialLoad(feedItemId, sessionId)
	end

	local function retryLoadMore(feedItemId: string, sessionId: number)
		local session = getSession(feedItemId, sessionId) -- inferred equivalent call
		if session == nil then
			return false
		end
		local result = collectionStore.getState(feedItemId)(false)

		if
			result.hasMore ~= true
			or result.initialLoadStatus == LoadStatus.Loading
			or result.loadMoreStatus == LoadStatus.Loading
		then
			return false
		end
		if result.nextCursor == nil or session.requestedCursors[cursorKey(result.nextCursor)] == true then -- inferred equivalent call
			return retryInitial(feedItemId, sessionId)
		end
		return fn5(feedItemId, sessionId, "more", result.nextCursor)
	end

	local function resolveCommentAuthor(commentId: string) -- 2 equivalent calls inferred from this helper
		local data = commentsStore.getCachedComment(commentId).data(false)
		if data == nil or data.author == nil then
			return nil
		end
		return data.author.userId
	end

	local function containsCommentByAuthor(commentIds, p: string): boolean -- 2 equivalent calls inferred from this helper
		for _, commentId in commentIds do
			if resolveCommentAuthor(commentId) == p then -- inferred equivalent call
				return true
			end
		end
		return false
	end

	local function hideCommentsByAuthor(feedItemId: string, p: string)
		if flag then
			return
		end

		if sessionFilters ~= nil then
			sessionFilters.markAuthorRecentlyBlocked(p)
		end

		local result = collectionStore.getState(feedItemId)(false)

		if
			containsCommentByAuthor(result.orderedCommentIds, p) -- inferred equivalent call
			or containsCommentByAuthor(result.stickyPostedCommentIds, p) -- inferred equivalent call
			or result.pinnedCommentId ~= nil and resolveCommentAuthor(result.pinnedCommentId) == p -- inferred equivalent call
		then
			collectionStore.removeCommentIdsByAuthor(feedItemId, p, resolveCommentAuthor)

			local v2 = v
			if v2 ~= nil and #collectionStore.getState(feedItemId)(false).orderedCommentIds == 0 then
				loadMore(feedItemId, v2.sessionId)
			end
		end
	end

	local function restoreCommentsByAuthor(feedItemId: string, p: string)
		if flag then
			return
		end
		if sessionFilters ~= nil then
			if not sessionFilters.isAuthorRecentlyBlocked(p) then
				return
			end
			sessionFilters.unmarkAuthorRecentlyBlocked(p)
		end
		local v2 = v
		if v2 ~= nil then
			retryInitial(feedItemId, v2.sessionId)
		end
	end

	local effect = Signals.createEffect(function(p)
		local ownerGeneration = commentsStore.getOwnerGeneration(p)
		if ownerGeneration == lastOwnerGeneration then
			return
		end
		lastOwnerGeneration = ownerGeneration
		retireActiveSession() -- inferred equivalent call
		cancelActiveDeletes() -- inferred equivalent call
		if FFlagMomentsComments then
			clearReactionState()
		end
		if FFlagMomentsComments then
			clearPostCooldown() -- inferred equivalent call
		end
		collectionStore.clear()
	end)

	local function dispose()
		if flag then
			return
		end
		flag = true
		effect()
		retireActiveSession() -- inferred equivalent call
		cancelActiveDeletes() -- inferred equivalent call
		if FFlagMomentsComments then
			clearReactionState()
		end
		if FFlagMomentsComments then
			clearPostCooldown() -- inferred equivalent call
		end
		collectionStore.clear()
	end

	return {
		acquireSession = acquireSession,
		ensureInitialLoad = ensureInitialLoad,
		loadMore = loadMore,
		retryInitial = retryInitial,
		retryLoadMore = retryLoadMore,
		submitComment = submitComment,
		retryPendingSubmission = retryPendingSubmission,
		editPendingSubmission = editPendingSubmission,
		getPostCooldownUntilMs = signal,
		ensureReactionPresent = if FFlagMomentsComments then ensureReactionPresent else rejectReactionMutation,
		ensureReactionAbsent = if FFlagMomentsComments then ensureReactionAbsent else rejectReactionMutation,
		clearReactionState = if FFlagMomentsComments then clearReactionState else noOp,
		deleteComment = deleteComment,
		hideCommentsByAuthor = hideCommentsByAuthor,
		restoreCommentsByAuthor = restoreCommentsByAuthor,
		dispose = dispose,
	}
end

return createCommentsListCoordinator