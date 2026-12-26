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
local Button = Foundation.Button
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableFlyoutMenuRobuxCardRefactor = SharedFlags.FFlagEnableFlyoutMenuRobuxCardRefactor
local FFlagEnableSharedFlyoutRobuxPill = SharedFlags.FFlagEnableSharedFlyoutRobuxPill
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow

local robuxPill = if FFlagEnableSharedFlyoutRobuxPill then require(parent.RobuxPill).RobuxPill else nil

local function numWithCommas(robuxBalance: number): (string, number) -- 1 equivalent call inferred from this helper
	return tostring(robuxBalance):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function RobuxPill(props)
	local tokens = useTokens()
	local dispatch = useDispatch()
	local localization = useLocalization({ buyRobux = "IAPExperience.RobuxUpsell.Action.BuyRobux" })
	local callback = React.useCallback(function()
		props.closeDrawer()
		local v = { name = AppPage.PurchaseRobux }
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
		local robuxPill = FlyoutContentSettings.ItemType.RobuxPill
		FlyoutAnalytics.onFlyoutContentItemClicked({ integrationId = robuxPill, source = "click" })
	end, { props.closeDrawer, dispatch })

	if FFlagEnableSharedFlyoutRobuxPill then
		return React.createElement(robuxPill, {
			layoutOrder = props.layoutOrder,
			robuxBalance = props.robuxBalance,
			buyButtonText = localization.buyRobux,
			onBuyActivated = callback,
			showBorder = not FFlagEnableFlyoutMenuRobuxCardRefactor,

			buyButtonTestId = FFlagLuaAppAddTestIdsForArrow and "--core-ui-flyout-button-buy-robux" or nil,
		})
	end

	local tag = FFlagEnableFlyoutMenuRobuxCardRefactor and "size-full-0 auto-y padding-x-medium padding-y-xlarge"
		or "size-full-0 auto-y padding-xlarge"
	return React.createElement(Foundation.View, {
		tag = tag,
		onActivated = callback,
		testId = "--core-ui-flyout-robux-pill",
		LayoutOrder = props.layoutOrder,
	}, {
		RobuxContainer = React.createElement(
			Foundation.View,
			{ tag = "position-center-left anchor-center-left auto-xy align-y-center row gap-small" },
			{
				RobuxIcon = React.createElement(Icon, {
					name = "icons/common/goldrobux",
					size = IconSize.Medium,
					LayoutOrder = 1,
				}),
				RobuxAmount = React.createElement(Text, {
					Size = UDim2.new(0.5, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					tag = "text-title-large text-align-x-left content-emphasis text-truncate-end",
					Text = numWithCommas(props.robuxBalance), -- inferred equivalent call
					LayoutOrder = 2,
				}),
			}
		),
		BuyRobuxButton = React.createElement(Button, {
			testId = "--core-ui-flyout-button-buy-robux",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			text = localization.buyRobux,
			size = InputSize.Small,
			onActivated = callback,
		}),
		UIStroke = if not FFlagEnableFlyoutMenuRobuxCardRefactor
			then React.createElement("UIStroke", {
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = tokens.Color.Stroke.Default.Transparency,
				Thickness = tokens.Stroke.Standard,
			})
			else nil,

		UICorner = if not FFlagEnableFlyoutMenuRobuxCardRefactor
			then React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			})
			else nil,
	})
end

return React.memo(RobuxPill)