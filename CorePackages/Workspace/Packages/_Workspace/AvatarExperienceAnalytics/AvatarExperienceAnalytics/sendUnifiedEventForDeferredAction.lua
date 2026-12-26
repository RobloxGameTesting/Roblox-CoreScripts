local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local CollectionService = game:GetService("CollectionService")
local Cryo = require(parent.Cryo)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)
local sendUnifiedEventLog = require(script.Parent.sendUnifiedEventLog)
local sendUnifiedEventLogForInstance = require(script.Parent.sendUnifiedEventLogForInstance)
local mapAnalyticsMetadataFields = require(AvatarExperienceAnalytics.Utils.mapAnalyticsMetadataFields)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local UnifiedSelectionListStore = require(script.Parent.Store.UnifiedSelectionListStore)
local LastDeferredSingleItemStore = require(script.Parent.Store.LastDeferredSingleItemStore)

local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents
local FFlagAXFixSingleItemPurchaseWidgetLogging = AvatarExperienceFlags.FFlagAXFixSingleItemPurchaseWidgetLogging
local FFlagAXFixUnifiedPurchaseFieldLanding = AvatarExperienceFlags.FFlagAXFixUnifiedPurchaseFieldLanding
local FFlagAXFixDeferredItemIdTypeMatch = AvatarExperienceFlags.FFlagAXFixDeferredItemIdTypeMatch
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local function fillUnsetFields(p, options) -- 4 equivalent calls inferred from this helper
	return Cryo.Dictionary.join(options or {}, p)
end

local function getUnsetInstanceFields(instance, unsetInstanceFields)
	local unsetInstanceFields2 = {}
	if unsetInstanceFields then
		for k, unsetInstanceField in unsetInstanceFields do
			unsetInstanceFields2[k] = unsetInstanceField
		end
	end
	for k in unsetInstanceFields2 do
		if instance:GetAttribute(UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. k) ~= nil then
			unsetInstanceFields2[k] = nil
		end
	end
	return unsetInstanceFields2
end

local function sendUnifiedEventForDeferredAction(data, p)
	if FFlagAXFixUnifiedPurchaseFieldLanding then
		data = mapAnalyticsMetadataFields(data)
	end

	if FFlagAXMISEnableMultiShoppingUnifiedEvents then
		local selectionList = UnifiedSelectionListStore.getSelectionList()

		local text = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemId"
		local text2 = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemType"

		local foundSelection

		for _, selection in selectionList do
			local v
			if FFlagAXFixDeferredItemIdTypeMatch then
				v = tostring(selection[text]) == tostring(data.itemId)
			else
				v = selection[text] == data.itemId
			end
			if v and tostring(selection[text2]) == tostring(data.itemType) then
				foundSelection = selection
				break
			end
		end

		if FFlagAXFixSingleItemPurchaseWidgetLogging and foundSelection == nil then
			if data.action == UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_SUCCESS then
				local snapshot = LastDeferredSingleItemStore.getSnapshot()
				LastDeferredSingleItemStore.clearSnapshot()
				if snapshot then
					local fieldsToSend = UnifiedEventLoggingUtils.getFieldsToSendFromInstanceAttributes(snapshot)
					local joined = Cryo.Dictionary.join(fieldsToSend, data)
					sendUnifiedEventLog(
						if FFlagAXUnifiedEventStrictPayloads then fillUnsetFields(joined, p) else joined -- inferred equivalent call
					)

					return
				end
			end

			sendUnifiedEventLog(
				if FFlagAXUnifiedEventStrictPayloads then fillUnsetFields(data, p) else data -- inferred equivalent call
			)

			return
		end

		local fieldsToSend = UnifiedEventLoggingUtils.getFieldsToSendFromInstanceAttributes(foundSelection)
		local joined = Cryo.Dictionary.join(fieldsToSend, data)

		sendUnifiedEventLog(
			if FFlagAXUnifiedEventStrictPayloads then fillUnsetFields(joined, p) else joined -- inferred equivalent call
		)
	else
		local instances = CollectionService:GetTagged(UnifiedEventLogConstants.LAST_ACTIVATED_TAG_NAME)

		if #instances > 0 then
			for _, instance in instances do
				sendUnifiedEventLogForInstance(
					instance,
					if FFlagAXUnifiedEventStrictPayloads then Cryo.Dictionary.join(
						getUnsetInstanceFields(instance, p),
						data
					) else data,
					{
						includeScreenSize = true,
						includeElementSizeAndPosition = true,
					}
				)
			end
		else
			sendUnifiedEventLog(
				if FFlagAXUnifiedEventStrictPayloads then fillUnsetFields(data, p) else data -- inferred equivalent call
			)
		end
	end
end

return sendUnifiedEventForDeferredAction