local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)

local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction
local MarketplaceUnifiedItemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType

local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local InExperienceShopUnifiedEventFilter = {}

local surfaceSet = {
	[UnifiedLoggingSurface.IN_EXPERIENCE_SHOP_HOME] = true,
	[UnifiedLoggingSurface.IN_EXPERIENCE_SHOP_DETAILS] = true,
	[UnifiedLoggingSurface.IN_EXPERIENCE_SHOP_SEARCH] = true,
}

local itemTypeSet = {
	[MarketplaceUnifiedItemType.GAME_PASS] = true,
	[MarketplaceUnifiedItemType.DEVELOPER_PRODUCT] = true,
	[MarketplaceUnifiedItemType.ROBUX] = true,
	[MarketplaceUnifiedItemType.ROBUX_WITH_BONUS] = true,
}

function InExperienceShopUnifiedEventFilter.hasItemId(options): boolean
	local itemId = options.itemId
	return itemId ~= nil and itemId ~= ""
end

function InExperienceShopUnifiedEventFilter.hasValidItemType(options): boolean
	local itemType = options.itemType
	return itemType ~= nil and itemTypeSet[itemType] == true
end

function InExperienceShopUnifiedEventFilter.hasValidAction(options): boolean
	local action = options.action
	return action ~= nil and action ~= MarketplaceUnifiedAction.UNDEFINED_ACTION
end

function InExperienceShopUnifiedEventFilter.hasValidSurface(options): boolean
	local surface = options.surface
	return surface ~= nil and surfaceSet[surface] == true
end

function InExperienceShopUnifiedEventFilter.hasValidSizeAndPosition(options): boolean
	local action = options.action

	if
		action ~= MarketplaceUnifiedAction.ITEM_IMPRESSION
		and action ~= MarketplaceUnifiedAction.ITEM_SELECTED
		and action ~= MarketplaceUnifiedAction.ITEM_DESELECTED
		and action ~= MarketplaceUnifiedAction.PURCHASE_SUCCESS
	then
		return true
	end

	local screenSizeWidth = options.screenSizeWidth or 0
	local screenSizeHeight = options.screenSizeHeight or 0
	local elementSizeWidth = options.elementSizeWidth or 0
	local elementSizeHeight = options.elementSizeHeight or 0
	local gridPositionRow = options.gridPositionRow or 0
	local gridPositionColumn = options.gridPositionColumn or 0

	return screenSizeWidth > 0
		and screenSizeHeight > 0
		and elementSizeWidth > 0
		and elementSizeHeight > 0
		and gridPositionRow > 0
		and gridPositionColumn > 0
end

function InExperienceShopUnifiedEventFilter.hasUniverseId(options): boolean
	local universeId = options.universeId
	if typeof(universeId) == "number" then
		return universeId > 0
	end
	if typeof(universeId) == "string" then
		return universeId ~= ""
	end
	return false
end

function InExperienceShopUnifiedEventFilter.filter(options)
	local itemId = InExperienceShopUnifiedEventFilter.hasItemId(options)
	local validItemType = InExperienceShopUnifiedEventFilter.hasValidItemType(options)
	local validAction = InExperienceShopUnifiedEventFilter.hasValidAction(options)
	local validSurface = InExperienceShopUnifiedEventFilter.hasValidSurface(options)
	local validSizeAndPosition = InExperienceShopUnifiedEventFilter.hasValidSizeAndPosition(options)
	local universeId = InExperienceShopUnifiedEventFilter.hasUniverseId(options)
	local v = itemId and validItemType and validAction and validSurface and validSizeAndPosition and universeId
	if not v then
		local text = ""
		if not itemId then
			text ..= "hasItemId "
		end
		if not validItemType then
			text ..= "hasValidItemType "
		end
		if not validAction then
			text ..= "hasValidAction "
		end
		if not validSurface then
			text ..= "hasValidSurface "
		end
		if not validSizeAndPosition then
			text ..= "hasValidSizeAndPosition "
		end
		if not universeId then
			text ..= "hasUniverseId "
		end

		warn("Failed to send in-experience shop unified event. Failing Check(s): " .. text)
	end

	return v
end

return InExperienceShopUnifiedEventFilter