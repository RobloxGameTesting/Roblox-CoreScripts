local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local InputSize = Foundation.Enums.InputSize
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)

local SharedFlags = require(parent.SharedFlags)
local FFlagCTAChangeMorePageFlyoutButtonText = SharedFlags.FFlagCTAChangeMorePageFlyoutButtonText
local FFlagFlyoutMediumBottomActionButtons = SharedFlags.FFlagFlyoutMediumBottomActionButtons

local function FlyoutReportLogs(props)
	local roactService = useRoactService(AppEventIngestService)
	local onActivated = React.useCallback(function()
		props.closeDrawer()
		if props.openReportLogConfirmation then
			props.openReportLogConfirmation()
		end
		local reportLogs = FlyoutContentSettings.ItemType.ReportLogs
		FlyoutAnalytics.sendMoreLegacyAndFlyoutItemClickEvent(roactService, reportLogs)
	end, { props.openReportLogConfirmation, props.closeDrawer, roactService })
	local localization = useLocalization({
		text = FFlagCTAChangeMorePageFlyoutButtonText and "CommonUI.Features.Label.ReportLogsSentenceCase"
			or "CommonUI.Features.Label.ReportLogs",
	})

	return React.createElement(Foundation.Button, {
		testId = "--core-ui-flyout-button-report-logs",
		text = localization.text,
		variant = ButtonVariant.Standard,
		LayoutOrder = props.layoutOrder,
		isDisabled = false,
		size = if FFlagFlyoutMediumBottomActionButtons then InputSize.Medium else ButtonSize.Large,
		width = UDim.new(1, 0),
		onActivated = onActivated,
	})
end

return FlyoutReportLogs