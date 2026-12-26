local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)

local useTokens = Foundation.Hooks.useTokens
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local NavigationBar = UIBlox.App.Navigation.NavigationBar
local NavigationRailV2 = UIBlox.App.Navigation.NavigationRailV2
local NavigationBarAlignment = UIBlox.App.Navigation.Enum.NavigationBarAlignment
local NavigationRailAlignment = UIBlox.App.Navigation.Enum.NavigationRailAlignment

local Placement = require(Package.Enum.Placement)
local AppNavItem = require(Package.Components.AppNavItem)
local StudioCTAIcon = require(Package.Components.StudioCTAIcon)
local Constants = require(Package.Constants)
local VisibilityControl = require(Package.VisibilityControl)
local getScrollAwayEnabled = require(Package.getScrollAwayEnabled)

local AppNavTelemetry = require(Package.Telemetry.AppNavTelemetry)
local webViewRedesignEnabled = game:GetEngineFeature("WebViewRedesignEnabled")
local FFlagAddGamepadBumperNavigation = require(parent.SharedFlags).FFlagAddGamepadBumperNavigation
local FFlagShrinkAppNavBar = require(parent.SharedFlags).FFlagShrinkAppNavBar
local FFlagEnableNavRailTooltipAndTruncation = require(parent.SharedFlags).FFlagEnableNavRailTooltipAndTruncation
local defineFastFlag = game:DefineFastFlag("AppNavBarGateFooterVisibleOnPlacement", false)

local defineFastFlag2 = game:DefineFastFlag("AppNavBarFooterVisibleWithoutScrollAway", false)

local function addItems(menuItems, list, items, selectedIndex: number) -- 1 equivalent call inferred from this helper
	local joined = Cryo.List.join(menuItems, items, list)
	local sum = selectedIndex + #menuItems
	return joined, sum
end

local v = {
	selectedIndex = 1,
	isVisible = true,
	clipsDescendants = true,
}

local function AppNavBar(props)
	local joined = Cryo.Dictionary.join(v, props)

	local tokens = if FFlagEnableNavRailTooltipAndTruncation then useTokens() else nil

	local appPolicy = useAppPolicy(function(p)
		return p.getShowStudioCTA()
	end)
	local roactService = useRoactService(RoactServiceTags.AppEventIngestService)
	local roactService2 = useRoactService(RoactServiceTags.AppLinking)
	local renderIcon = React.useCallback(function(_: boolean, controlState)
		return React.createElement(StudioCTAIcon, {
			controlState = controlState,
			showTooltip = if webViewRedesignEnabled then props.showTooltip else nil,
		})
	end, { if webViewRedesignEnabled then props.showTooltip else nil })
	local onActivated = React.useCallback(function()
		roactService:setRBXEventStream(Constants.STUDIO_CTA_EVENT_CONTEXT, Constants.STUDIO_CTA_EVENT_NAME_OPEN)

		local creatorWebNavUrl = joined.buildCreatorWebNavUrl({ utm_content = "side_bar_blue_icon" })
		roactService2:openURL(creatorWebNavUrl)
	end, { roactService, roactService2, joined.buildCreatorWebNavUrl })

	local menuItems = {}
	local list = {}

	if joined.menuItem ~= nil then
		table.insert(menuItems, joined.menuItem)
	end

	if appPolicy then
		table.insert(list, { isSecondary = true, renderIcon = renderIcon, onActivated = onActivated })
	end

	local items, selection = addItems(menuItems, list, joined.items, joined.selectedIndex) -- inferred equivalent call

	local element
	local renderItem = React.useCallback(function(item, isChecked: boolean)
		return React.createElement(AppNavItem, {
			item = item,
			isChecked = isChecked,
			isCenterPositioned = true,
			hasLabel = true,
			systemBarLabelTextSizeBinding = if FFlagShrinkAppNavBar then nil else joined.systemBarLabelTextSizeBinding,
			fillWidth = if FFlagEnableNavRailTooltipAndTruncation then true else nil,
			enableTooltip = if FFlagEnableNavRailTooltipAndTruncation then false else nil,
		})
	end, { joined.systemBarLabelTextSizeBinding })

	local renderItem2 = React.useCallback(function(item, isChecked: boolean)
		return React.createElement(AppNavItem, {
			item = item,
			isChecked = isChecked,
			isCenterPositioned = false,
			hasLabel = true,
			systemBarLabelTextSizeBinding = if FFlagShrinkAppNavBar then nil else joined.systemBarLabelTextSizeBinding,
			width = if FFlagEnableNavRailTooltipAndTruncation then UDim.new(1, 0) else nil,
			enableTooltip = if FFlagEnableNavRailTooltipAndTruncation then item.labelText ~= nil else nil,
			tooltipSide = if FFlagEnableNavRailTooltipAndTruncation then PopoverSide.Right else nil,
			tooltipAlign = if FFlagEnableNavRailTooltipAndTruncation then PopoverAlign.Center else nil,
		})
	end, { joined.systemBarLabelTextSizeBinding })

	local footerBinding
	if getScrollAwayEnabled() or defineFastFlag2 then
		footerBinding = VisibilityControl.getFooterBinding()
		React.useEffect(
			function()
				local footerVisible
				if defineFastFlag then
					footerVisible = joined.isVisible and joined.placement == Placement.Bottom
				else
					footerVisible = joined.isVisible
				end
				VisibilityControl.setFooterVisible(footerVisible)
			end,
			{ joined.isVisible, if defineFastFlag then joined.placement else nil }
		)
	end
	React.useEffect(
		function()
			local item = items[selection]
			if item ~= nil and item.page ~= nil then
				AppNavTelemetry.logSwitchTabEnd(item.page)
			end
		end,
		{
			items,
			selection,
		}
	)
	React.useEffect(function()
		AppNavTelemetry.logVisibilityEnd(joined.isVisible)
	end, { joined.isVisible })
	React.useEffect(function()
		AppNavTelemetry.logPlacement(joined.placement)
	end, { joined.placement })

	if joined.placement == Placement.Bottom then
		element = React.createElement(NavigationBar, {
			alignment = NavigationBarAlignment.EvenlyDistributed,
			items = items,
			isVisible = joined.isVisible,
			size = joined.size,
			renderItem = renderItem,
			position = joined.position,
			selection = selection,
			clipsDescendants = joined.clipsDescendants,
			animated = true,
			visibility = footerBinding,
			active = true,
			spacing = if FFlagEnableNavRailTooltipAndTruncation then UDim.new(0, tokens.Gap.Small) else nil,
		})
	elseif joined.placement == Placement.Left then
		element = React.createElement(NavigationRailV2, {
			alignment = NavigationRailAlignment.Justified,
			items = items,
			renderItem = renderItem2,
			size = joined.size,
			animated = true,
			isVisible = joined.isVisible,
			position = joined.position,
			selection = selection,
			clipsDescendants = joined.clipsDescendants,
			leadingComponent = if FFlagAddGamepadBumperNavigation then joined.leadingComponent else nil,
			trailingComponent = if FFlagAddGamepadBumperNavigation then joined.trailingComponent else nil,
			spacing = if FFlagEnableNavRailTooltipAndTruncation then UDim.new(0, tokens.Gap.Small) else nil,
		})
	end

	return element
end

return React.memo(AppNavBar)