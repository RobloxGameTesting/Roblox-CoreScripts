local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local impressionCacheImpl = require(parent.SocialCommon).Utils.ImpressionCacheImpl

local profileInspectAndBuyImpressionCountStorageKey = game:GetEngineFeature("ProfileInspectAndBuyImpressionCountStorageKey")

return impressionCacheImpl({
	appStorageKey = "ProfileInspectAndBuyImpressionCount",
	dismissedValue = -1,
	isKeyAvailableInEngine = profileInspectAndBuyImpressionCountStorageKey,
})