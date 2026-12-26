local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local adCampaignEligibilityUtils = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils)
local adUpsellVisibilityUtils = require(BuildExperience.Components.Ads.AdUpsellMilestone.adUpsellVisibilityUtils)
local GetAgentAdCampaignStore = require(BuildExperience.Stores.GetAgentAdCampaignStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildAgentAdCampaignToolCallStatusFallback = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignToolCallStatusFallback)
local useAgentAdCampaignToolCallStatusFallback = require(script.Parent.useAgentAdCampaignToolCallStatusFallback)
local FFlagBuildAgentAdCampaignRefreshEligibility = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignRefreshEligibility)

local function useAgentAdCampaignTurnCards(data, p: number?)
	local ref = React.useRef({})
	local result = React.useMemo(function()
		local states = {}
		local missing = {}
		for _, segment in data.segments do
			if segment.kind == "agent_ad_campaign_card" then
				local cardState = if data.getCardState ~= nil then data.getCardState(segment.toolCallId) else nil
				if cardState ~= nil then
					states[segment.toolCallId] = cardState
				end

				local v
				if FFlagBuildAgentAdCampaignRefreshEligibility then
					v = cardState == nil or cardState.campaignId == nil
				else
					v = cardState == nil
				end
				if v and segment.shouldCheckCampaignStatus then
					table.insert(missing, segment.toolCallId)
				end
			end
		end
		return { states = states, missing = missing }
	end, { data.segments, data.getCardState })
	local states, missing = result.states, result.missing
	local agentAdCampaignToolCallStatusFallback
	if FFlagBuildAgentAdCampaignToolCallStatusFallback then
		table.sort(missing)

		agentAdCampaignToolCallStatusFallback = useAgentAdCampaignToolCallStatusFallback(missing, p)
	end
	local result2 = React.useMemo(
		function()
			local result = {}
			for _, segment in data.segments do
				if segment.kind == "agent_ad_campaign_card" then
					local toolCallId = segment.toolCallId
					local state = states[toolCallId]
						or (if agentAdCampaignToolCallStatusFallback ~= nil then agentAdCampaignToolCallStatusFallback.cardStates[toolCallId] else nil)

					if
						FFlagBuildAgentAdCampaignRefreshEligibility
						and state ~= nil
						and state.campaignId == nil
						and agentAdCampaignToolCallStatusFallback ~= nil
					then
						state = agentAdCampaignToolCallStatusFallback.cardStates[toolCallId] or state
					end
					local isPending = agentAdCampaignToolCallStatusFallback ~= nil
						and agentAdCampaignToolCallStatusFallback.pendingToolCallIds[toolCallId] == true
					local defaultOffer
					if segment.offers ~= nil then
						defaultOffer = adCampaignEligibilityUtils.getDefaultOffer(segment.offers)
					end

					local fundingType = if defaultOffer ~= nil then defaultOffer.fundingType else "paid"
					local isCreateDisabled = data.onOfferSelected == nil
						or data.isPageVisible == false
						or isPending
						or data.isCreateDisabled ~= nil and data.isCreateDisabled(toolCallId)
					ref.current[toolCallId] = ref.current[toolCallId] or React.createRef()
					result[toolCallId] = {
						state = state,
						isPending = isPending,
						fundingType = fundingType,
						isCreateDisabled = isCreateDisabled,
						cardRef = ref.current[toolCallId],
						onCreate = function()
							local v
							if FFlagBuildAgentAdCampaignRefreshEligibility then
								v = state ~= nil and state.campaignId ~= nil
							else
								v = state ~= nil
							end
							if isCreateDisabled or v or segment.offers == nil or data.onOfferSelected == nil then
								return
							end
							sendBuildExperienceEvent(
								"AD_UPSELL_CREATE_CLICK",
								{ universeId = data.universeId, conversationId = data.sessionId },
								{
									context = "agent_card",
									toolCallId = toolCallId,
									fundingType = fundingType,
								}
							)
							data.onOfferSelected(toolCallId, segment.offers)
						end,
					}
				end
			end
			return result
		end,
		{
			data.segments,
			data.onOfferSelected,
			data.isPageVisible,
			data.isCreateDisabled,
			data.universeId,
			data.sessionId,
			states,
			agentAdCampaignToolCallStatusFallback,
		}
	)
	React.useEffect(
		function()
			local current = if data.scrollingFrameRef ~= nil then data.scrollingFrameRef.current else nil
			if data.isPageVisible ~= true or data.sessionId == nil or current == nil then
				return
			end
			local connections = {}
			local agentAdCampaignStore = GetAgentAdCampaignStore(false)
			for _, segment in data.segments do
				if segment.kind ~= "agent_ad_campaign_card" or segment.offers == nil then
					continue
				end
				local entry = result2[segment.toolCallId]
				local cardRefCurrent = entry.cardRef.current
				if entry.state ~= nil or entry.isPending or cardRefCurrent == nil then
					continue
				end
				local function reportIfVisible()
					if
						cardRefCurrent:IsDescendantOf(current)
						and adUpsellVisibilityUtils.isCardVisibleInScrollViewport(current, cardRefCurrent)
						and agentAdCampaignStore.markImpressed(data.sessionId, segment.toolCallId)
					then
						sendBuildExperienceEvent(
							"AD_UPSELL_IMPRESSION",
							{ universeId = data.universeId, conversationId = data.sessionId },
							{
								context = "agent_card",
								toolCallId = segment.toolCallId,
								fundingType = entry.fundingType,
							}
						)
					end
				end
				for _, propertyName in { "CanvasPosition", "AbsolutePosition", "AbsoluteWindowSize" } do
					table.insert(connections, current:GetPropertyChangedSignal(propertyName):Connect(reportIfVisible))
				end
				for _, propertyName in { "AbsolutePosition", "AbsoluteSize" } do
					table.insert(
						connections,
						cardRefCurrent:GetPropertyChangedSignal(propertyName):Connect(reportIfVisible)
					)
				end
				reportIfVisible()
			end
			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{ data.scrollingFrameRef, data.isPageVisible, data.sessionId, data.universeId, data.segments, result2 }
	)
	return result2
end

return useAgentAdCampaignTurnCards