local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)
local React = require(parent.React)

local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)
local AdCampaigns = require(parent.DataHydration.AdCampaigns)
local CampaignStats = require(parent.DataHydration.CampaignStats)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)

local FFlagBuildAgentAdCampaignToolCallStatusFallback = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignToolCallStatusFallback)
local useRefreshAdsData = require(script.Parent.useRefreshAdsData)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError

local asPromise = HttpClient.asPromise
local classifyAdCampaignFailure = CreatorAgentChat.classifyAdCampaignFailure

local function useCreateAdCampaign(universeId: number?, conversationId: string?, options)
	local options2 = options or {}
	local sendEvent = options2.sendEvent or sendBuildExperienceEvent

	local isCreatePending, setIsCreatePending = React.useState(false)
	local hasCreateError, setHasCreateError = React.useState(false)
	local ref = React.useRef(nil)
	local state
	local setState
	local ref2
	local ref3
	if FFlagEnablePaidAds then
		state, setState = React.useState(nil)

		ref2 = React.useRef(nil)

		ref3 = React.useRef(false)
	end
	local state2
	local setState2
	if FFlagBuildAdsFundedNotCreatedError then
		state2, setState2 = React.useState(nil)
	end
	local setState3 = setState
	local setState4 = setState2
	local ref4 = ref2
	local ref5 = ref3

	local ref6 = React.useRef(false)
	local ref7 = React.useRef(true)

	React.useEffect(function()
		ref7.current = true
		return function()
			ref7.current = false
		end
	end, {})

	local clearCreateError = React.useCallback(function()
		setHasCreateError(false)
		if FFlagEnablePaidAds then
			setState3(nil)
		end
		if FFlagBuildAdsFundedNotCreatedError then
			setState4(nil)
		end
	end, {})
	local dismissCreateError = clearCreateError
	if FFlagBuildAdsFundedNotCreatedError then
		dismissCreateError = React.useCallback(function()
			if hasCreateError and state == "funded_not_created" then
				return
			end
			clearCreateError()
		end, { hasCreateError, state, clearCreateError })
	end

	React.useEffect(function()
		ref.current = nil
		if FFlagEnablePaidAds then
			ref4.current = nil
			ref5.current = false
		end
		clearCreateError()
	end, { universeId, clearCreateError })

	local refresh = useRefreshAdsData(universeId, {
		includeEligibility = true,
		adCampaignsStore = options2.adCampaignsStore,
		campaignStatsStore = options2.campaignStatsStore,
		adCampaignEligibilityStore = options2.adCampaignEligibilityStore,
	})

	local createCampaign = React.useCallback(
		function(p, callback, toolCallId: string?, p2)
			if universeId == nil or universeId == 0 or ref6.current then
				return
			end
			if FFlagEnablePaidAds and p == nil then
				return
			end
			if FFlagBuildAgentAdCampaignCard and p2 ~= nil then
				ref.current = p2.idempotencyKey
				ref4.current = p
			end
			local current = if FFlagEnablePaidAds then ref4.current else nil
			local flag = false
			if current ~= nil then
				flag = true
				if current.paymentType == p.paymentType then
					flag = current.campaignOption ~= p.campaignOption
				end
			end

			local current2 = FFlagEnablePaidAds and ref5.current
			if flag and not current2 then
				ref.current = nil
			end
			if ref.current == nil then
				local generateIdempotencyKey = options2.generateIdempotencyKey
				if generateIdempotencyKey ~= nil then
					ref.current = generateIdempotencyKey()
				else
					ref.current = HttpService:GenerateGUID(false)
				end
			end
			if FFlagEnablePaidAds then
				ref4.current = p
			end
			if FFlagBuildAdsFundedNotCreatedError then
				setState4(p)
			end

			ref6.current = true
			setIsCreatePending(true)
			setHasCreateError(false)

			local state = {
				universeId = universeId,
				idempotencyKey = ref.current,
			}
			if FFlagEnablePaidAds and p ~= nil then
				state.selectedOption = p
			end
			if FFlagBuildAgentAdCampaignToolCallStatusFallback and toolCallId ~= nil and toolCallId ~= "" then
				state.toolCallId = toolCallId
			end
			local createCampaignAsync = options2.createCampaignAsync or function(p)
				return asPromise(CreatorAgentChat.getCreatorAgentChatStore(false).adCampaignCreate(p))
			end

			local idempotencyKey = state.idempotencyKey
			local clone = if FFlagBuildAgentAdCampaignCard and state.selectedOption ~= nil
				then table.clone(state.selectedOption)
				else nil

			createCampaignAsync(state)
				:andThen(function(p)
					sendEvent("AD_CAMPAIGN_CREATE_SUCCESS", {
						universeId = universeId,
						conversationId = conversationId,
					}, { campaignId = p.campaignId })
					ref.current = nil
					if FFlagEnablePaidAds then
						ref4.current = nil
						ref5.current = false
					end
					refresh()
					ref6.current = false
					if ref7.current then
						setIsCreatePending(false)
						if FFlagBuildAdsFundedNotCreatedError then
							setState4(nil)
						end
					end
					if FFlagBuildAgentAdCampaignCard and callback ~= nil then
						pcall(callback, p.campaignId, idempotencyKey, clone)
					end
				end)
				:catch(function(err)
					sendEvent("AD_CAMPAIGN_CREATE_FAILURE", {
						universeId = universeId,
						conversationId = conversationId,
					}, { error = tostring(err) })

					ref6.current = false

					local kind = if FFlagEnablePaidAds then classifyAdCampaignFailure(err).kind else nil

					if FFlagEnablePaidAds and kind == "unknown" then
						ref5.current = true
					end

					if FFlagBuildAdsFundedNotCreatedError and kind == "funded_not_created" then
						ref5.current = true
					end
					if ref7.current then
						setHasCreateError(true)
						if FFlagEnablePaidAds then
							setState3(kind)
						end
						if FFlagBuildAdsFundedNotCreatedError and kind ~= "funded_not_created" then
							setState4(nil)
						end
						setIsCreatePending(false)
					end
					if FFlagBuildAgentAdCampaignCard and p2 ~= nil then
						pcall(p2.onFailed, kind)
					end
				end)
		end,
		{
			universeId,
			conversationId,
			refresh,
			sendEvent,
			options2.createCampaignAsync,
			options2.generateIdempotencyKey,
		}
	)

	return {
		createCampaign = createCampaign,
		clearCreateError = clearCreateError,
		dismissCreateError = dismissCreateError,
		refresh = refresh,
		isCreatePending = isCreatePending,
		hasCreateError = hasCreateError,
		createErrorKind = if FFlagEnablePaidAds then state else nil,
		attemptedOption = if FFlagBuildAdsFundedNotCreatedError then state2 else nil,
	}
end

return useCreateAdCampaign