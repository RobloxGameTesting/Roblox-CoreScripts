local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent

local impressionCacheImpl = require(parent.SocialCommon).Utils.ImpressionCacheImpl
local registerContactsSyncWarningImpressionsCountKey = game:GetEngineFeature("RegisterContactsSyncWarningImpressionsCountKey")

local impressionCacheImpl2 = impressionCacheImpl({
	appStorageKey = "ContactsSyncWarningImpressionsCount",
	isKeyAvailableInEngine = registerContactsSyncWarningImpressionsCountKey,
	dismissedValue = -1,
})

return impressionCacheImpl2