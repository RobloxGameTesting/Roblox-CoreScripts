local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)

local function refreshAdCampaignEligibility(p: number)
	AdCampaignEligibility.getAdCampaignEligibilityStore(false).fetchEligibility(p)
end

return refreshAdCampaignEligibility