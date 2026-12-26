local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")

local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)
local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction

local function getItemSelectionAction(flag: boolean)
	return if flag then MarketplaceUnifiedAction.ITEM_DESELECTED else MarketplaceUnifiedAction.ITEM_SELECTED
end

return getItemSelectionAction