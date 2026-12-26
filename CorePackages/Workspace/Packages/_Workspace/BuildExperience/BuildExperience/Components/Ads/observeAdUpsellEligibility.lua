local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)

local function observeAdUpsellEligibility(p: number, callback, p2)
	local fetchEligibility = (p2 or AdCampaignEligibility.getAdCampaignEligibilityStore(false)).getAndFetchEligibility(p)

	return Signals.createEffect(function(p)
		fetchEligibility.data(p)
		fetchEligibility.status(p)
		callback()
	end)
end

return observeAdUpsellEligibility