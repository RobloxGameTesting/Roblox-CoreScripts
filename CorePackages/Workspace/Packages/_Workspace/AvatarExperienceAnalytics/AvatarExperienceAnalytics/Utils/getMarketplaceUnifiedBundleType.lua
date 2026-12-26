local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local bundleTypeIdStrings = require(parent.AvatarExperienceModel).Constants.BundleTypeIdStrings
local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local function getMarketplaceUnifiedBundleType(key: string?)
	if key == nil then
		return nil
	end

	return UnifiedEventEnums.toMarketplaceBundleType(tonumber(key) or tonumber(bundleTypeIdStrings[key]))
end

return getMarketplaceUnifiedBundleType