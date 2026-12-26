local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName
local usePlaceholderLocalization = require(script.Parent.Parent.Hooks.usePlaceholderLocalization)
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagBlackbirdUpdateStringFlyoutMenu = SharedFlags.FFlagBlackbirdUpdateStringFlyoutMenu
local defineFastFlag = game:DefineFastFlag("FixFlyoutMenuTextWrap", false)
local defineFastFlag2 = game:DefineFastFlag("FlyoutBlackbirdBannerFlexLayout", false)

local function BlackbirdUpsellBanner(props)
	local tokens = useTokens()
	local dispatch = useDispatch()

	local localization
	if FFlagBlackbirdUpdateStringFlyoutMenu then
		localization = useLocalization({
			bannerText = "Feature.RobloxSubscription.Description.ExclusiveBenefits",
		})
	else
		localization = usePlaceholderLocalization({
			bannerText = "Feature.RobloxSubscription.Description.ExclusiveBenefits",
		})
	end

	local onActivated = React.useCallback(function()
		props.closeDrawer()
		local v = { name = AppPage.Blackbird }
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
		local blackbird = FlyoutContentSettings.ItemType.Blackbird
		if blackbird then
			FlyoutAnalytics.onFlyoutContentItemClicked({ integrationId = blackbird, source = "click" })
		end
	end, { props.closeDrawer })

	if defineFastFlag and defineFastFlag2 then
		return React.createElement(Foundation.View, {
			tag = "row align-y-center gap-medium size-full-0 auto-y padding-x-medium padding-y-xlarge",
			onActivated = onActivated,
			testId = "--core-ui-flyout-blackbird-upsell",
			LayoutOrder = props.layoutOrder,
		}, {
			BlackbirdIcon = React.createElement(Icon, {
				style = tokens.Color.Content.Emphasis,
				name = IconName.RobloxPlus,
				size = IconSize.Medium,
				LayoutOrder = 1,
			}),
			BannerText = React.createElement(Text, {
				tag = "fill auto-y text-body-small text-wrap text-align-x-left content-emphasis",
				Text = localization.bannerText,
				LayoutOrder = 2,
			}),
			ChevronIcon = React.createElement(Icon, {
				name = IconName.ChevronLargeRight,
				size = IconSize.Medium,
				style = tokens.Color.Content.Default,
				LayoutOrder = 3,
			}),
		})
	end
	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y padding-x-medium padding-y-xlarge",
		onActivated = onActivated,
		testId = "--core-ui-flyout-blackbird-upsell",
		LayoutOrder = props.layoutOrder,
	}, {
		ContentContainer = React.createElement(
			Foundation.View,
			{ tag = "position-center-left anchor-center-left auto-xy align-y-center row gap-medium" },
			{
				BlackbirdIcon = React.createElement(Icon, {
					style = tokens.Color.Content.Emphasis,
					name = IconName.RobloxPlus,
					size = IconSize.Medium,
					LayoutOrder = 1,
				}),
				BannerText = React.createElement(Text, {
					Size = if defineFastFlag then UDim2.new(0.75, 0, 0, 0) else UDim2.new(0.65, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					tag = "text-body-small text-align-x-left text-wrap content-emphasis",
					Text = localization.bannerText,
					LayoutOrder = 2,
				}),
			}
		),
		ChevronIcon = React.createElement(Icon, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			name = IconName.ChevronLargeRight,
			size = IconSize.Medium,
			style = tokens.Color.Content.Default,
		}),
	})
end

return BlackbirdUpsellBanner