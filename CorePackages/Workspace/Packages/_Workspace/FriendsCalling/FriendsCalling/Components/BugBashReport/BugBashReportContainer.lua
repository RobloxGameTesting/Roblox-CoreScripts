local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local BugBashReportView = require(script.Parent.BugBashReportView)
local useBugBashReportViewModel = require(script.Parent.useBugBashReportViewModel)

local function InExperienceFocusNavigation(props)
	local value = React.useState(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end)
	React.useEffect(function()
		return function()
			value:teardown()
		end
	end, { value })

	return React.createElement(ReactFocusNavigation.FocusNavigationContext.Provider, {
		value = value,
	}, {
		FocusNavigableSurfaceRegistry = React.createElement(
			FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider,
			nil,
			props.children
		),
	})
end

local function BugBashReportContainer(props)
	local bugBashReportViewModel = useBugBashReportViewModel(props)
	local bugBashReport = React.createElement(BugBashReportView, bugBashReportViewModel)
	if props.isInExperience then
		return React.createElement(InExperienceFocusNavigation, nil, { BugBashReport = bugBashReport })
	end
	return bugBashReport
end

return BugBashReportContainer