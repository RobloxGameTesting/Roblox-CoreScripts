local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)

local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)

local shopOverflowConstants = require(InExperienceShop.Components.Shared.shopOverflowConstants)

local FFlagEnableContentPersonalizationForExperienceShop = require(InExperienceShop.Flags.FFlagEnableContentPersonalizationForExperienceShop)

local function useShopReportOverflow(data)
	local isOverflowMenuOpen, setIsOverflowMenuOpen = React.useState(false)

	local reportSession, setReportSession = React.useState(nil)

	local onOverflowActivated = React.useCallback(function()
		setIsOverflowMenuOpen(function(flag)
			return not flag
		end)
	end, {})

	local onOverflowMenuClosed = React.useCallback(function()
		setIsOverflowMenuOpen(false)
	end, {})

	local onMenuItemActivated = React.useCallback(
		function(p)
			setIsOverflowMenuOpen(false)

			if
				FFlagEnableContentPersonalizationForExperienceShop
				and data.isContentPersonalizationEnabled
				and tostring(p) == shopOverflowConstants.CONTENT_PERSONALIZATION_MENU_ITEM_ID
			then
				local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
				AccountSettingsEntryPoints.openAccountSettings(
					AccountSettingsEntryPoints.Page.PersonalizedRecommendations,
					{ surfaceKey = "InExperience_Shop_RecommendedItems" }
				)

				return
			end

			if tostring(p) ~= shopOverflowConstants.REPORT_MENU_ITEM_ID then
				return
			end
			if not data.isReportingEnabled then
				return
			end
			setReportSession(data.buildReportSession())
		end,
		{
			data.isReportingEnabled,
			data.buildReportSession,
			if FFlagEnableContentPersonalizationForExperienceShop then data.isContentPersonalizationEnabled else nil,
		}
	)

	local onReportClose = React.useCallback(function()
		setReportSession(nil)
	end, {})

	local state = {
		isOverflowMenuOpen = isOverflowMenuOpen,
		reportSession = reportSession,
		isReportingEnabled = data.isReportingEnabled,
		onOverflowActivated = onOverflowActivated,
		onOverflowMenuClosed = onOverflowMenuClosed,
		onMenuItemActivated = onMenuItemActivated,
		onReportClose = onReportClose,
	}
	if FFlagEnableContentPersonalizationForExperienceShop then
		state.isContentPersonalizationEnabled = data.isContentPersonalizationEnabled == true
	end
	return state
end

return { useShopReportOverflow = useShopReportOverflow }