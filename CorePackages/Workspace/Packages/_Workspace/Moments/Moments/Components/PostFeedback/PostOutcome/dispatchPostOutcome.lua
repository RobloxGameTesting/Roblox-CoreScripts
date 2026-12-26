local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local SharedFlags = require(parent.SharedFlags)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)

local GetPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore)
local createPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore.createPostStatusCardStore)
local postLifecycleSubscription = require(Moments.Upload.postLifecycleSubscription)
local findOutcomeMoment = require(script.Parent.findOutcomeMoment)
local sendrPostOutcomeToast = require(script.Parent.sendrPostOutcomeToast)

local result = require(parent.Loggers).Logger:new("Moments.Upload")

local FFlagMomentsHidePostOutcomeToast = SharedFlags.FFlagMomentsHidePostOutcomeToast
local FFlagMomentsPostFeedbackResultCards = SharedFlags.FFlagMomentsPostFeedbackResultCards
local fFlagMomentsPostFeedbackFeedStatus = SharedFlags.FFlagMomentsPostFeedbackFeedStatus
	or SharedFlags.FFlagMomentsPostFeedbackProfilePill

local function logDecision(data, p: string, p2: string) -- 8 equivalent calls inferred from this helper
	result:debug(
		"event=post_outcome_toast status={} decision={} reason={} momentId={} correlationId={} matchedByCorrelationId={}",
		data.outcome.status,
		p,
		p2,
		data.record.moment.momentId,
		data.outcome.correlationId,
		tostring(data.matchedByCorrelationId)
	)
end

local function hideToastFor(data, p: string): boolean -- 3 equivalent calls inferred from this helper
	local success, result = data.hideToast()
	if not success then
		logDecision(data, "shown", result or "not_hidden") -- inferred equivalent call
		return false
	end
	logDecision(data, "hidden", p) -- inferred equivalent call
	return true
end

local function recordOutcome(p) -- 3 equivalent calls inferred from this helper
	if SharedFlags.FFlagMomentsPostFeedbackListener and p.matchedByCorrelationId then
		postLifecycleSubscription.recordPostOutcome(p.record.moment.momentId)
	end
end

local function getCurrentRecord(userId: number, momentId: string)
	local pendingUserMoment = MomentsGetMomentsUserStore(false).getPendingUserMoments(false)[userId] or {}
	for _, v in pendingUserMoment do
		if v.moment.momentId == momentId then
			return v
		end
	end
	return nil
end

local function resolveFromOutcome(p, p2: string)
	local userId = p.userId
	local momentId = p.record.moment.momentId
	local outcomeMoment = findOutcomeMoment(p2, userId)

	local currentRecord = getCurrentRecord(userId, momentId)
	local pendingUserMoment = outcomeMoment ~= nil
		and currentRecord ~= nil
		and currentRecord.publishedMoment == nil
		and MomentsGetMomentsUserStore(false).resolvePendingUserMoment(userId, momentId, outcomeMoment)
	result:debug(
		"event=post_outcome_resolve momentId={} feedItemId={} found={} resolved={}",
		momentId,
		p2,
		tostring(outcomeMoment ~= nil),
		tostring(pendingUserMoment)
	)
	if pendingUserMoment and outcomeMoment ~= nil then
		MomentsGetMomentsUserStore(false).invalidateUser(userId)
		if FFlagMomentsPostFeedbackResultCards then
			local postStatusCardStore = GetPostStatusCardStore(false)
			local cardFields = postStatusCardStore.getCardFields(momentId)
			if cardFields ~= nil then
				local clone = table.clone(cardFields)
				clone.cardType = "Live"
				clone.publishedMoment = outcomeMoment
				postStatusCardStore.add(clone)
			end
		end
	end
	recordOutcome(p) -- inferred equivalent call

	postLifecycleSubscription.wake(userId)
end

local function handleSuccess(data)
	local record = data.record
	local momentId = record.moment.momentId
	local postStatusCardStore = GetPostStatusCardStore(false)
	if postStatusCardStore.hasHadLiveCard(momentId) then
		hideToastFor(data, "live_card_shown") -- inferred equivalent call
		return
	end
	local awaitingLiveCard = postStatusCardStore.isAwaitingLiveCard(momentId)
	if not awaitingLiveCard then
		logDecision(data, "shown", "no_live_card_coming") -- inferred equivalent call
	elseif
		hideToastFor(data, "live_card_coming") -- inferred equivalent call
		and FFlagMomentsHidePostOutcomeToast
		and data.matchedByCorrelationId
	then
		postStatusCardStore.markToastHiddenFor(momentId)
	end
	local feedItemId = data.outcome.feedItemId

	if
		data.matchedByCorrelationId
		and feedItemId ~= nil
		and record.publishedMoment == nil
		and record.status ~= "Moderated"
	then
		task.spawn(resolveFromOutcome, data, feedItemId)
	else
		recordOutcome(data) -- inferred equivalent call

		if
			awaitingLiveCard
			or SharedFlags.FFlagMomentsPostFeedbackListener
				and record.publishedMoment == nil
				and record.status ~= "Moderated"
		then
			postLifecycleSubscription.wake(data.userId)
		end
	end
end

local function getEndingSkipReason(data): string? -- 2 equivalent calls inferred from this helper
	local record = data.record
	if not data.matchedByCorrelationId then
		return "uncertain_match"
	elseif record.publishedMoment ~= nil then
		return "already_live"
	elseif record.status == "Moderated" then
		return "already_moderated"
	elseif GetPostStatusCardStore(false).isUploading(record.moment.momentId) then
		return "still_uploading"
	end
	return nil
end

local function makeEndingCard(data, cardType)
	if not FFlagMomentsPostFeedbackResultCards then
		return nil
	end
	local momentId = data.record.moment.momentId
	local postStatusCardStore = GetPostStatusCardStore(false)
	local cardFields
	if postStatusCardStore.isAwaitingLiveCard(momentId) then
		cardFields = postStatusCardStore.getCardFields(momentId)
	end
	if cardFields == nil then
		return nil
	end
	local clone = table.clone(cardFields)
	clone.cardType = cardType
	clone.publishedMoment = nil
	return clone
end

local function finishEnding(data, endingCard, p: string)
	local postStatusCardStore = GetPostStatusCardStore(false)
	if endingCard ~= nil then
		hideToastFor(data, p) -- inferred equivalent call
		postStatusCardStore.add(endingCard)
	else
		postStatusCardStore.stopAwaitingLiveCard(data.record.moment.momentId, nil)
		logDecision(data, "shown", "ended_without_card") -- inferred equivalent call
	end
	recordOutcome(data) -- inferred equivalent call

	postLifecycleSubscription.wake(data.userId)
end

local function handleModerated(data)
	local endingSkipReason = getEndingSkipReason(data) -- inferred equivalent call
	if endingSkipReason ~= nil then
		logDecision(data, "shown", endingSkipReason) -- inferred equivalent call
		return
	end
	local endingCard = makeEndingCard(data, "Moderated")
	local momentId = data.record.moment.momentId
	local momentsGetMomentsUserStore = MomentsGetMomentsUserStore(false)
	if not fFlagMomentsPostFeedbackFeedStatus then
		momentsGetMomentsUserStore.removePendingUserMoment(data.userId, momentId)
	elseif not momentsGetMomentsUserStore.setPendingUserMomentStatus(data.userId, momentId, "Moderated") then
		logDecision(data, "shown", "record_final") -- inferred equivalent call
		return
	end
	finishEnding(data, endingCard, "moderated_card")
end

local function handleFailed(data)
	local endingSkipReason = getEndingSkipReason(data) -- inferred equivalent call
	if endingSkipReason ~= nil then
		logDecision(data, "shown", endingSkipReason) -- inferred equivalent call
		return
	end
	local endingCard = makeEndingCard(data, "UploadFailed")
	MomentsGetMomentsUserStore(false).removePendingUserMoment(data.userId, data.record.moment.momentId)
	finishEnding(data, endingCard, "failed_card")
end

local byStatus = {
	Success = handleSuccess,
	Moderated = handleModerated,
	Failed = handleFailed,
}

local function dispatchPostOutcome(data)
	local fn = byStatus[data.outcome.status]
	if fn == nil then
		logDecision(data, "shown", "unhandled_status") -- inferred equivalent call
		return
	end

	if SharedFlags.FFlagMomentsPostFeedbackListener and data.shownElsewhere and data.matchedByCorrelationId then
		local momentId = data.record.moment.momentId
		local result2 = GetPostStatusCardStore(false).markToastSeenFor(momentId)
		result:debug(
			"event=post_outcome_toast_seen_elsewhere card={} momentId={} correlationId={}",
			result2,
			momentId,
			data.outcome.correlationId
		)
	end
	fn(data)
end

return dispatchPostOutcome