local CloudClientOffer = script:FindFirstAncestor("CloudClientOffer")

local CloudClientServiceAdapter = require(CloudClientOffer.CloudClientServiceAdapter)
local CloudClientExperiment = require(CloudClientOffer.CloudClientExperiment)
local createCloudClientOffer = require(CloudClientOffer.createCloudClientOffer)
local GetCloudClientSessionStore = require(CloudClientOffer.Stores.GetCloudClientSessionStore)

local FStringLuaAppCloudClientPlayButtonIxpLayer = require(CloudClientOffer.Flags.FStringLuaAppCloudClientPlayButtonIxpLayer)

local candidates = {
	{ kind = "RobloxReality" },
	{ kind = "CloudPlay" },
}
local function getDefaultCloudClientOfferDependencies()
	return {
		service = CloudClientServiceAdapter.getCloudClientServiceAdapter(),
		experiment = CloudClientExperiment(
			game:GetService("IXPService"),
			FStringLuaAppCloudClientPlayButtonIxpLayer
		),
		session = GetCloudClientSessionStore(false),
		candidates = candidates,
	}
end

return {
	getDefaultCloudClientOfferDependencies = getDefaultCloudClientOfferDependencies,
	OFFER_CANDIDATES = candidates,
}