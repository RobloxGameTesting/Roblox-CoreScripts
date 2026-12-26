local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Cryo = require(parent.Cryo)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)
local sendUnifiedEventLog = require(script.Parent.sendUnifiedEventLog)
local UnifiedSelectionListStore = require(script.Parent.Store.UnifiedSelectionListStore)
local reportAvatarEventCounterV1 = require(script.Parent.reportAvatarEventCounterV1)
local Constants = require(script.Parent.Constants)
local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXFixSearchPurchaseSurface = AvatarExperienceFlags.FFlagAXFixSearchPurchaseSurface
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local function sendUnifiedEventsForMultiItemShopping(items, p, dict)
	local selectionList = UnifiedSelectionListStore.getSelectionList()

	local text = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemId"
	local text2 = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemType"

	for k, item in items do
		local foundSelection

		for _, selection in selectionList do
			if
				tostring(selection[text]) == tostring(item.itemId)
				and tostring(selection[text2]) == tostring(item.itemType)
			then
				foundSelection = selection
				break
			end
		end

		local fieldsToSend = UnifiedEventLoggingUtils.getFieldsToSendFromInstanceAttributes(foundSelection)
		local joined = Cryo.Dictionary.join(fieldsToSend, item)

		local surface
		if FFlagAXUnifiedEventStrictPayloads and FFlagAXFixSearchPurchaseSurface and fieldsToSend.surface ~= nil then
			surface = fieldsToSend.surface
		elseif FFlagAXFixSearchPurchaseSurface and joined.surface ~= nil then
			surface = joined.surface
		else
			surface = p
		end

		joined = Cryo.Dictionary.join(joined, { surface = surface })
		if FFlagAXUnifiedEventStrictPayloads then
			local v = if dict then dict[k] else nil
			joined = Cryo.Dictionary.join(v or {}, joined)
		end

		if joined.action == UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_SUCCESS then
			if joined.itemType == UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET then
				reportAvatarEventCounterV1(Constants.AVATAR_EVENT_COUNTER_NAME.AXPurchaseAsset)
			elseif joined.itemType == UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE then
				reportAvatarEventCounterV1(Constants.AVATAR_EVENT_COUNTER_NAME.AXPurchaseBundle)
			end
		end

		sendUnifiedEventLog(joined)
	end
end

return sendUnifiedEventsForMultiItemShopping