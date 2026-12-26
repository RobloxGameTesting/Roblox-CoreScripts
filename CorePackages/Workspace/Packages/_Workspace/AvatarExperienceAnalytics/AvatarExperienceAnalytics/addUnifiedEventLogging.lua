local CollectionService = game:GetService("CollectionService")
local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents
local FFlagAXSkipTapDetection = AvatarExperienceFlags.FFlagAXSkipTapDetection
local FFlagAXUnifiedImpressionsOnThumbnail = AvatarExperienceFlags.FFlagAXUnifiedImpressionsOnThumbnail

local set = {
	table = true,
	string = true,
	number = true,
	boolean = true,
}

local function addUnifiedEventLogging(p, items, data)
	if not p.current then
		return
	end

	CollectionService:AddTag(p.current, UnifiedEventLogConstants.TAG_NAME)
	if data and data.hasDeferredActions then
		p.current:SetAttribute(UnifiedEventLogConstants.HAS_DEFERRED_ACTION, true)
	end
	if FFlagAXMISEnableMultiShoppingUnifiedEvents and data and data.isSelected ~= nil then
		p.current:SetAttribute(UnifiedEventLogConstants.IS_SELECTED, data.isSelected)
	end
	if data and data.sessionTagName then
		p.current:SetAttribute(UnifiedEventLogConstants.SESSION_TAG_NAME, data.sessionTagName)
	end
	if FFlagAXUnifiedImpressionsOnThumbnail and data and data.skipImpressionDetection then
		p.current:SetAttribute(UnifiedEventLogConstants.SKIP_IMPRESSION_DETECTION, true)
	end
	if FFlagAXSkipTapDetection then
		p.current:SetAttribute(
			UnifiedEventLogConstants.SKIP_TAP_DETECTION,
			if data and data.skipTapDetection then true else nil
		)
	end

	if items then
		for k, _ in items do
			if set[type(items[k])] then
				local v
				if type(items[k]) == "table" then
					v = table.concat(items[k], ",")
				else
					v = items[k]
				end

				p.current:SetAttribute(UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. k, v)
			end
		end
	end
end

return addUnifiedEventLogging