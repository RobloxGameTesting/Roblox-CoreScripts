local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)

local useLocalization = Localization.Hooks.useLocalization

local MomentsCreation = require(parent.MomentsCreation)
local SharedFlags = require(parent.SharedFlags)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)
local publishMomentWithUpload = MomentsCreation.publishMomentWithUpload
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration
local GetFFlagMomentsUseUploadPostAsync = MomentsCommon.Flags.GetFFlagMomentsUseUploadPostAsync
local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local logMomentsLayerExposure = MomentsCommon.Utils.logMomentsLayerExposure
local generateMomentText = require(Moments.generateMomentText)
local momentGeneratedTextFeedback = require(Moments.Feedback.momentGeneratedTextFeedback)
local refreshOwnMomentsAfterPublish = require(Moments.Upload.refreshOwnMomentsAfterPublish)
local setPublishedMomentOnUploadStore = require(Moments.Upload.setPublishedMomentOnUploadStore)
local postLifecycleSubscription = require(Moments.Upload.postLifecycleSubscription)
local createPublishedPostResolver = require(Moments.Upload.createPublishedPostResolver)
local FFlagMomentsHydratePublishedFeedItem = require(Moments.Flags.FFlagMomentsHydratePublishedFeedItem)
local FFlagMomentsPostFeedbackIxpEnabled = require(Moments.Flags.FFlagMomentsPostFeedbackIxpEnabled)
local FStringMomentsPostFeedbackIxpLayer = require(Moments.Flags.FStringMomentsPostFeedbackIxpLayer)
local makePostFeedbackEventFields = require(Moments.Analytics.makePostFeedbackEventFields)
local FFlagMomentsPostFeedback = SharedFlags.FFlagMomentsPostFeedback

local FFlagMomentsRefreshOwnMomentsAfterPublish = SharedFlags.FFlagMomentsRefreshOwnMomentsAfterPublish
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsRefreshProfileOnPostStatus = SharedFlags.FFlagMomentsRefreshProfileOnPostStatus
local FFlagMomentsResolvePublishedPostFeedItem = SharedFlags.FFlagMomentsResolvePublishedPostFeedItem
local FFlagMomentsHidePostStatusToast = SharedFlags.FFlagMomentsHidePostStatusToast
local FFlagMomentsPostFeedbackResultCards = SharedFlags.FFlagMomentsPostFeedbackResultCards
local FFlagMomentsPostFeedbackPostingSnackbar = SharedFlags.FFlagMomentsPostFeedbackPostingSnackbar
local FFlagMomentsPostFeedbackListener = SharedFlags.FFlagMomentsPostFeedbackListener

game:DefineFastInt("MomentsPendingMomentTtlSeconds", 300)

game:DefineFastInt("MomentsPendingCorrelatedMomentTtlSeconds", 720)

local GetUploadStore = require(Moments.Stores.GetUploadStore)
local GetPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore)
local createPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore.createPostStatusCardStore)
local GetToastStore = require(Moments.Stores.GetToastStore)
local createToastStore = require(Moments.Stores.GetToastStore.createToastStore)

local isStudio = require(parent.MomentsCommon.isStudio)
local getLocalUserId = require(Moments.Utils.getLocalUserId)
local usePostFeedbackStrings = require(Moments.Components.PostFeedback.usePostFeedbackStrings)

local result = require(parent.Loggers).Logger:new("Moments.Upload")

local options = {
	publishingTitle = "Feature.Moments.Label.RodeoPublishingTitle",
	publishingBody = "Feature.Moments.Label.PublishingRodeoBody",
	publishedTitle = "Feature.Moments.Label.MomentPublishedTitle",
	publishedBody = "Feature.Moments.Label.MomentPublishedBody",
	failedTitle = "Feature.Moments.Label.MomentFailedToPostTitle",
	failedBody = "Feature.Moments.Label.MomentFailedToPostBody",
	removedTitle = "Feature.Moments.Title.MomentRemoved",
	removedBody = "Feature.Moments.Label.PostRemovedBody",
	uploadQuotaReachedBody = "Feature.Moments.Description.TooManyUploads",
	generateInProgressTitle = "Feature.Moments.Label.TextGenerateInProgressTitle",
	generateInProgressBody = "Feature.Moments.Label.TextGenerateInProgressBody",
	generatedTitle = "Feature.Moments.Label.TextGeneratedTitle",
	generatedBody = "Feature.Moments.Label.TextGeneratedBody",
	generateFailedTitle = "Feature.Moments.Label.TextGenerationFailedTitle",
	generateFailedBody = "Feature.Moments.Label.TextGenerationFailedBody",
	generateFilteredTitle = "Feature.Moments.Label.TextGenerationFilteredTitle",
	generateFilteredBody = "Feature.Moments.Label.TextGenerationFilteredBody",
	generateOverrideTitle = "Feature.Moments.Label.TextGenerateOverrideTitle",
	generateOverrideBody = "Feature.Moments.Label.TextGenerateOverrideBody",
}

local studio = isStudio()
local MomentStatus = MomentsTypes.Enums.MomentStatus

local function makeUploadedMomentItem(assetId: number, sound, edits, description: string, p: number?)
	local momentId = tostring(assetId)
	local localPlayer = Players.LocalPlayer
	return {
		assetId = assetId,
		creatorId = if localPlayer ~= nil then localPlayer.UserId else 0,
		metadata = {
			assetTotalDuration = if sound.CaptureType == Enum.CaptureType.Screenshot
				then MomentsCreation.Constants.ScreenshotMusicDuration
				elseif p ~= nil and p > 0 then p
				else sound.TimeLength,
			captureType = sound.CaptureType,
			description = description,
			edits = edits,
			placeId = sound.SourcePlaceId,
			universeId = sound.SourceUniverseId,
		},
		momentId = momentId,
		recommendationMetadata = {},
		status = MomentStatus.Public,
	}
end

local function makePendingMomentItem(sound, edits, description: string, resolvedTimeLength: number?) -- 1 equivalent call inferred from this helper
	local uploadedMomentItem = makeUploadedMomentItem(0, sound, edits, description, resolvedTimeLength)
	uploadedMomentItem.momentId = HttpService:GenerateGUID(false)
	uploadedMomentItem.status = MomentStatus.Pending

	local success, result = pcall(Content.fromObject, sound)
	if success then
		uploadedMomentItem.localContent = result
	end
	return uploadedMomentItem
end

local function isPendingMomentModerated(currentLocalUserId: number, momentId: string): boolean
	local pendingUserMoment = MomentsGetMomentsUserStore(false).getPendingUserMoments(false)[currentLocalUserId]
	if pendingUserMoment == nil then
		return false
	end
	for _, v in pendingUserMoment do
		if v.moment.momentId == momentId then
			return v.status == "Moderated"
		end
	end
	return false
end

local function isModerationFailure(failed): boolean -- 1 equivalent call inferred from this helper
	return failed == "Moderated" or failed == tostring(Enum.UploadCaptureResult.CaptureModerated)
end

local function setPublishedPostOnUploadStore(p, p2, value: string?, callback, callback2)
	local resolved = p.resolve(
		value,
		if FFlagMomentsPostFeedbackListener then function()
			if p.isCurrent() then
				p2.reset()
			end
		end else nil
	)

	if callback ~= nil and resolved ~= nil then
		callback(resolved)
	end
	if callback2 ~= nil and resolved == nil then
		callback2()
	end

	if not p.isCurrent() then
		return
	end
	if FFlagMomentsOptimisticProfilePending and value ~= nil then
		p2.reset()
		return
	end
	if resolved ~= nil then
		p2.setSuccess(resolved)
	else
		p2.reset()
	end
end

local function makeUploadStore(
	uploadStore,
	sound,
	edits,
	description: string,
	resolvedTimeLength: number?,
	creationSessionId: string?,
	postFeedback: boolean?,
	logsPostFeedbackExposure: boolean?
)
	local publishedPostResolver = if FFlagMomentsResolvePublishedPostFeedItem and GetFFlagMomentsUseUploadPostAsync()
		then createPublishedPostResolver({
			captureType = sound.CaptureType,
			description = description,
			edits = edits,
			placeId = sound.SourcePlaceId,
		})
		else nil

	local momentId
	local currentLocalUserId
	local localContent
	local startedAtClock = 0
	local currentPostingSnackbarId
	local result2 = false

	local function makePostStatusCard(id: string, cardType, publishedMoment) -- 3 equivalent calls inferred from this helper
		return {
			id = id,
			cardType = cardType,
			localContent = localContent,
			publishedMoment = publishedMoment,
			captureType = sound.CaptureType,
			creationSessionId = creationSessionId,
			localId = if sound.LocalId ~= nil then tostring(sound.LocalId) else nil,
			startedAtClock = startedAtClock,
		}
	end

	local function dismissPostingSnackbar() -- 2 equivalent calls inferred from this helper
		if currentPostingSnackbarId ~= nil then
			GetToastStore(false).dismissToast(currentPostingSnackbarId)
			currentPostingSnackbarId = nil
		end
	end

	local function addPostStatusCard(cardType, publishedMoment) -- 2 equivalent calls inferred from this helper
		if momentId == nil then
			return
		end
		GetPostStatusCardStore(false).add(makePostStatusCard(momentId, cardType, publishedMoment)) -- inferred equivalent call
		dismissPostingSnackbar() -- inferred equivalent call
	end

	local function stopAwaitingLiveCard()
		if momentId == nil then
			return
		end
		local pendingMomentModerated = currentLocalUserId ~= nil
			and isPendingMomentModerated(currentLocalUserId, momentId)
		local postStatusCardStore = GetPostStatusCardStore(false)
		postStatusCardStore.stopAwaitingLiveCard(
			momentId,
			if pendingMomentModerated then nil else makePostStatusCard(momentId, "Live") -- inferred equivalent call
		)

		if
			postStatusCardStore.hasHadLiveCard(momentId)
			or FFlagMomentsPostFeedbackListener and postStatusCardStore.hasHadCard(momentId)
		then
			dismissPostingSnackbar() -- inferred equivalent call
		end
	end

	return {
		setUploading = if FFlagMomentsRefreshProfileOnPostStatus or publishedPostResolver ~= nil
			then function()
				if
					FFlagMomentsRefreshProfileOnPostStatus
					or FFlagMomentsOptimisticProfilePending and publishedPostResolver ~= nil
				then
					postLifecycleSubscription.subscribe()
				end
				if publishedPostResolver ~= nil then
					publishedPostResolver.captureSnapshot()
				end
				uploadStore.setUploading()

				if FFlagMomentsOptimisticProfilePending and publishedPostResolver ~= nil and momentId == nil then
					local localUserId = getLocalUserId()
					if localUserId ~= nil then
						local pendingMomentItem = makePendingMomentItem(sound, edits, description, resolvedTimeLength) -- inferred equivalent call
						momentId = pendingMomentItem.momentId
						currentLocalUserId = localUserId

						if FFlagMomentsPostFeedbackIxpEnabled and logsPostFeedbackExposure then
							logMomentsLayerExposure(FStringMomentsPostFeedbackIxpLayer)
						end
						local now = if FFlagMomentsPostFeedback then os.clock() else nil
						MomentsGetMomentsUserStore(false).prependPendingUserMoment(
							localUserId,
							pendingMomentItem,
							now
						)
						if FFlagMomentsPostFeedback then
							result:debug("event=pending_moment_added momentId={}", pendingMomentItem.momentId)
							localContent = pendingMomentItem.localContent
							startedAtClock = now or os.clock()
						end

						if (FFlagMomentsHidePostStatusToast or FFlagMomentsPostFeedbackListener) and postFeedback then
							GetPostStatusCardStore(false).markUploading(pendingMomentItem.momentId)
						end
					end
				end
			end
			else uploadStore.setUploading,
		setFailed = if FFlagMomentsOptimisticProfilePending and publishedPostResolver ~= nil
			then function(failed)
				if currentLocalUserId ~= nil and momentId ~= nil then
					MomentsGetMomentsUserStore(false).removePendingUserMoment(currentLocalUserId, momentId)
				end

				if FFlagMomentsPostFeedbackResultCards and postFeedback and not isModerationFailure(failed) then -- inferred equivalent call
					addPostStatusCard("UploadFailed") -- inferred equivalent call
				end

				if
					(FFlagMomentsHidePostStatusToast or FFlagMomentsPostFeedbackListener)
					and postFeedback
					and momentId ~= nil
				then
					GetPostStatusCardStore(false).stopAwaitingLiveCard(momentId, nil)
				end
				if publishedPostResolver.isCurrent() then
					uploadStore.setFailed(failed)
				end
			end
			else uploadStore.setFailed,
		setSuccess = function(success)
			if type(success) ~= "number" then
				if
					(FFlagMomentsHidePostStatusToast or FFlagMomentsPostFeedbackListener)
					and postFeedback
					and momentId ~= nil
				then
					GetPostStatusCardStore(false).stopAwaitingLiveCard(momentId, nil)
				end
				uploadStore.setSuccess(success)
				return
			end

			if FFlagMomentsOptimisticProfilePending and currentLocalUserId ~= nil and momentId ~= nil then
				local currentLocalUserId2, currentMomentId = currentLocalUserId, momentId

				if (FFlagMomentsHidePostStatusToast or FFlagMomentsPostFeedbackListener) and postFeedback then
					GetPostStatusCardStore(false).awaitLiveCard(currentMomentId)

					if FFlagMomentsPostFeedbackListener then
						GetPostStatusCardStore(false).setCardFields(makePostStatusCard(currentMomentId, "Live")) -- inferred equivalent call
					end
				end

				local momentTtlSeconds
				if FFlagMomentsPostFeedbackListener and result2 then
					momentTtlSeconds = game:GetFastInt("MomentsPendingCorrelatedMomentTtlSeconds")
				else
					momentTtlSeconds = game:GetFastInt("MomentsPendingMomentTtlSeconds")
				end

				task.delay(momentTtlSeconds, function()
					if FFlagMomentsPostFeedback and isPendingMomentModerated(currentLocalUserId2, currentMomentId) then
						result:debug("event=pending_moment_ttl_skipped momentId={} reason=moderated", currentMomentId)
						return
					end
					if FFlagMomentsPostFeedback then
						result:debug("event=pending_moment_ttl_expired momentId={}", currentMomentId)
					end

					if (FFlagMomentsHidePostStatusToast or FFlagMomentsPostFeedbackListener) and postFeedback then
						stopAwaitingLiveCard()
					end
					local momentsGetMomentsUserStore = MomentsGetMomentsUserStore(false)
					momentsGetMomentsUserStore.removePendingUserMoment(currentLocalUserId2, currentMomentId)
					momentsGetMomentsUserStore.invalidateUser(currentLocalUserId2)
				end)
			end

			if publishedPostResolver ~= nil then
				task.spawn(
					setPublishedPostOnUploadStore,
					publishedPostResolver,
					uploadStore,
					momentId,
					if FFlagMomentsPostFeedbackResultCards and postFeedback then function(publishedMoment)
						addPostStatusCard("Live", publishedMoment) -- inferred equivalent call
					end else nil,
					if (FFlagMomentsHidePostStatusToast or FFlagMomentsPostFeedbackListener) and postFeedback then stopAwaitingLiveCard else nil
				)

				return
			end

			if FFlagMomentsHydratePublishedFeedItem then
				task.spawn(setPublishedMomentOnUploadStore, success, uploadStore)
				return
			end
			uploadStore.setSuccess(makeUploadedMomentItem(success, sound, edits, description, resolvedTimeLength))

			if FFlagMomentsRefreshOwnMomentsAfterPublish then
				task.spawn(refreshOwnMomentsAfterPublish, success)
			end
		end,

		setCorrelationId = if FFlagMomentsPostFeedbackListener
			then function(p: string)
				if currentLocalUserId == nil or momentId == nil then
					return
				end
				result2 = MomentsGetMomentsUserStore(false).setPendingUserMomentCorrelationId(
					currentLocalUserId,
					momentId,
					p
				)
				result:debug(
					"event=pending_moment_correlated momentId={} correlationId={}",
					momentId,
					p
				)
			end
			else nil,

		hasPendingRecord = function(): boolean
			return momentId ~= nil
		end,
		setPostingSnackbarId = function(postingSnackbarId: number)
			currentPostingSnackbarId = postingSnackbarId
		end,
	}
end

local function makePostFeedbackToastStore(
	toastStore,
	hasPendingRecord,
	setPostingSnackbarId,
	publishingTitle: string,
	failedTitle: string,
	failedBody: string,
	title: string?,
	postFeedbackEventFields
) -- 1 equivalent call inferred from this helper
	local clone = table.clone(toastStore)
	function clone.triggerToast(p)
		if title ~= nil and p.title == publishingTitle and hasPendingRecord() then
			local result = toastStore.triggerToast({
				title = title,
				text = "",
				variant = "snackbar",
				placement = "bottom",
			})
			setPostingSnackbarId(result)
			fireAnalyticsEvent(EventNames.MomentPostSnackbarShown, postFeedbackEventFields)
			return result
		end

		if
			FFlagMomentsPostFeedbackResultCards
			and p.title == failedTitle
			and p.text == failedBody
			and hasPendingRecord()
		then
			return 0
		end

		return toastStore.triggerToast(p)
	end
	return clone
end

local function useUploadHost(data)
	local onExit = data.onExit
	local captureSource = data.captureSource

	local postFeedback = if FFlagMomentsPostFeedback then data.postFeedback == true else nil
	local logsPostFeedbackExposure =
		if FFlagMomentsPostFeedbackIxpEnabled then data.logsPostFeedbackExposure == true else nil

	local localizations = useLocalization(options)

	local postingSnackbar =
		if FFlagMomentsPostFeedbackPostingSnackbar then usePostFeedbackStrings().postingSnackbar else nil

	local ref
	if GetFFlagEnableMomentTextGeneration() then
		ref = React.useRef({})
	end

	local result = React.useMemo(function()
		local uploadStore = GetUploadStore(false)
		local toastStore = GetToastStore(false)

		local fFlagEnableMomentTextGeneration = GetFFlagEnableMomentTextGeneration()

		local function triggerGenerationToast(text) -- 5 equivalent calls inferred from this helper
			local result = toastStore.triggerToast(text)
			if ref ~= nil then
				table.insert(ref.current, result)
			end
		end

		return {
			exitCreationFlow = onExit,
			captureSource = captureSource,
			generateMomentText = if fFlagEnableMomentTextGeneration then generateMomentText else nil,
			momentGeneratedTextFeedback = if fFlagEnableMomentTextGeneration then momentGeneratedTextFeedback else nil,
			onGenerateTextManualEditBlocked = if fFlagEnableMomentTextGeneration
				then function()
					triggerGenerationToast({ -- inferred equivalent call
						title = localizations.generateInProgressTitle,
						text = localizations.generateInProgressBody,
					})
				end
				else nil,

			onGenerateTextSuccess = if fFlagEnableMomentTextGeneration
				then function()
					triggerGenerationToast({ title = localizations.generatedTitle, text = localizations.generatedBody }) -- inferred equivalent call
				end
				else nil,

			onGenerateTextFailure = if fFlagEnableMomentTextGeneration
				then function()
					triggerGenerationToast({ -- inferred equivalent call
						title = localizations.generateFailedTitle,
						text = localizations.generateFailedBody,
					})
				end
				else nil,

			onGenerateTextFiltered = if fFlagEnableMomentTextGeneration
				then function()
					triggerGenerationToast({ -- inferred equivalent call
						title = localizations.generateFilteredTitle,
						text = localizations.generateFilteredBody,
					})
				end
				else nil,

			onGenerateTextWillReplaceInput = if fFlagEnableMomentTextGeneration
				then function()
					triggerGenerationToast({ -- inferred equivalent call
						title = localizations.generateOverrideTitle,
						text = localizations.generateOverrideBody,
					})
				end
				else nil,

			dismissGenerationToasts = if fFlagEnableMomentTextGeneration
				then function()
					if ref ~= nil then
						for _, v in ref.current do
							toastStore.dismissToast(v)
						end
						ref.current = {}
					end
				end
				else nil,

			isTextFiltered = MomentsCreation.isTextFiltered,
			createMoment = if studio
				then function(_, _, p: string, _: string?, _: number?)
					print(`[moments-creation] dev publish (not uploaded): "{p}"`)
				end
				else function(
					sound,
					edits,
					description: string,
					creationSessionId: string?,
					resolvedTimeLength: number?,
					commentsEnabled: boolean?
				)
					local uploadStore2 = makeUploadStore(
						uploadStore,
						sound,
						edits,
						description,
						resolvedTimeLength,
						creationSessionId,
						if FFlagMomentsPostFeedbackResultCards then postFeedback else nil,
						if FFlagMomentsPostFeedbackIxpEnabled then logsPostFeedbackExposure else nil
					)
					publishMomentWithUpload(sound, edits, description, {
						localizations = localizations,
						uploadStore = uploadStore2,
						toastStore = if postFeedback and (postingSnackbar ~= nil or FFlagMomentsPostFeedbackResultCards)
							then makePostFeedbackToastStore( -- inferred equivalent call
								toastStore,
								uploadStore2.hasPendingRecord,
								uploadStore2.setPostingSnackbarId,
								localizations.publishingTitle,
								localizations.failedTitle,
								localizations.failedBody,
								postingSnackbar,
								makePostFeedbackEventFields({
									creationSessionId = creationSessionId,
									localId = if sound.LocalId ~= nil then tostring(sound.LocalId) else nil,
									captureType = sound.CaptureType,
								})
							)
							else toastStore,

						creationSessionId = creationSessionId,
						resolvedTimeLength = resolvedTimeLength,
						commentsEnabled = commentsEnabled,
					})
				end,
		}
	end, { onExit, captureSource, localizations, postingSnackbar, postFeedback, logsPostFeedbackExposure })

	return result
end

return useUploadHost