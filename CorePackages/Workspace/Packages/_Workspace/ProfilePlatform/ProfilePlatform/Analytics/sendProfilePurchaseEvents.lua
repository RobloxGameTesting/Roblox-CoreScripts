local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local Enums = require(ProfilePlatform.Common.Enums)

local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog
local sendPassthroughUnifiedEventLog = AvatarExperienceAnalytics.sendPassthroughUnifiedEventLog
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceAnalytics.Flags.FFlagAXUnifiedEventStrictPayloads
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local UnifiedEventEnums = AvatarExperienceAnalytics.UnifiedEventEnums
local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local function sendProfilePurchaseEvents(action, items, p)
	local profile
	if p == Enums.ProfileTypes.Community then
		profile = UnifiedLoggingSurface.COMMUNITY_PROFILE
	else
		profile = UnifiedLoggingSurface.USER_PROFILE
	end

	for _, item in items do
		local isBundle = item.itemType == Enums.ItemTypes.Bundle

		if FFlagAXUnifiedEventStrictPayloads then
			sendPassthroughUnifiedEventLog({
				action = action,
				surface = profile,
				itemId = item.itemId,
				itemType = if isBundle
					then UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE
					else UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET,

				assetType = if not isBundle then UnifiedEventEnums.toAssetType(item.itemSubType) else nil,
				bundleType = if isBundle then UnifiedEventEnums.toMarketplaceBundleType(item.itemSubType) else nil,

				organicItemPrice = item.priceInRobux,
			})
		else
			sendUnifiedEventLog({
				action = action,
				surface = profile,
				itemId = item.itemId,
				itemType = if isBundle
					then UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE
					else UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET,
				assetType = if not isBundle then item.itemSubType else nil,
				bundleType = if isBundle then item.itemSubType else nil,

				organicItemPrice = item.priceInRobux,
			})
		end
	end
end

return sendProfilePurchaseEvents