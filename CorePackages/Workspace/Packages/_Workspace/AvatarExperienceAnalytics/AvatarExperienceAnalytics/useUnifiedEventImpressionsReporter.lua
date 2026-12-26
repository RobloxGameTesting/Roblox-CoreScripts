local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface
local sendUnifiedEventLogForInstance = require(script.Parent.sendUnifiedEventLogForInstance)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local useSelectorSignal = AvatarExperienceCommon.Hooks.useSelectorSignal
local selectSearchKeyword = AvatarExperienceCommon.State.Selectors.selectSearchKeyword
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)
local mapAnalyticsMetadataFields = require(AvatarExperienceAnalytics.Utils.mapAnalyticsMetadataFields)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXUnifiedImpressionsOnThumbnail = AvatarExperienceFlags.FFlagAXUnifiedImpressionsOnThumbnail
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)

local function selectAnalyticsMetadata(p)
	return p.AvatarExperience.AnalyticsMetadata
end

local function useUnifiedEventImpressionsReporter(p: string?)
	local avatarRoute = useAvatarRoute()
	local selectorSignal = useSelectorSignal(selectSearchKeyword)
	local selectorSignal2 = useSelectorSignal(selectAnalyticsMetadata)

	return React.useCallback(
		function(p2)
			local visibleInstance = p2.visibleInstance
			local avatarScreenProperty = AvatarScreenProperties[avatarRoute.opaque.name]

			local flag

			local attributes = visibleInstance:GetAttributes()

			for k, attribute in attributes do
				if
					UnifiedEventLoggingUtils.isUnifiedLoggingAttribute(k)
					and UnifiedEventLoggingUtils.getUnifiedLoggingFieldName(k) == "action"
				then
					if attribute == UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_IMPRESSION then
						flag = true
					end

					if
						attribute == UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_ATTEMPT
						or attribute == UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK
					then
						return
					end
				end
			end

			if FFlagAXUnifiedImpressionsOnThumbnail then
				local avatarScreenProperty2 = AvatarScreenProperties[p or avatarRoute.opaque.name]

				local state = {
					action = if flag
						then UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_IMPRESSION
						else UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_IMPRESSION,
					keyword = selectorSignal(false),
				}
				if visibleInstance:GetAttribute(UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "surface") == nil then
					if avatarScreenProperty2 and avatarScreenProperty2.analyticsData then
						state.surface = avatarScreenProperty2.analyticsData.unifiedLoggingSurface
					else
						state.surface = nil
					end
				end

				local surface = state.surface
					or visibleInstance:GetAttribute(UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "surface")
				if surface ~= UnifiedLoggingSurface.SEARCH_RESULTS then
					state.keyword = nil
				end

				local joined = Cryo.Dictionary.join(
					if FFlagAXUnifiedEventStrictPayloads then mapAnalyticsMetadataFields(selectorSignal2(false), true) else selectorSignal2(false),
					{ selectedItemIndex = Cryo.None }
				)

				sendUnifiedEventLogForInstance(
					visibleInstance,
					Cryo.Dictionary.union(joined, state),
					{
						includeScreenSize = true,
						includeElementSizeAndPosition = true,
					}
				)
				return
			end

			if FFlagAXUnifiedEventStrictPayloads then
				sendUnifiedEventLogForInstance(
					visibleInstance,
					Cryo.Dictionary.join(mapAnalyticsMetadataFields(selectorSignal2(false), true), {
						action = if flag
							then UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_IMPRESSION
							else UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_IMPRESSION,
						surface = if avatarScreenProperty and avatarScreenProperty.analyticsData
							then avatarScreenProperty.analyticsData.unifiedLoggingSurface
							else nil,

						keyword = selectorSignal(false),
					}),
					{
						includeScreenSize = true,
						includeElementSizeAndPosition = true,
					}
				)
				return
			end

			sendUnifiedEventLogForInstance(
				visibleInstance,
				Cryo.Dictionary.join(selectorSignal2(false), {
					action = if flag
						then UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_IMPRESSION
						else UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_IMPRESSION,
					surface = if avatarScreenProperty and avatarScreenProperty.analyticsData
						then avatarScreenProperty.analyticsData.unifiedLoggingSurface
						else nil,

					keyword = selectorSignal(false),
				}),
				{ includeScreenSize = true, includeElementSizeAndPosition = true }
			)
		end,
		{
			avatarRoute,
			selectorSignal,
			selectorSignal2,
			if FFlagAXUnifiedImpressionsOnThumbnail then p else nil,
		}
	)
end

return useUnifiedEventImpressionsReporter