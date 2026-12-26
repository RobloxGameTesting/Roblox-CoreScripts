local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local CampaignStats = require(parent.DataHydration.CampaignStats)

local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed

local v = {
	plays = false,
	adClicks = false,
	adViews = false,
	playtimeSeconds = false,
}
local computed = createComputed(function()
	return nil
end)
local computed2 = createComputed(function()
	return "NotReady"
end)

local function hasFailedMetric(p)
	if p == nil then
		return false
	end
	local failedMetrics = p.failedMetrics
	return failedMetrics.plays or failedMetrics.adClicks or failedMetrics.adViews or failedMetrics.playtimeSeconds
end

local function useGetCampaignStats(universeId: number?, p)
	local store = p or CampaignStats.getCampaignStatsStore(false)
	local flag = universeId ~= nil and universeId ~= 0

	local ref = React.useRef(nil)
	local v2
	if flag then
		local current = ref.current
		if current == nil or current.store ~= store or current.universeId ~= universeId then
			v2 = hasFailedMetric
			ref.current = { store = store, universeId = universeId }
		end
	else
		ref.current = nil
	end

	local fetchCampaignStats = if flag then store.getAndFetchCampaignStats(universeId, v2) else nil

	local signalState = useSignalState(if fetchCampaignStats ~= nil then fetchCampaignStats.data else computed)
	local signalState2 = useSignalState(if fetchCampaignStats ~= nil then fetchCampaignStats.status else computed2)
	return
		if signalState ~= nil then signalState.byCampaign else nil,
		signalState2,
		if signalState ~= nil then signalState.failedMetrics else v
end

return useGetCampaignStats