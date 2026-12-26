local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local flaggedMutedError = require(parent.Loggers).flaggedMutedError

local strictInterface = t.strictInterface({
	universeId = t.string,
	upsellName = t.string,
	playabilityStatus = t.optional(t.string),
	pageName = t.optional(t.string),
})

return function(object, p)
	local success, result = strictInterface(p)
	if not success then
		flaggedMutedError("UnlockPlayIntentEventInterface", result)
	end

	object:sendEventDeferred("PlayButton", "unlockPlayIntent", p)
end