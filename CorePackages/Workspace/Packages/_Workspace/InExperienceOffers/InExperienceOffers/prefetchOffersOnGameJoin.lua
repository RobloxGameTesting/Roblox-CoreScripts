local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local parent = InExperienceOffers.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableOffersPrefetch = SharedFlags.FFlagEnableOffersPrefetch
local FIntOffersPrefetchDelayMs = require(InExperienceOffers.Flags.FIntOffersPrefetchDelayMs)
local FStringOffersPrefetchFeatureKeys = require(InExperienceOffers.Flags.FStringOffersPrefetchFeatureKeys)

local GetOffersStore = require(InExperienceOffers.Stores.GetOffersStore)
local FeatureKey = require(InExperienceOffers.Enums.FeatureKey)
local whenJoinSettles = require(InExperienceOffers.JoinLifecycle.whenJoinSettles)
local schedulePrefetchDelay = require(InExperienceOffers.JoinLifecycle.schedulePrefetchDelay)
local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)

local function parseFeatureKeys(FStringOffersPrefetchFeatureKeys: string)
	local featureKeys = {}
	for _, v in string.split(FStringOffersPrefetchFeatureKeys, ",") do
		local featureKey = v:match("^%s*(.-)%s*$")
		if featureKey and featureKey ~= "" then
			table.insert(featureKeys, featureKey)
		end
	end
	return featureKeys
end

local featureKeys = parseFeatureKeys(FStringOffersPrefetchFeatureKeys)

local function triggerFetch() -- 1 equivalent call inferred from this helper
	if #featureKeys == 0 then
		return
	end
	GetOffersStore(false).fetchOffers(featureKeys)
end

local function prefetchOffersOnGameJoin()
	if not FFlagEnableOffersPrefetch then
		return
	end
	OffersDebugLogger.log("prefetchOffersOnGameJoin: waiting for join to settle")
	whenJoinSettles(function(p)
		OffersDebugLogger.logLazy(function()
			return "prefetchOffersOnGameJoin: join settled path=" .. p
		end)

		if FIntOffersPrefetchDelayMs <= 0 then
			triggerFetch() -- inferred equivalent call
		else
			schedulePrefetchDelay(FIntOffersPrefetchDelayMs / 1000, triggerFetch)
		end
	end)
end

return prefetchOffersOnGameJoin