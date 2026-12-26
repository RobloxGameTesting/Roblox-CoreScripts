local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local adCampaignEligibilityUtils = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils)
local adCampaignScheduleUtils = require(BuildExperience.Components.Ads.adCampaignScheduleUtils)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local GetAdUpsellEventStore = require(BuildExperience.Stores.GetAdUpsellEventStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local useCreateAdCampaign = require(BuildExperience.Components.Ads.useCreateAdCampaign)
local useGetAdCampaignEligibility = require(BuildExperience.Components.Ads.useGetAdCampaignEligibility)
local useGetAdCampaigns = require(BuildExperience.Components.Ads.useGetAdCampaigns)
local adUpsellPublishUtils = require(script.Parent.adUpsellPublishUtils)
local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)
local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildAdUpsellPinned = require(BuildExperience.Flags.FFlagBuildAdUpsellPinned)
local FFlagBuildAdsNotificationRouting = require(parent.SharedFlags).FFlagBuildAdsNotificationRouting
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError
local useAdsCampaignDeepLink = require(BuildExperience.Components.Ads.useAdsCampaignDeepLink)

local buildAppStorageKey = game:GetEngineFeature("BuildAppStorageKey")

local BuildAppStorage = if buildAppStorageKey then require(BuildExperience.Storage.BuildAppStorage) else nil

local function useAdUpsellChatViewModel(data)
	local adUpsellEventStore = GetAdUpsellEventStore(false)
	local signalState = SignalsReact.useSignalState(adUpsellEventStore.getRevision)
	local ref = React.useRef(nil)

	local current, kind = useGetAdCampaignEligibility(data.universeId, data.eligibilityStore)
	local current2 = adCampaignEligibilityUtils.freeCreditsRemaining(current)

	local usableOffer = adCampaignEligibilityUtils.isEligibleForFreePromotion(current)
		and adCampaignEligibilityUtils.hasFreeCredit(current)
		and adCampaignEligibilityUtils.hasUsableOffer(current)
	local createAdCampaign = useCreateAdCampaign(data.universeId, data.sessionId)
	local isCreatePending = createAdCampaign.isCreatePending
	local isAdCampaignSheetOpen, setIsAdCampaignSheetOpen = React.useState(false)

	local state, setState = React.useState(nil)
	local isAdCampaignCreatedToastVisible, setIsAdCampaignCreatedToastVisible = React.useState(false)

	local ref2 = React.useRef(nil)

	local state2, setState2 = React.useState(false)
	local ref3 = React.useRef(nil)
	local ref4
	if FFlagEnablePaidAds then
		ref4 = React.useRef(nil)
	end
	local ref5 = ref4

	local getAdCampaigns, v = useGetAdCampaigns()

	local result = React.useMemo(function()
		return if data.nowMs ~= nil then data.nowMs else DateTime.now().UnixTimestampMillis
	end, { data.nowMs or 0, getAdCampaigns or false })

	local activeCampaign = v == "Ready"
		and adCampaignScheduleUtils.hasActiveCampaign(getAdCampaigns, data.universeId, result)

	local callback = React.useCallback(
		function(p)
			setIsAdCampaignCreatedToastVisible(false)
			if not FFlagEnablePaidAds then
				createAdCampaign.clearCreateError()
			end

			setState(function(p2)
				if FFlagEnablePaidAds and createAdCampaign.hasCreateError and p2 ~= nil then
					return p2
				end
				return adCampaignEligibilityUtils.campaignSheetTerms(
					p,
					DateTime.now().UnixTimestampMillis
				)
			end)
			setIsAdCampaignSheetOpen(true)
		end,
		{
			createAdCampaign.clearCreateError,
			createAdCampaign.hasCreateError,
		}
	)

	local adsCampaignDeepLink
	if FFlagBuildAdUpsell then
		adsCampaignDeepLink = useAdsCampaignDeepLink({
			universeId = data.universeId,
			sessionId = data.sessionId,
			isPageVisible = data.isPageVisible,
			eligibilityStore = data.eligibilityStore,
			canPresent = if FFlagBuildAdsNotificationRouting then not isCreatePending and not state2 else nil,

			onOpen = function(p): boolean
				if isAdCampaignSheetOpen or isCreatePending or state2 then
					return false
				end
				callback(p)
				return true
			end,
		})
	end

	local lastMessageKey = React.useMemo(function()
		return adUpsellPublishUtils.getLastMessageKey(data.messages)
	end, { data.messages })
	React.useEffect(
		function()
			setIsAdCampaignSheetOpen(false)
			setState(nil)

			setIsAdCampaignCreatedToastVisible(false)

			ref3.current = nil
			if FFlagEnablePaidAds then
				ref5.current = nil
			end
			setState2(false)
		end,
		{
			if adsCampaignDeepLink ~= nil then adsCampaignDeepLink.scopeRevision else data.universeId or 0,
			adsCampaignDeepLink == nil and data.sessionId or "",
		}
	)

	React.useEffect(
		function()
			if FFlagEnablePaidAds then
				local flag = kind == "Ready" and current ~= nil and current ~= ref5.current

				if state2 and (flag or kind == "Failed") then
					ref3.current = nil
					ref5.current = nil
					setState2(false)
				end
				return
			end

			if state2 and kind == "Ready" and current ~= nil and current2 ~= ref3.current then
				ref3.current = nil
				setState2(false)
			end
		end,
		{
			state2,
			kind,
			current,
			current2,
		}
	)

	React.useEffect(function()
		if not data.isPageVisible then
			setIsAdCampaignCreatedToastVisible(false)
			if not isCreatePending then
				setIsAdCampaignSheetOpen(false)
			end
		end
	end, { data.isPageVisible, isCreatePending })

	local ref6 = React.useRef(false)
	React.useEffect(
		function()
			local current = ref6.current
			ref6.current = isCreatePending
			if current and not isCreatePending then
				local refCurrent = ref2.current
				ref2.current = nil
				local v
				if adsCampaignDeepLink ~= nil then
					v = adsCampaignDeepLink.finishCreate()
				else
					v = refCurrent ~= nil
						and refCurrent.universeId == data.universeId
						and refCurrent.sessionId == data.sessionId
				end
				if not createAdCampaign.hasCreateError and v then
					if data.universeId ~= nil then
						adUpsellEventStore.dismissPermanently(data.universeId)
					end
					setState2(
						if FFlagEnablePaidAds then ref5.current ~= nil else ref3.current ~= nil
					)
					if data.isPageVisible then
						setIsAdCampaignSheetOpen(false)
						setIsAdCampaignCreatedToastVisible(true)
					end
				end
			end
		end,
		{
			adUpsellEventStore,
			isCreatePending,
			data.isPageVisible,
			createAdCampaign.hasCreateError,
			adsCampaignDeepLink,
			data.universeId ~= nil,
			data.universeId or 0,
			data.sessionId ~= nil,
			data.sessionId or "",
		}
	)

	local adUpsellState = React.useMemo(
		function()
			if buildAppStorageKey and data.universeId ~= nil then
				return (BuildAppStorage.getAdUpsellState(data.universeId, data.sessionId))
			end
			return nil
		end,
		{
			signalState,
			data.universeId ~= nil,
			data.universeId or 0,
			data.sessionId ~= nil,
			data.sessionId or "",
		}
	)
	local v2 = adUpsellState == nil or not adUpsellState.isAvailable or adUpsellState.dismissedPermanently
	local v3 = data.isPublic and usableOffer and not v2 and not activeCampaign and not state2

	React.useEffect(
		function()
			if adUpsellState ~= nil and not adUpsellState.isAvailable then
				adUpsellEventStore.retryStorageRead()
			end
		end,
		{
			adUpsellEventStore,
			adUpsellState ~= nil,
			adUpsellState ~= nil and adUpsellState.isAvailable or false,
		}
	)

	React.useEffect(
		function()
			if
				data.universeId == nil
				or data.sessionId == nil
				or not FFlagBuildAdUpsellPinned and lastMessageKey == nil
				or adUpsellState == nil
				or adUpsellState.pendingMilestoneCount == 0
			then
				return
			end
			adUpsellEventStore.attachPendingMilestones(
				data.universeId,
				data.sessionId,
				if FFlagBuildAdUpsellPinned then nil else lastMessageKey
			)
		end,
		{
			adUpsellEventStore,
			data.universeId,
			data.sessionId,
			lastMessageKey,
			adUpsellState ~= nil and adUpsellState.pendingMilestoneCount or 0,
		}
	)

	local adUpsellCards = {}
	local adUpsellCongratsAnchorIndex
	local messageIndex = React.useMemo(function()
		return adUpsellPublishUtils.getMessageIndexByKey(data.messages)
	end, { data.messages })
	React.useEffect(
		function()
			if FFlagBuildAdUpsellPinned then
				return
			end
			local current
			if data.universeId ~= nil and data.sessionId ~= nil then
				current = `{data.universeId}:{data.sessionId}`
			end

			if not data.isHistoryExhausted then
				ref.current = nil
			end
			if not data.isHistoryExhausted or current == nil or ref.current == current then
				return
			end
			local set = {}
			for k in messageIndex do
				set[k] = true
			end
			if adUpsellEventStore.pruneAnchors(data.universeId, data.sessionId, set) then
				ref.current = current
			end
		end,
		{
			adUpsellEventStore,
			data.isHistoryExhausted,
			data.universeId,
			data.sessionId,
			messageIndex,
			signalState,
		}
	)
	if adUpsellState ~= nil and adUpsellState.isAvailable and v3 then
		for _, anchor in adUpsellState.anchors do
			if FFlagBuildAdUpsellPinned then
				table.insert(adUpsellCards, {
					id = anchor.id,
					order = anchor.order,
					isImpressed = anchor.impressed,
				})
				local transientCongratsMessageKey = adUpsellEventStore.getTransientCongratsMessageKey(anchor.id)
				if transientCongratsMessageKey ~= nil then
					adUpsellCongratsAnchorIndex = messageIndex[transientCongratsMessageKey]
				end
			else
				local afterMessageKey = anchor.afterMessageKey
				if afterMessageKey ~= nil then
					local anchorIndex = messageIndex[afterMessageKey]
					if anchorIndex ~= nil then
						table.insert(adUpsellCards, {
							id = anchor.id,
							order = anchor.order,
							anchorIndex = anchorIndex,
							isImpressed = anchor.impressed,
						})
					end
				end
			end
		end
	end

	local onAdUpsellImpression = React.useCallback(function(p: string)
		if data.universeId == nil or data.sessionId == nil then
			return
		end
		if adUpsellEventStore.markAnchorImpressed(data.universeId, data.sessionId, p) then
			sendBuildExperienceEvent("AD_UPSELL_IMPRESSION", {
				universeId = data.universeId,
				conversationId = data.sessionId,
			})
		end
	end, { adUpsellEventStore, data.universeId or 0, data.sessionId or "" })

	local onAdUpsellCreate = React.useCallback(
		function()
			if not data.isPageVisible then
				return
			end
			if FFlagBuildAdUpsell and not createAdCampaign.hasCreateError then
				adsCampaignDeepLink.clearPresentedRequest()
			end
			sendBuildExperienceEvent("AD_UPSELL_CREATE_CLICK", {
				universeId = data.universeId,
				conversationId = data.sessionId,
			})
			callback(current)
		end,
		{
			data.isPageVisible,
			data.universeId or 0,
			data.sessionId or "",
			current,
			callback,
			createAdCampaign.hasCreateError,
			adsCampaignDeepLink,
		}
	)

	local onAdCampaignSheetClose = React.useCallback(
		function()
			setIsAdCampaignSheetOpen(false)
			if FFlagBuildAdUpsell then
				adsCampaignDeepLink.clearPresentedRequest()
			end
			if FFlagEnablePaidAds then
				if FFlagBuildAdsFundedNotCreatedError then
					createAdCampaign.dismissCreateError()
				else
					createAdCampaign.clearCreateError()
				end
			end
		end,
		{
			createAdCampaign.clearCreateError,
			createAdCampaign.dismissCreateError,
			adsCampaignDeepLink,
		}
	)

	local onAdCampaignSheetCreate = React.useCallback(
		function(p)
			local presentedRequestId = if FFlagBuildAdUpsell then adsCampaignDeepLink.getPresentedRequestId() else nil

			local v = { universeId = data.universeId, conversationId = data.sessionId }
			if presentedRequestId ~= nil then
				sendBuildExperienceEvent("AD_CAMPAIGN_DEEP_LINK_CONFIRM_CLICK", v, { requestId = presentedRequestId })
			else
				sendBuildExperienceEvent("AD_UPSELL_CREATE_CONFIRM_CLICK", v)
			end
			if adsCampaignDeepLink ~= nil then
				adsCampaignDeepLink.startCreate()
			else
				ref2.current = {
					universeId = data.universeId,
					sessionId = data.sessionId,
				}
			end

			ref3.current = current2
			if FFlagEnablePaidAds then
				ref5.current = current
			end
			createAdCampaign.createCampaign(if FFlagEnablePaidAds then p else nil)
		end,
		{
			data.universeId or 0,
			data.sessionId or "",
			current2,
			current,
			createAdCampaign.createCampaign,
			adsCampaignDeepLink,
		}
	)

	local onAdCampaignCreatedToastDismiss = React.useCallback(function()
		setIsAdCampaignCreatedToastVisible(false)
	end, {})

	local onAdUpsellDismiss = React.useCallback(function()
		if data.universeId == nil then
			return
		end
		adUpsellEventStore.dismissPermanently(data.universeId)
		sendBuildExperienceEvent("AD_UPSELL_DISMISS_CLICK", {
			universeId = data.universeId,
			conversationId = data.sessionId,
		})
	end, { adUpsellEventStore, data.universeId or 0, data.sessionId or "" })

	local adCampaignRunEndTimeMs
	if state ~= nil and state.durationDays ~= nil then
		adCampaignRunEndTimeMs = adCampaignScheduleUtils.campaignEndMs(state.runStartMs, state.durationDays)
	end

	return {
		adUpsellCards = adUpsellCards,
		adUpsellCongratsAnchorIndex = adUpsellCongratsAnchorIndex,
		adUpsellFreePromotionsRemaining = current2,
		isAdUpsellCreatePending = isCreatePending,
		isAdCampaignSheetOpen = isAdCampaignSheetOpen,
		hasAdCampaignCreateError = createAdCampaign.hasCreateError,
		adCampaignCreateErrorKind = createAdCampaign.createErrorKind,
		adCampaignAttemptedOption = if FFlagBuildAdsFundedNotCreatedError then createAdCampaign.attemptedOption else nil,

		adCampaignDurationDays = if state ~= nil then state.durationDays else nil,
		adCampaignEstimatedPriceRobux = if state ~= nil then state.estimatedPriceRobux else nil,
		adCampaignOffers = if state ~= nil then state.campaignOffers else nil,
		adCampaignRunStartTimeMs = if state ~= nil then state.runStartMs else nil,
		adCampaignRunEndTimeMs = adCampaignRunEndTimeMs,
		isAdCampaignCreatedToastVisible = isAdCampaignCreatedToastVisible,
		onAdCampaignCreatedToastDismiss = onAdCampaignCreatedToastDismiss,
		onAdUpsellCreate = onAdUpsellCreate,
		onAdUpsellDismiss = onAdUpsellDismiss,
		onAdUpsellImpression = onAdUpsellImpression,
		onAdCampaignSheetClose = onAdCampaignSheetClose,
		onAdCampaignSheetCreate = onAdCampaignSheetCreate,
	}
end

return useAdUpsellChatViewModel