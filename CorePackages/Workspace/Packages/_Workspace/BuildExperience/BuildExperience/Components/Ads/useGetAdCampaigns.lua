local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SignalsReact = require(parent.SignalsReact)

local AdCampaigns = require(parent.DataHydration.AdCampaigns)

local useSignalState = SignalsReact.useSignalState

local function useGetAdCampaigns(p)
	local fetchAdCampaigns = (p or AdCampaigns.getAdCampaignsStore(false)).getAndFetchAdCampaigns()

	local signalState = useSignalState(fetchAdCampaigns.data)
	local signalState2 = useSignalState(fetchAdCampaigns.status)
	return signalState, signalState2
end

return useGetAdCampaigns