local EdpStoreAnalytics = script:FindFirstAncestor("EdpStoreAnalytics")
local parent = EdpStoreAnalytics.Parent

local Cryo = require(parent.Cryo)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface
local sendUnifiedEventLogForInstance = AvatarExperienceAnalytics.sendUnifiedEventLogForInstance

local Constants = require(EdpStoreAnalytics.Constants)

local function EdpUnifiedImpressionsReporter(p: string)
	return function(p2)
		local visibleInstance = p2.visibleInstance
		local attributes = visibleInstance:GetAttributes() or {}

		sendUnifiedEventLogForInstance(
			visibleInstance,
			Cryo.Dictionary.join(attributes, {
				action = UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_IMPRESSION,
				surface = if p == Constants.StoreEnums.LocationType.Edp
					then UnifiedLoggingSurface.EDP_PREVIEW
					else UnifiedLoggingSurface.EDP_STORE,
			}),
			{ includeScreenSize = true, includeElementSizeAndPosition = true }
		)
	end
end

return EdpUnifiedImpressionsReporter