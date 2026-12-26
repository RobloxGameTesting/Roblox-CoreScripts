local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local SharedFlags = require(parent.SharedFlags)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local sendUnifiedEventForDeferredAction = require(script.Parent.sendUnifiedEventForDeferredAction)
local getMarketplaceUnifiedItemType = require(script.Parent.Utils.getMarketplaceUnifiedItemType)
local getUnifiedLoggingSurface = require(script.Parent.Utils.getUnifiedLoggingSurface)
local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)

local FFlagAXFixClickItemDetailsSurfaceLogging = SharedFlags.FFlagAXFixClickItemDetailsSurfaceLogging

local function sendUnifiedClickItemDetailsEvent(data)
	sendUnifiedEventForDeferredAction({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		elementName = "CLICK_ITEM_DETAILS",
		itemId = data.itemId,
		itemType = getMarketplaceUnifiedItemType(data.itemType),
		surface = if FFlagAXFixClickItemDetailsSurfaceLogging then getUnifiedLoggingSurface(data.avatarRoute) else nil,
	})
end

return sendUnifiedClickItemDetailsEvent