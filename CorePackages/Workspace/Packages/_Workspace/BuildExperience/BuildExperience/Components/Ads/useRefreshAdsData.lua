local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local AdCampaigns = require(parent.DataHydration.AdCampaigns)
local CampaignStats = require(parent.DataHydration.CampaignStats)
local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)

local useSignalState = SignalsReact.useSignalState

local computed = Signals.createComputed(function()
	return "NotReady"
end)
local computed2 = Signals.createComputed(function()
	return nil
end)

local function useRefreshAdsData(current: number?, options)
	local options2 = options or {}
	local includeEligibility = options2.includeEligibility == true
	local flag = current ~= nil and current ~= 0

	local adCampaignsStore = options2.adCampaignsStore or AdCampaigns.getAdCampaignsStore(false)
	local campaignStatsStore = options2.campaignStatsStore or CampaignStats.getCampaignStatsStore(false)

	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	local adCampaignEligibilityStore = if includeEligibility
		then options2.adCampaignEligibilityStore or AdCampaignEligibility.getAdCampaignEligibilityStore(
			false
		)
		else nil

	local adCampaigns = adCampaignsStore.getAdCampaigns()

	local campaignStats = if flag then campaignStatsStore.getCampaignStats(current) else nil

	local signalState = useSignalState(adCampaigns.status)
	local signalState2 = useSignalState(adCampaigns.data)

	local signalState3 = useSignalState(if campaignStats ~= nil then campaignStats.status else computed)

	local signalState4 = useSignalState(if campaignStats ~= nil then campaignStats.data else computed2)
	local callback = React.useCallback(
		function()
			ref.current = adCampaignsStore.isAdCampaignsRequestInQueueOrInFlight()
			adCampaignsStore.fetchAdCampaigns()

			if flag and campaignStats ~= nil then
				if campaignStatsStore.isCampaignStatsRequestInQueueOrInFlight(current) then
					ref2.current = current
				else
					ref2.current = nil
				end

				campaignStatsStore.fetchCampaignStats(current)
			else
				ref2.current = nil
			end

			if adCampaignEligibilityStore ~= nil and flag then
				adCampaignEligibilityStore.fetchEligibility(current)
			end
		end,
		{
			current,
			flag,
			adCampaignsStore,
			campaignStatsStore,
			adCampaignEligibilityStore,
			adCampaigns,
			campaignStats,
		}
	)

	React.useEffect(function()
		if ref.current and not adCampaignsStore.isAdCampaignsRequestInQueueOrInFlight() then
			ref.current = false
			adCampaignsStore.fetchAdCampaigns()
		end
	end, { signalState2, signalState, adCampaignsStore })

	React.useEffect(function()
		if
			current ~= nil
			and ref2.current == current
			and not campaignStatsStore.isCampaignStatsRequestInQueueOrInFlight(current)
		then
			ref2.current = nil
			campaignStatsStore.fetchCampaignStats(current)
		end
	end, { current, signalState4, signalState3, campaignStatsStore })

	return callback
end

return useRefreshAdsData