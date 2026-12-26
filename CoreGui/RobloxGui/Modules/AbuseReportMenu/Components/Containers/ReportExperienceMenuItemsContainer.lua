local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local getMenuItemsFromConfigs = require(AbuseReportMenu.MenuConfigs.getMenuItemsFromConfigs)
local getMenuItemSizings = require(AbuseReportMenu.Utility.getMenuItemSizings)
local ReportExperienceMenuItemConfigList = require(AbuseReportMenu.MenuConfigs.Experience.ReportExperienceMenuItemConfigList)
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)
local Cryo = require(CorePackages.Packages.Cryo)
local reportExperienceUIStateReducer = require(AbuseReportMenu.Reducers.reportExperienceUIStateReducer)

local function ReportExperienceMenuItemsContainer(props)
	local menuItemSizings = getMenuItemSizings()

	local v, v2 = React.useReducer(reportExperienceUIStateReducer, Constants.InitExperienceUIState)
	React.useEffect(function()
		if props.utilityProps.isReportTabVisible then
			props.utilityProps.analyticsDispatch({
				type = Constants.AnalyticsActions.SwitchToExperienceInitialSelections,
			})
		end
	end, { props.utilityProps.isReportTabVisible })

	local menuItems = getMenuItemsFromConfigs(
		v,
		v2,
		props.utilityProps,
		ReportExperienceMenuItemConfigList,
		props.isSmallPortraitViewport
	)

	local joined = Cryo.Dictionary.join({
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, menuItemSizings.ItemPadding),
		}),
	}, menuItems)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		MenuItems = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, joined),
	})
end

return ReportExperienceMenuItemsContainer