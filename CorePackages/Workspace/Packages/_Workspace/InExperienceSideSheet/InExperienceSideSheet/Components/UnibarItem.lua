local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local IconHost = require(script.Parent.IconHost)

local AnalyticsConstants = require(InExperienceSideSheet.Analytics.AnalyticsConstants)
local SidesheetAnalytics = require(InExperienceSideSheet.Analytics.SidesheetAnalytics)

local closePeoplePageOpenedWithSideSheet = require(InExperienceSideSheet.Utils.closePeoplePageOpenedWithSideSheet)
local toggleSideSheet = require(InExperienceSideSheet.Utils.toggleSideSheet)

local Flags = require(InExperienceSideSheet.Flags)
local FFlagSideSheetOpenPeoplePage = Flags.FFlagSideSheetOpenPeoplePage

local function UnibarItem(props)
	local onActivated = React.useCallback(function()
		props.onActivated()
		if FFlagSideSheetOpenPeoplePage then
			closePeoplePageOpenedWithSideSheet()
		end
		toggleSideSheet(false)
		SidesheetAnalytics.logSidesheetClosed(AnalyticsConstants.Source.ItemSelected)
	end, { props.onActivated })

	local ref = React.useRef(nil)
	local createElement = React.createElement
	local props2 = {
		tag = "auto-xy",
		LayoutOrder = props.layoutOrder,
	}
	local iconHost = React.createElement(IconHost, {
		icon = props.icon,
		notification = props.notification,
	})
	local reactCreateElement = React.createElement

	local selection

	if props.disableGamepadDirections then
		selection = {
			NextSelectionLeft = if props.disableGamepadDirections.left then ref else nil,
		}
	else
		selection = nil
	end

	local props3 = {
		tag = "size-full radius-circle",
		ZIndex = 10,
		onActivated = onActivated,
		selection = selection,
		ref = ref,
	}

	local children = {
		IconHost = iconHost,
		ActivationOverlay = reactCreateElement(View, props3),
	}
	return createElement(View, props2, children)
end

return React.memo(UnibarItem)