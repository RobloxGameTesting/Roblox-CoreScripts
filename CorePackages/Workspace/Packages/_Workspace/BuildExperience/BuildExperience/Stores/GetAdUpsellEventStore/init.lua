local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createAdUpsellEventStore = require(script.createAdUpsellEventStore)

return Signals.createComputed(function()
	return createAdUpsellEventStore()
end)