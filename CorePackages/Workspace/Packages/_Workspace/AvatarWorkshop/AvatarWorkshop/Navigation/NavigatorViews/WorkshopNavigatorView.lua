local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local RoactNavigation = require(parent.RoactNavigation)
local React = require(parent.React)

local NavigationTypes = require(AvatarWorkshop.Navigation.NavigationTypes)
local WorkshopWindowContext = require(AvatarWorkshop.Contexts.WorkshopWindowContext)
local HorizontalLayout = require(AvatarWorkshop.Components.HorizontalLayout)
local VerticalLayout = require(AvatarWorkshop.Components.VerticalLayout)
local TopBar = require(AvatarWorkshop.Components.TopBar)
local CurrentAvatarPreview = require(AvatarWorkshop.Components.AvatarPreview.CurrentAvatarPreview)
local SaveAvatarFlow = require(AvatarWorkshop.Components.SaveAvatarFlow.SaveAvatarFlow)
local WorkshopToastHost = require(AvatarWorkshop.Components.WorkshopToastHost.WorkshopToastHost)
local ScreenTitles = require(AvatarWorkshop.Constants.ScreenTitles)
local AvatarCompatibilityState = require(AvatarWorkshop.Enums.AvatarCompatibilityState)
local useAvatarCompatibility = require(AvatarWorkshop.Hooks.useAvatarCompatibility)
local FFlagAvatarWorkshopCompatibilityWarnings = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopCompatibilityWarnings)
local getActiveLeafRoute = require(AvatarWorkshop.Navigation.getActiveLeafRoute)
local getActiveRoute = require(AvatarWorkshop.Navigation.getActiveRoute)
local FFlagAvatarWorkshopPreviewCategoryFocus = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewCategoryFocus)
local useWorkshopSessionCounters = require(AvatarWorkshop.Telemetry.useWorkshopSessionCounters)
local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)
local FFlagAlignSideSheetWindowCloseRight = require(parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight
local FFlagAvatarWorkshopAlignCloseRight = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopAlignCloseRight)
local v = FFlagAlignSideSheetWindowCloseRight or FFlagAvatarWorkshopAlignCloseRight

local function WorkshopLayout(props)
	local workshopWindow = React.useContext(WorkshopWindowContext)
	local avatarCompatibility = if FFlagAvatarWorkshopCompatibilityWarnings then useAvatarCompatibility() else nil

	local navigation = props.navigation
	local activeRoute = getActiveRoute(navigation)
	local routeName = activeRoute.routeName
	local routeName2 = navigation.state.routes[1].routeName
	local props2
	if FFlagAvatarWorkshopPreviewCategoryFocus then
		local params = getActiveLeafRoute(navigation.state).params
		props2 = { pageData = if params then params.pageData else nil }
	end

	local v2 = v and not workshopWindow.verticalLayout and routeName == routeName2

	local headerSlot = React.createElement(TopBar, {
		titleKey = ScreenTitles[routeName],
		onClose = workshopWindow.onClose,
		onBack = if routeName ~= routeName2
			then function()
				navigation.navigate(routeName2)
			end
			else nil,
		hideClose = if v then v2 else nil,
	})

	local content = React.createElement(RoactNavigation.RobloxSwitchView, props)
	local descriptor = props.descriptors[activeRoute.key]
	local options = if descriptor then descriptor.options else nil
	local actionBar = if options then options.actionBar else nil

	local isPresetAvatars = FFlagAvatarWorkshopCompatibilityWarnings
		and avatarCompatibility ~= nil
		and avatarCompatibility.state == AvatarCompatibilityState.PresetAvatars
	local actionBar2 = if actionBar and not isPresetAvatars then React.createElement(actionBar) else nil

	if workshopWindow.verticalLayout then
		return React.createElement(VerticalLayout, {
			headerSlot = headerSlot,
			topItemSlot = React.createElement(CurrentAvatarPreview, props2),
			bottomItemSlot = React.createElement(
				Foundation.View,
				{ tag = "size-full-full padding-top-xlarge" },
				{ Content = content }
			),
			footerSlot = if actionBar2
				then React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y padding-top-medium padding-x-xlarge padding-bottom-large" },
					{ ActionBar = actionBar2 }
				)
				else nil,
		})
	end

	return React.createElement(HorizontalLayout, {
		headerSlot = headerSlot,
		onClose = if v2 then workshopWindow.onClose else nil,
		leftItemSlot = React.createElement(
			Foundation.View,
			{ tag = "size-full-full" },
			{ Content = content }
		),
		rightItemSlot = React.createElement(
			Foundation.View,
			{ tag = "col size-full-full" },
			{
				Preview = React.createElement(
					Foundation.View,
					{ tag = "fill size-full-0", LayoutOrder = 1 },
					{
						AvatarPreview = React.createElement(CurrentAvatarPreview, props2),
					}
				),
				ActionBar = if actionBar2
					then React.createElement(
						Foundation.View,
						{ tag = "size-full-0 auto-y padding-medium", LayoutOrder = 2 },
						{ ActionBar = actionBar2 }
					)
					else nil,
			}
		),
	})
end

local function WorkshopNavigatorView(props)
	if FFlagAvatarWorkshopTelemetry then
		useWorkshopSessionCounters(getActiveRoute(props.navigation).routeName)
	end

	return React.createElement(
		Foundation.View,
		{ tag = "size-full-full" },
		{
			Layout = React.createElement(WorkshopLayout, props),
			SaveAvatarFlow = React.createElement(SaveAvatarFlow),
			Toast = React.createElement(WorkshopToastHost),
		}
	)
end

return WorkshopNavigatorView