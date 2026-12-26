local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Players = game:GetService("Players")
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local useCreateAdCampaign = require(BuildExperience.Components.Ads.useCreateAdCampaign)
local GetAdUpsellEventStore = require(BuildExperience.Stores.GetAdUpsellEventStore)
local GetAgentAdCampaignStore = require(BuildExperience.Stores.GetAgentAdCampaignStore)
local createAgentAdCampaignStore = require(BuildExperience.Stores.GetAgentAdCampaignStore.createAgentAdCampaignStore)
local AdCampaignToolCallStatus = require(parent.DataHydration.AdCampaignToolCallStatus)
local AdCampaigns = require(parent.DataHydration.AdCampaigns)
local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local createAdCampaignCardStorage = require(BuildExperience.Storage.createAdCampaignCardStorage)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local adCampaignScheduleUtils = require(BuildExperience.Components.Ads.adCampaignScheduleUtils)
local adCampaignEligibilityUtils = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils)

local FFlagBuildAgentAdCampaignRefreshEligibility = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignRefreshEligibility)

local FFlagBuildAgentAdCampaignToolCallStatusFallback = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignToolCallStatusFallback)

local function persistenceFor(adUpsellEventStore) -- 4 equivalent calls inferred from this helper
	return { get = adUpsellEventStore.getAdCampaignCard, save = adUpsellEventStore.recordAdCampaignAttempt }
end

local function hasFailedBackendAttempt(userId: number, toolCallId: string): boolean -- 2 equivalent calls inferred from this helper
	local data = AdCampaignToolCallStatus.getAdCampaignToolCallStatusStore(false).getToolCallStatus(userId, toolCallId).data(false)
	return data ~= nil and data.status == "failed"
end

local function useAgentAdCampaignChatViewModel(data, p: number?)
	local adUpsellEventStore = GetAdUpsellEventStore(false)
	local signalState = SignalsReact.useSignalState(adUpsellEventStore.getAdCampaignRevision)
	local agentAdCampaignStore = GetAgentAdCampaignStore(false)
	local signalState2 = SignalsReact.useSignalState(agentAdCampaignStore.getAttempts)
	local adCampaignsStore = AdCampaigns.getAdCampaignsStore(false)
	local signalState3 = SignalsReact.useSignalState(adCampaignsStore.getAdCampaigns().data)
	local localPlayer = Players.LocalPlayer
	local userId = p or (if localPlayer ~= nil and localPlayer.UserId > 0 then localPlayer.UserId else nil)
	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)
	local v = if state ~= nil then signalState2[state.toolCallId] else nil
	local createAdCampaign = useCreateAdCampaign(data.universeId, data.sessionId)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(DateTime.now().UnixTimestampMillis)
	local ref2 = React.useRef(true)
	local current = {
		universeId = data.universeId,
		sessionId = data.sessionId,
		isPageVisible = data.isPageVisible,
		userId = userId,
	}
	local ref3 = React.useRef(current)
	ref3.current = current
	local ref4 = React.useRef(data.isPageVisible)

	local ref5 = if FFlagBuildAgentAdCampaignRefreshEligibility then React.useRef(nil) else nil

	local ref6 = if FFlagBuildAgentAdCampaignRefreshEligibility then React.useRef(nil) else nil

	local state4
	local setState4
	if FFlagBuildAgentAdCampaignRefreshEligibility then
		state4, setState4 = React.useState(nil)

		React.useEffect(
			function()
				setState4(nil)
				return function()
					local current = ref5.current
					ref5.current = nil
					if current ~= nil and current.timer ~= nil then
						task.cancel(current.timer)
					end
				end
			end,
			{
				data.universeId,
				data.sessionId,
				data.isPageVisible,
				userId,
				ref5,
				setState4,
			}
		)
	end

	React.useEffect(function()
		ref2.current = true
		return function()
			ref2.current = false
		end
	end, {})
	React.useEffect(function()
		ref.current = nil
		setState(nil)
	end, { data.universeId, data.sessionId, userId })
	React.useEffect(function()
		if data.isPageVisible then
			adUpsellEventStore.retryAdCampaignCardWrites()
		end
	end, { data.isPageVisible, adUpsellEventStore })

	local recordsByToolCallId = React.useMemo(function()
		local recordsByToolCallId = {}
		if data.sessionId ~= nil then
			local listAdCampaignCards = adUpsellEventStore.listAdCampaignCards(data.sessionId)
			for _, record in listAdCampaignCards.records do
				if (record.userId == nil or record.userId == userId) and record.universeId == data.universeId then
					recordsByToolCallId[record.toolCallId] = record
				end
			end
		end
		return recordsByToolCallId
	end, { data.sessionId, data.universeId, adUpsellEventStore, signalState, userId })
	local records = React.useMemo(function()
		local records = {}
		for k, record in recordsByToolCallId do
			if record.campaignId ~= nil then
				records[k] = record
			end
		end
		return records
	end, { recordsByToolCallId })
	React.useEffect(function()
		if data.isPageVisible and next(records) ~= nil then
			adCampaignsStore.getAndFetchAdCampaigns()
		end
	end, { records, data.isPageVisible, adCampaignsStore })
	local result = React.useMemo(function()
		local dict = {}
		for _, v in signalState3 or {} do
			if v.targetUniverseId == tostring(data.universeId) then
				dict[v.id] = v
			end
		end
		local result = {}
		for idempotencyKey, record in records do
			local entry = dict[record.campaignId]
			if entry ~= nil then
				local startMs = adCampaignScheduleUtils.toStartMs(entry.schedule.startTime)
				if startMs > 0 and entry.schedule.durationInDays > 0 then
					result[idempotencyKey] = { startMs = startMs, durationDays = entry.schedule.durationInDays }
				end
			elseif (record.userId == nil or record.idempotencyKey ~= idempotencyKey) and record.durationDays ~= nil then
				result[idempotencyKey] = { startMs = record.createdAtMs, durationDays = record.durationDays }
			end
		end

		return result
	end, { records, signalState3, data.universeId })

	React.useEffect(function()
		local current = ref4.current
		ref4.current = data.isPageVisible
		if data.isPageVisible and not current then
			setState3(DateTime.now().UnixTimestampMillis)
		end
	end, { data.isPageVisible })
	React.useEffect(function()
		if not data.isPageVisible then
			return
		end
		local minCampaignEndExclusiveMs = math.huge
		for _, v in result do
			local campaignEndExclusiveMs = adCampaignScheduleUtils.campaignEndExclusiveMs(v.startMs, v.durationDays)
			if campaignEndExclusiveMs > state3 then
				minCampaignEndExclusiveMs = math.min(minCampaignEndExclusiveMs, campaignEndExclusiveMs)
			end
		end
		if minCampaignEndExclusiveMs == math.huge then
			return
		end
		local thread
		thread = task.delay(
			math.max(0, minCampaignEndExclusiveMs - DateTime.now().UnixTimestampMillis) / 1000,
			function()
				thread = nil
				setState3(DateTime.now().UnixTimestampMillis)
			end
		)
		return function()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { result, data.isPageVisible, state3 })

	local getCardState = React.useCallback(function(toolCallId: string)
		local record = records[toolCallId]
		if record == nil or record.campaignId == nil then
			if FFlagBuildAgentAdCampaignRefreshEligibility and state4 ~= nil and state4.toolCallId == toolCallId then
				return { eligibilityStatus = state4.status }
			end
			return nil
		end
		local entry = result[toolCallId]
		return {
			campaignId = record.campaignId,
			variant = if entry ~= nil
				then state3 >= adCampaignScheduleUtils.campaignEndExclusiveMs(entry.startMs, entry.durationDays) and "complete" or "active"
				else nil,

			campaignStartDate =
				if entry ~= nil then LocalizationStrings.formatAdCampaignSheetLocalDate(entry.startMs) else nil,

			campaignEndDate = if entry ~= nil
				then LocalizationStrings.formatAdCampaignSheetLocalDate(
					adCampaignScheduleUtils.campaignEndMs(entry.startMs, entry.durationDays)
				)
				else nil,
		}
	end, { records, result, state3, state4 })

	local isCreateDisabled = React.useCallback(function(key: string)
		if FFlagBuildAgentAdCampaignRefreshEligibility and state4 ~= nil and state4.status == "loading" then
			return true
		end
		local entry = signalState2[key]
		return not data.isPageVisible or entry ~= nil and entry.isPending
	end, { data.isPageVisible, signalState2, state4 })

	local callback = React.useCallback(
		function(data, campaignId: string, idempotencyKey: string?)
			if idempotencyKey ~= nil and idempotencyKey ~= data.idempotencyKey then
				return false
			end
			local clone = table.clone(data)
			clone.campaignId = campaignId
			clone.phase = "created"
			clone.updatedAtMs = math.max(data.updatedAtMs, DateTime.now().UnixTimestampMillis)
			local recordAdCampaignCreatedReceipt, v = adUpsellEventStore.recordAdCampaignCreatedReceipt(clone)
			if not recordAdCampaignCreatedReceipt and not v then
				return false
			end
			agentAdCampaignStore.completeDurable(data)
			local current = ref.current
			local refCurrent = ref3.current

			if
				ref2.current
				and current ~= nil
				and current.toolCallId == data.toolCallId
				and current.universeId == data.universeId
				and current.sessionId == data.sessionId
				and refCurrent.universeId == data.universeId
				and refCurrent.sessionId == data.sessionId
				and refCurrent.userId == data.userId
			then
				ref.current = nil
				setState(nil)
			end
			return v
		end,
		{ agentAdCampaignStore, adUpsellEventStore }
	)

	React.useEffect(function()
		if not FFlagBuildAgentAdCampaignToolCallStatusFallback or userId == nil then
			return
		end
		local effects = {}
		for _, record in recordsByToolCallId do
			if record.userId ~= userId or record.campaignId ~= nil then
				continue
			end
			local entry = signalState2[record.toolCallId]
			if entry ~= nil and entry.isPending then
				continue
			end
			local fetchToolCallStatus = AdCampaignToolCallStatus.getAdCampaignToolCallStatusStore(false).getAndFetchToolCallStatus(
				userId,
				record.toolCallId
			)
			table.insert(
				effects,
				Signals.createEffect(function(p)
					local data = fetchToolCallStatus.data(p)
					if
						fetchToolCallStatus.status(p) == "Ready"
						and data ~= nil
						and data.campaignId ~= nil
						and callback(record, data.campaignId)
					then
						createAdCampaign.refresh()
					end
				end)
			)
		end

		return function()
			for _, effect in effects do
				effect()
			end
		end
	end, { recordsByToolCallId, signalState2, userId, callback, createAdCampaign.refresh })

	local callback2 = React.useCallback(
		function(toolCallId: string, offers): string
			if userId == nil or ref3.current.userId ~= userId then
				return "ignored"
			end

			if
				not data.isPageVisible
				or data.universeId == nil
				or data.universeId == 0
				or data.sessionId == nil
				or toolCallId == ""
				or records[toolCallId] ~= nil
				or ref3.current.universeId ~= data.universeId
				or ref3.current.sessionId ~= data.sessionId
				or not ref3.current.isPageVisible
				or ref.current ~= nil
				or offers.feedback == nil and offers.plays == nil
			then
				return "ignored"
			end
			local record = adUpsellEventStore.getAdCampaignCard(data.sessionId, toolCallId).record
			if record ~= nil and record.universeId == data.universeId and record.campaignId ~= nil then
				return "ignored"
			end

			if not agentAdCampaignStore.restore({
				universeId = data.universeId,
				sessionId = data.sessionId,
				toolCallId = toolCallId,
				offers = offers,
				runStartTimeMs = DateTime.now().UnixTimestampMillis,
			}, userId, persistenceFor(adUpsellEventStore)) then -- inferred equivalent call
				setState2(true)
				return "failed"
			end
			setState2(false)
			local attempt = agentAdCampaignStore.getAttempts(false)[toolCallId]

			if
				FFlagBuildAgentAdCampaignRefreshEligibility
				and FFlagBuildAgentAdCampaignToolCallStatusFallback
				and attempt == nil
				and hasFailedBackendAttempt(userId, toolCallId) -- inferred equivalent call
			then
				return "failed"
			end

			if
				attempt ~= nil
				and (
					attempt.isPending
					or attempt.userId ~= userId
					or attempt.universeId ~= data.universeId
					or attempt.sessionId ~= data.sessionId
				)
			then
				return "ignored"
			end
			local retrySelection

			if attempt ~= nil then
				retrySelection = agentAdCampaignStore.getRetrySelection(attempt, DateTime.now().UnixTimestampMillis)
			else
				retrySelection = {
					universeId = data.universeId,
					sessionId = data.sessionId,
					toolCallId = toolCallId,
					offers = {
						feedback = if offers.feedback ~= nil then table.clone(offers.feedback) else nil,
						plays = if offers.plays ~= nil then table.clone(offers.plays) else nil,
					},
					runStartTimeMs = DateTime.now().UnixTimestampMillis,
				}
			end
			if FFlagBuildAgentAdCampaignRefreshEligibility and attempt ~= nil then
				local retryOffers = agentAdCampaignStore.getRetryOffers(attempt, offers)
				if retryOffers == nil then
					return "failed"
				end
				retrySelection = table.clone(retrySelection)
				retrySelection.offers = retryOffers
			end
			if FFlagBuildAgentAdCampaignRefreshEligibility then
				if attempt ~= nil and agentAdCampaignStore.canReplaceRejectedAttempt(attempt) then
					ref6.current = attempt
				else
					ref6.current = nil
				end
			end

			ref.current = retrySelection
			setState(retrySelection)
			createAdCampaign.clearCreateError()
			return "opened"
		end,
		{
			data.isPageVisible,
			data.universeId,
			data.sessionId,
			records,
			adUpsellEventStore,
			agentAdCampaignStore,
			createAdCampaign.clearCreateError,
			userId,
			setState2,
			ref6,
		}
	)

	local onOfferSelected = React.useCallback(
		function(toolCallId: string, p)
			if not FFlagBuildAgentAdCampaignRefreshEligibility then
				callback2(toolCallId, p)
				return
			end
			local current = ref3.current

			if
				not ref2.current
				or not current.isPageVisible
				or current.universeId == nil
				or current.universeId == 0
				or current.sessionId == nil
				or userId == nil
				or current.userId ~= userId
				or current.universeId ~= data.universeId
				or current.sessionId ~= data.sessionId
				or toolCallId == ""
				or ref.current ~= nil
				or ref5.current ~= nil
			then
				return
			end
			local record = adUpsellEventStore.getAdCampaignCard(current.sessionId, toolCallId).record
			local attempt = agentAdCampaignStore.getAttempts(false)[toolCallId]
			if record ~= nil and record.campaignId ~= nil or attempt ~= nil and attempt.isPending then
				return
			end
			local current2 = {}
			ref5.current = current2
			setState4({ toolCallId = toolCallId, status = "loading" })
			local function isCurrent() -- 2 equivalent calls inferred from this helper
				local refCurrent = ref3.current
				return ref2.current
					and ref5.current == current2
					and refCurrent.isPageVisible
					and refCurrent.universeId == current.universeId
					and refCurrent.sessionId == current.sessionId
					and refCurrent.userId == current.userId
			end
			current2.timer = task.delay(15, function()
				current2.timer = nil
				if isCurrent() then -- inferred equivalent call
					ref5.current = nil
					setState4({ toolCallId = toolCallId, status = "failed" })
				end
			end)
			AdCampaignEligibility.getAdCampaignEligibilityStore(false).fetchEligibility(current.universeId, function(p)
				if not isCurrent() then -- inferred equivalent call
					return
				end
				if current2.timer ~= nil then
					task.cancel(current2.timer)
					current2.timer = nil
				end
				if p == nil then
					ref5.current = nil
					setState4({ toolCallId = toolCallId, status = "failed" })
					return
				end
				local selectableOffers
				if p.cardType ~= "none" and adCampaignEligibilityUtils.canCreateCampaign(p) then
					selectableOffers = adCampaignEligibilityUtils.getSelectableOffers(p)
				end

				if selectableOffers == nil then
					ref5.current = nil
					setState4({ toolCallId = toolCallId, status = "unavailable" })
					return
				end
				local result = callback2(toolCallId, selectableOffers)
				ref5.current = nil
				setState4(
					if result == "failed" then { toolCallId = toolCallId, status = "failed" } else nil
				)
			end)
		end,
		{
			callback2,
			data.universeId,
			data.sessionId,
			userId,
			adUpsellEventStore,
			agentAdCampaignStore,
			ref5,
			setState4,
		}
	)

	local onSheetClose = React.useCallback(function()
		if not createAdCampaign.isCreatePending and state ~= nil and ref.current == state then
			ref.current = nil
			setState(nil)
		end
	end, { createAdCampaign.isCreatePending, state })

	local isPageVisible = state ~= nil
		and state.universeId == data.universeId
		and state.sessionId == data.sessionId
		and data.isPageVisible
	local onSheetCreate = React.useCallback(
		function(p)
			if userId == nil or ref3.current.userId ~= userId then
				return
			end

			if
				state == nil
				or ref.current ~= state
				or p == nil
				or not isPageVisible
				or not ref3.current.isPageVisible
				or ref3.current.universeId ~= state.universeId
				or ref3.current.sessionId ~= state.sessionId
				or createAdCampaign.isCreatePending
				or records[state.toolCallId] ~= nil
			then
				return
			end
			local v
			if p.campaignOption == "feedback" then
				v = state.offers.feedback
			else
				v = state.offers.plays
			end
			if v == nil or v.fundingType ~= p.paymentType then
				return
			end
			local attempt = agentAdCampaignStore.getAttempts(false)[state.toolCallId]
			if attempt ~= nil and attempt.isPending then
				return
			end
			if not agentAdCampaignStore.restore(state, userId, persistenceFor(adUpsellEventStore)) then -- inferred equivalent call
				setState2(true)
				return
			end
			local attempt2 = agentAdCampaignStore.getAttempts(false)[state.toolCallId]

			if
				FFlagBuildAgentAdCampaignRefreshEligibility
				and FFlagBuildAgentAdCampaignToolCallStatusFallback
				and attempt2 == nil
				and hasFailedBackendAttempt(userId, state.toolCallId) -- inferred equivalent call
			then
				ref.current = nil
				setState(nil)
				setState4({ toolCallId = state.toolCallId, status = "failed" })
				return
			end
			if attempt2 ~= nil then
				local retrySelection = agentAdCampaignStore.getRetrySelection(attempt2, state.runStartTimeMs)
				if FFlagBuildAgentAdCampaignRefreshEligibility then
					local retryOffers = agentAdCampaignStore.getRetryOffers(attempt2, state.offers)
					if retryOffers == nil then
						ref.current = nil
						setState(nil)
						setState4({ toolCallId = state.toolCallId, status = "failed" })
						return
					end
					if retryOffers[p.campaignOption] == nil then
						return
					end
					retrySelection = table.clone(retrySelection)
					retrySelection.offers = retryOffers
				end
				local v2
				if p.campaignOption == "feedback" then
					v2 = retrySelection.offers.feedback
				else
					v2 = retrySelection.offers.plays
				end

				if
					state.runStartTimeMs ~= retrySelection.runStartTimeMs
					or v2 == nil
					or v.fundingType ~= v2.fundingType
					or v.durationDays ~= v2.durationDays
					or v.priceRobux ~= v2.priceRobux
				then
					ref.current = retrySelection
					setState(retrySelection)
					setState2(false)
					return
				end
			end

			local result = agentAdCampaignStore.startDurable(state, p, userId, persistenceFor(adUpsellEventStore)) -- inferred equivalent call
			setState2(result == nil)
			if result == nil then
				return
			end
			sendBuildExperienceEvent(
				"AD_UPSELL_CREATE_CONFIRM_CLICK",
				{ universeId = state.universeId, conversationId = state.sessionId },
				{
					context = "agent_card",
					fundingType = p.paymentType,
					campaignOption = p.campaignOption,
				}
			)
			createAdCampaign.createCampaign(
				p,
				function(p, p2, p3)
					if p3 ~= nil then
						callback(agentAdCampaignStore.toRecord(result), p, p2)
					end
				end,
				if FFlagBuildAgentAdCampaignToolCallStatusFallback then state.toolCallId else nil,
				{
					idempotencyKey = result.idempotencyKey,
					onFailed = function(p)
						local result2 = agentAdCampaignStore.finishDurable(
							result,
							p,
							persistenceFor(adUpsellEventStore) -- inferred equivalent call
						)
						if result2 and FFlagBuildAgentAdCampaignToolCallStatusFallback and userId ~= nil then
							AdCampaignToolCallStatus.getAdCampaignToolCallStatusStore(false).fetchToolCallStatus(
								userId,
								result.toolCallId
							)
						end
					end,
				}
			)
		end,
		{
			state,
			agentAdCampaignStore,
			callback,
			userId,
			isPageVisible,
			records,
			createAdCampaign.isCreatePending,
			createAdCampaign.createCampaign,
			adUpsellEventStore,
			setState2,
			setState4,
		}
	)

	local offers = if state ~= nil then state.offers else nil
	if FFlagBuildAgentAdCampaignRefreshEligibility and v ~= nil and offers ~= nil and not v.isPending then
		offers = agentAdCampaignStore.getRetryOffers(v, offers) or offers
	end

	local selectedOption = if v ~= nil then v.selectedOption else nil
	local current2 = v
	if FFlagBuildAgentAdCampaignRefreshEligibility and current2 == ref6.current then
		current2 = nil
	end

	if
		FFlagBuildAgentAdCampaignRefreshEligibility
		and selectedOption ~= nil
		and offers ~= nil
		and offers[selectedOption.campaignOption] == nil
	then
		selectedOption = nil
	end

	return {
		isSheetOpen = isPageVisible,
		isCreatePending = createAdCampaign.isCreatePending or v ~= nil and v.isPending,
		hasCreateError = current2 ~= nil and not current2.isPending or state2,
		createErrorKind = if current2 ~= nil then current2.failureKind else createAdCampaign.createErrorKind,
		campaignOffers = offers,
		attemptedOption = selectedOption,
		runStartTimeMs = if state ~= nil then state.runStartTimeMs else nil,
		onOfferSelected = onOfferSelected,
		isCreateDisabled = isCreateDisabled,
		getCardState = getCardState,
		onSheetClose = onSheetClose,
		onSheetCreate = onSheetCreate,
	}
end

return useAgentAdCampaignChatViewModel