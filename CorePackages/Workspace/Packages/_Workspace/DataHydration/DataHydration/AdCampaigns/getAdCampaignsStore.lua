local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createAdCampaignsStore = require(script.Parent.createAdCampaignsStore)

return Signals.createComputed(function()
	return createAdCampaignsStore()
end)