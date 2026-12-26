local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Signals = require(parent.Signals)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local FFlagBuildAdUpsellPinned = require(BuildExperience.Flags.FFlagBuildAdUpsellPinned)
local getAdUpsellEligibility = require(BuildExperience.Components.Ads.getAdUpsellEligibility)
local observeAdUpsellEligibility = require(BuildExperience.Components.Ads.observeAdUpsellEligibility)
local GameConfigurationLabels = require(BuildExperience.utils.GameConfigurationLabels)

local buildAppStorageKey = game:GetEngineFeature("BuildAppStorageKey")
local BuildAppStorage = if buildAppStorageKey then require(BuildExperience.Storage.BuildAppStorage) else nil
local createAdCampaignCardStorage = require(BuildExperience.Storage.createAdCampaignCardStorage)

local function defaultDependencies()
	if not buildAppStorageKey then
		return nil
	end
	return {
		getAdCampaignCardStorage =
			if FFlagBuildAgentAdCampaignCard then BuildAppStorage.getAdCampaignCardStorage else nil,

		recordCompletedTurn = BuildAppStorage.recordAdUpsellCompletedTurn,
		recordPublish = BuildAppStorage.recordAdUpsellPublish,
		attachPendingMilestones = BuildAppStorage.attachPendingAdUpsellMilestones,
		pruneAnchors = BuildAppStorage.pruneAdUpsellAnchors,
		markAnchorImpressed = BuildAppStorage.markAdUpsellAnchorImpressed,
		dismissPermanently = BuildAppStorage.markAdUpsellDismissedPermanently,
		isDismissedPermanently = function(universeId: number)
			local adUpsellState = BuildAppStorage.getAdUpsellState(universeId, nil)
			return adUpsellState.isAvailable and adUpsellState.dismissedPermanently
		end,
		retryStorageRead = BuildAppStorage.retryAdUpsellRead,
		refreshSummary = function(p: number)
			return UniverseConfiguration.getUniverseConfigurationStore().refreshSummary(p)
		end,
		getAudience = function(p)
			return GameConfigurationLabels.getAudience(p)
		end,
		publicAudience = UniverseConfiguration.PrivacyType.Public,
		getEligibility = getAdUpsellEligibility,
		observeEligibility = observeAdUpsellEligibility,
		scheduleRetry = function(duration: number, callback): thread
			return task.delay(duration, callback)
		end,
		cancelRetry = function(thread: thread)
			task.cancel(thread)
		end,
	}
end

local function hasSuccessfulPublish(turnState): boolean -- 1 equivalent call inferred from this helper
	return CreatorAgentChat.PublishToolUtils.getLatestSuccessfulResult(turnState, {
		parseDirectText = true,
	}) ~= nil
end

local function createAdUpsellEventStore(p)
	local v = p or defaultDependencies()
	local signal, fn = Signals.createSignal(0)
	local signal2, fn2 = Signals.createSignal(0)
	local states = {}
	local list = {}
	local afterMessageKeysById = {}
	local result
	local valuesByKey = {}
	local count = 0

	local fn3

	local function bumpRevision() -- 7 equivalent calls inferred from this helper
		fn(function(x)
			return x + 1
		end)
	end

	local function getCardStorage() -- 7 equivalent calls inferred from this helper
		return if v ~= nil then v.getAdCampaignCardStorage() else nil
	end

	local function bumpAdCampaignRevision() -- 1 equivalent call inferred from this helper
		fn2(function(x)
			return x + 1
		end)
		bumpRevision() -- inferred equivalent call
	end

	local function recordCardMutation(confirm: boolean, flag: boolean, pendingWrites: boolean): (boolean, boolean) -- 5 equivalent calls inferred from this helper
		if flag or confirm and pendingWrites then
			bumpAdCampaignRevision() -- inferred equivalent call
		end
		return confirm, flag
	end

	local function disposeEligibilitySubscription(key: string) -- 4 equivalent calls inferred from this helper
		local value = valuesByKey[key]
		if value == nil then
			return
		end

		valuesByKey[key] = nil
		value()
	end

	local function removePending(key: string) -- 2 equivalent calls inferred from this helper
		if states[key] == nil then
			return
		end
		disposeEligibilitySubscription(key) -- inferred equivalent call
		states[key] = nil
		local index = table.find(list, key)
		if index ~= nil then
			table.remove(list, index)
		end
	end

	local function retainPending(state)
		local state2 = states[state.id]
		if state2 ~= nil then
			return state2
		end
		states[state.id] = state
		table.insert(list, state.id)
		while #list > 50 do
			local v = table.remove(list, 1)
			if v ~= nil then
				disposeEligibilitySubscription(v) -- inferred equivalent call

				states[v] = nil
			end
		end
		return state
	end

	local function canRetryAutomatically(data): boolean -- 2 equivalent calls inferred from this helper
		if data.isAwaitingEligibility then
			return false
		end
		if data.requiresAudienceVerification and data.isEligiblePublish == nil then
			return not data.isVerifyingAudience and data.audienceVerificationAttempts < 3
		end
		return data.storagePersistenceAttempts < 3
	end

	local function hasAutomaticallyRetryableEvent(): boolean -- 2 equivalent calls inferred from this helper
		for _, item in list do
			local data = states[item]
			if data ~= nil and canRetryAutomatically(data) then -- inferred equivalent call
				return true
			end
		end
		return false
	end

	local function fn4()
		if v == nil or result ~= nil or not hasAutomaticallyRetryableEvent() then -- inferred equivalent call
			return
		end
		local thisCount = count
		result = v.scheduleRetry(1, function()
			result = nil
			if count ~= thisCount then
				return
			end
			local clone = table.clone(list)
			for _, key in clone do
				local state = states[key]
				if state ~= nil and canRetryAutomatically(state) then -- inferred equivalent call
					fn3(state)
				end
			end

			if hasAutomaticallyRetryableEvent() then -- inferred equivalent call
				fn4()
			end
		end)
	end

	local function persistEvent(state)
		if v == nil then
			return
		end
		local v2 = {
			universeId = state.universeId,
			sessionId = state.sessionId,
			eventId = state.id,
			afterMessageKey = state.afterMessageKey,
			isEligiblePublish = state.isEligiblePublish == true,
		}

		local v3, v4

		if state.isCompletedTurn then
			v3, v4 = v.recordCompletedTurn(v2)
		else
			v3, v4 = v.recordPublish(v2)
		end
		if v4 then
			if FFlagBuildAdUpsellPinned and state.afterMessageKey ~= nil then
				afterMessageKeysById[state.id] = state.afterMessageKey
			end
			bumpRevision() -- inferred equivalent call
		end
		if v3 or v4 then
			removePending(state.id) -- inferred equivalent call
		else
			state.storagePersistenceAttempts += 1
			if state.storagePersistenceAttempts < 3 then
				fn4()
			end
		end
	end

	local function handleAudienceVerificationFailure(state) -- 2 equivalent calls inferred from this helper
		state.isVerifyingAudience = false
		state.audienceVerificationAttempts += 1
		if state.audienceVerificationAttempts < 3 then
			fn4()
		end
	end

	local function awaitEligibility(state, p)
		if v == nil then
			return
		end
		state.isVerifyingAudience = false
		if state.isAwaitingEligibility then
			return
		end
		state.isAwaitingEligibility = true

		local thisCount = count
		local v2
		local flag = false
		local function onEligibilityChanged()
			if count ~= thisCount or states[state.id] ~= state then
				return
			end
			local eligibility = v.getEligibility(state.universeId)
			if not eligibility.isResolved then
				return
			end
			state.isAwaitingEligibility = false
			if v2 ~= nil then
				disposeEligibilitySubscription(state.id) -- inferred equivalent call
			else
				flag = true
			end
			local audience = v.getAudience(p)
			state.isEligiblePublish = audience == v.publicAudience
				and eligibility.isEligible
				and eligibility.freePromotionsRemaining > 0
			persistEvent(state)
		end

		local fn = v.observeEligibility(state.universeId, onEligibilityChanged)
		v2 = fn
		if flag then
			fn()
			return
		end
		valuesByKey[state.id] = fn
	end

	fn3 = function(state)
		if v == nil or states[state.id] ~= state then
			return
		end
		if not state.requiresAudienceVerification or state.isEligiblePublish ~= nil then
			persistEvent(state)
			return
		end
		if state.isVerifyingAudience or state.isAwaitingEligibility then
			return
		end

		state.isVerifyingAudience = true
		local success, result = pcall(v.refreshSummary, state.universeId)
		if not success or result == nil then
			handleAudienceVerificationFailure(state) -- inferred equivalent call
		else
			local thisCount = count
			result:andThen(function(p)
				if count ~= thisCount or states[state.id] ~= state then
					return
				end

				local eligibility = v.getEligibility(state.universeId)
				if not eligibility.isResolved then
					awaitEligibility(state, p)
					return
				end
				state.isVerifyingAudience = false
				state.isEligiblePublish = v.getAudience(p) == v.publicAudience
					and eligibility.isEligible
					and eligibility.freePromotionsRemaining > 0
				persistEvent(state)
			end, function()
				if count ~= thisCount or states[state.id] ~= state then
					return
				end
				handleAudienceVerificationFailure(state) -- inferred equivalent call
			end)
		end
	end

	local function reportAssistantTurnCompleted(data)
		if v == nil or data.universeId == 0 or v.isDismissedPermanently(data.universeId) then
			return
		end
		local assistantTurnAnchorKey = chatTypes.makeAssistantTurnAnchorKey(data.sessionId, data.latestSequenceId)
		if assistantTurnAnchorKey == nil then
			return
		end
		local id = `chat:{data.universeId}:{assistantTurnAnchorKey}`
		local successfulPublish = hasSuccessfulPublish(data.turnState) -- inferred equivalent call

		local state = retainPending({
			id = id,
			universeId = data.universeId,
			sessionId = if data.sessionId ~= "" then data.sessionId else nil,
			afterMessageKey = assistantTurnAnchorKey,
			isCompletedTurn = true,
			isEligiblePublish = if successfulPublish then nil else false,
			requiresAudienceVerification = successfulPublish,
			isVerifyingAudience = false,
			isAwaitingEligibility = false,
			audienceVerificationAttempts = 0,
			storagePersistenceAttempts = 0,
		})
		fn3(state)
	end

	local function reportMenuPublish(universeId: number, kind: string?, kind2: string, flag: boolean)
		if v == nil or universeId == 0 or kind2 == "" or v.isDismissedPermanently(universeId) then
			return
		end
		local eligibility = v.getEligibility(universeId)

		local requiresAudienceVerification = flag and not eligibility.isResolved
		local state = retainPending({
			id = `menu:{universeId}:{kind2}`,
			universeId = universeId,
			sessionId = if kind ~= "" then kind else nil,
			afterMessageKey = nil,
			isCompletedTurn = false,
			isEligiblePublish = if requiresAudienceVerification
				then nil
				else flag and eligibility.isEligible and eligibility.freePromotionsRemaining > 0,
			requiresAudienceVerification = requiresAudienceVerification,
			isVerifyingAudience = false,
			isAwaitingEligibility = false,
			audienceVerificationAttempts = 0,
			storagePersistenceAttempts = 0,
		})
		fn3(state)
	end

	local function retryStorageRead()
		if FFlagBuildAgentAdCampaignCard then
			local cardStorage = getCardStorage() -- inferred equivalent call
			if cardStorage ~= nil and cardStorage.hasPendingWrites() and cardStorage.retryWrites() then
				recordCardMutation(nil, true) -- inferred equivalent call
			end
		end
		if v ~= nil and v.retryStorageRead() then
			if FFlagBuildAgentAdCampaignCard then
				recordCardMutation(nil, true) -- inferred equivalent call
			else
				bumpRevision() -- inferred equivalent call
			end

			local clone = table.clone(list)
			for _, key in clone do
				local state = states[key]
				if state ~= nil then
					state.storagePersistenceAttempts = 0
					fn3(state)
				end
			end
		end
	end

	local function attachPendingMilestones(p: number, p2: string, p3: string?)
		if v ~= nil then
			v.attachPendingMilestones(p, p2, p3)
			bumpRevision() -- inferred equivalent call
		end
	end

	local function pruneAnchors(p: number, p2: string, p3)
		if not FFlagBuildAdUpsellPinned and v ~= nil then
			local pruneAnchors2, v2 = v.pruneAnchors(p, p2, p3)
			if v2 then
				bumpRevision() -- inferred equivalent call
			end
			return pruneAnchors2
		end
		return false
	end

	local function getTransientCongratsMessageKey(key: string)
		return if FFlagBuildAdUpsellPinned then afterMessageKeysById[key] else nil
	end

	local function markAnchorImpressed(p: number, p2: string, p3: string)
		if v == nil then
			return false
		end
		local result = v.markAnchorImpressed(p, p2, p3)
		if result then
			bumpRevision() -- inferred equivalent call
		end
		return result
	end

	local function disposeAllEligibilitySubscriptions()
		local keys = {}
		for key in valuesByKey do
			table.insert(keys, key)
		end
		for _, key in keys do
			disposeEligibilitySubscription(key) -- inferred equivalent call
		end
	end

	local function dismissPermanently(universeId: number)
		if v ~= nil then
			local clone = table.clone(list)
			for _, v2 in clone do
				local state = states[v2]
				if state ~= nil and state.universeId == universeId then
					removePending(v2) -- inferred equivalent call
				end
			end
			v.dismissPermanently(universeId)
			bumpRevision() -- inferred equivalent call
		end
	end

	local function reset()
		count += 1
		if v ~= nil and result ~= nil then
			v.cancelRetry(result)
		end
		result = nil
		disposeAllEligibilitySubscriptions()
		table.clear(states)
		table.clear(list)
		if FFlagBuildAdUpsellPinned then
			table.clear(afterMessageKeysById)
		end
		fn(0)
		fn2(0)
	end

	return {
		recordAdCampaignAttempt = if FFlagBuildAgentAdCampaignCard
			then function(a, b): boolean
				local cardStorage = getCardStorage() -- inferred equivalent call
				if cardStorage == nil or not cardStorage.saveAttempt(a, b) then
					return false
				end
				recordCardMutation(nil, true) -- inferred equivalent call
				return true
			end
			else nil,

		getAdCampaignCard = if FFlagBuildAgentAdCampaignCard
			then function(a, b)
				local cardStorage = getCardStorage() -- inferred equivalent call
				if cardStorage == nil then
					return { isAvailable = false, isPersisted = false }
				end
				return cardStorage.get(a, b)
			end
			else nil,

		listAdCampaignCards = if FFlagBuildAgentAdCampaignCard
			then function(p)
				local cardStorage = getCardStorage() -- inferred equivalent call
				if cardStorage == nil then
					return { isAvailable = false, records = {} }
				end
				return cardStorage.list(p)
			end
			else nil,

		recordAdCampaignCreatedReceipt = if FFlagBuildAgentAdCampaignCard
			then function(p)
				local cardStorage = getCardStorage() -- inferred equivalent call
				if cardStorage == nil then
					return false, false
				end
				local pendingWrites = cardStorage.hasPendingWrites()
				local confirm, v = cardStorage.confirm(p)
				return recordCardMutation(confirm, v, pendingWrites)
			end
			else nil,

		retryAdCampaignCardWrites = if FFlagBuildAgentAdCampaignCard
			then function(): boolean
				local cardStorage = getCardStorage() -- inferred equivalent call
				if cardStorage == nil then
					return false
				end
				local pendingWrites = cardStorage.hasPendingWrites()
				if not cardStorage.retryWrites() then
					return false
				end
				if pendingWrites then
					recordCardMutation(nil, true) -- inferred equivalent call
				end
				return true
			end
			else nil,

		pruneAdCampaignCards = if FFlagBuildAgentAdCampaignCard
			then function(p)
				local cardStorage = getCardStorage() -- inferred equivalent call
				if cardStorage == nil then
					return false, false
				end
				local prune, v = cardStorage.prune(p)
				if v then
					recordCardMutation(nil, true) -- inferred equivalent call
				end
				return prune, v
			end
			else nil,

		getRevision = signal,
		getAdCampaignRevision = signal2,
		reportAssistantTurnCompleted = reportAssistantTurnCompleted,
		reportMenuPublish = reportMenuPublish,
		retryStorageRead = retryStorageRead,
		attachPendingMilestones = attachPendingMilestones,
		pruneAnchors = pruneAnchors,
		getTransientCongratsMessageKey = getTransientCongratsMessageKey,
		markAnchorImpressed = markAnchorImpressed,
		dismissPermanently = dismissPermanently,
		reset = reset,
	}
end

return createAdUpsellEventStore