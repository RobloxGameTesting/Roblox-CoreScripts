local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local AppNavBar = require(parent.AppNavBar)
local useNavBarPlacement = AppNavBar.useNavBarPlacement
local Placement = AppNavBar.Placement
local FlyoutHamburgerButton = require(script.Parent.FlyoutHamburgerButton)
local Constants = require(script.Parent.Parent.Constants)

local defineFastFlag = game:DefineFastFlag("EnableHomeBetaBadge", false)
local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab

local function FlyoutLeftHeader(props)
	local tokens = useTokens()
	local size_500 = tokens.Size.Size_500
	local vector2 = Vector2.new(size_500 * Constants.ROBLOX_LOGO_ASPECT_RATIO, size_500)

	local navBarPlacement = useNavBarPlacement()
	local isBottom = navBarPlacement == Placement.Bottom

	local text = useAppPolicy(function(p)
		return p.getCoreContentBadgeText()
	end)

	local v = text and text ~= ""

	local alwaysShowLogo = props.alwaysShowLogo
		or props.routeName == AppPage.Home
		or FFlagAppIaHomeSubTab and props.routeName == NavigationRodux.Constants.HomeContainerName

	local v2 = props.isFlyoutEntrypointEnabled and isBottom

	local coreContentBadge
	if alwaysShowLogo and v then
		coreContentBadge = React.createElement(
			Foundation.View,
			{ tag = "auto-xy padding-x-xsmall padding-y-xxsmall radius-small bg-system-contrast", LayoutOrder = 3 },
			{
				Text = React.createElement(Foundation.Text, {
					Text = text,
					tag = "auto-xy text-title-small",
					textStyle = tokens.Color.Surface.Surface_0,
				}),
			}
		)
	end

	local betaBadge
	if defineFastFlag and props.isRobloxLogoEnabled and alwaysShowLogo then
		betaBadge = React.createElement(
			Foundation.View,
			{ LayoutOrder = 4, tag = "auto-xy padding-xxsmall stroke-standard stroke-emphasis radius-small" },
			{
				Text = React.createElement(Foundation.Text, {
					Text = "Beta",
					tag = "auto-xy text-body-small content-emphasis",
				}),
			}
		)
	end

	return React.createElement(
		Foundation.View,
		{ tag = "auto-xy row align-x-left align-y-center" },
		{
			FlyoutHamburgerButton = if v2
				then React.createElement(FlyoutHamburgerButton, {
					titleText = props.titleText,
					LayoutOrder = 1,
					isAlternateEntryPointEnabled = props.isAlternateEntryPointEnabled,
				})
				else nil,

			TitleOrRobloxLogoFrame = if alwaysShowLogo
				then (if props.useHeaderLogo then React.createElement(require(script.Parent.HeaderLogo)) else React.createElement(Foundation.Image, {
					LayoutOrder = 2,
					tag = "size-full-full",
					Image = "icons/logo/letterform",
					imageStyle = tokens.Color.Content.Emphasis,
					Size = UDim2.fromOffset(vector2.X, vector2.Y),
				}))
				elseif props.titleText then React.createElement(Foundation.Text, {
					tag = "auto-xy text-heading-large content-emphasis",
					LayoutOrder = 2,
					Text = props.titleText,
				})
				else nil,

			Badges = React.createElement(
				Foundation.View,
				{ tag = "row align-y-center gap-xsmall auto-xy padding-left-xsmall", LayoutOrder = 3 },
				{
					CoreContentBadge = coreContentBadge,
					BetaBadge = betaBadge,
				}
			),
		}
	)
end

return FlyoutLeftHeader