local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local InputSize = Foundation.Enums.InputSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local StateLayerMode = Foundation.Enums.StateLayerMode
local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View

local Constants = require(PeopleReactView.Constants)

local function CardTooltip(props)
	local tokens = useTokens()

	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait

	local udim = React.useMemo(function()
		return if isPortrait then UDim2.fromScale(1, 0) else UDim2.fromScale(1.75, 0)
	end, { isPortrait })

	local localization = useLocalization({
		title = Constants.PEOPLEPAGE.CARD_TOOLTIP.LOCALIZED_STRINGS.BUY_WHAT_THEYRE_WEARING,
		description = Constants.PEOPLEPAGE.CARD_TOOLTIP.LOCALIZED_STRINGS.SELECT_AVATAR_TO_CHECKOUT_ITEMS,
		secondaryDescription = Constants.PEOPLEPAGE.CARD_TOOLTIP.LOCALIZED_STRINGS.SELECT_USERNAME_TO_VIEW_PROFILE,
		ok = Constants.PEOPLEPAGE.CARD_TOOLTIP.LOCALIZED_STRINGS.OK,
	})

	return React.createElement(View, {
		tag = "auto-y radius-medium",
		backgroundStyle = tokens.Inverse.Surface.Surface_0,
		Position = UDim2.new(1, tokens.Size.Size_300, 0, 0),
		Size = udim,
		stateLayer = { mode = StateLayerMode.Inverse },
		ZIndex = 2,
	}, {
		Content = React.createElement(
			View,
			{ tag = "size-full-0 auto-y col gap-medium padding-medium" },
			{
				Title = React.createElement(Text, {
					tag = "size-full-0 auto-y text-title-large content-inverse-emphasis text-align-x-left text-wrap",
					Text = localization.title,
					LayoutOrder = 1,
				}),
				Description = React.createElement(Text, {
					tag = "size-full-0 auto-y text-body-medium content-inverse-default text-align-x-left text-wrap",
					Text = localization.description,
					LayoutOrder = 2,
				}),
				SecondaryDescription = React.createElement(Text, {
					tag = "size-full-0 auto-y text-body-medium content-inverse-default text-align-x-left text-wrap",
					Text = localization.secondaryDescription,
					LayoutOrder = 3,
				}),
				Action = React.createElement(Button, {
					text = localization.ok,
					size = InputSize.Medium,
					width = UDim.new(1, 0),
					variant = ButtonVariant.Emphasis,
					LayoutOrder = 4,
					onActivated = props.action,
				}),
			}
		),
		Arrow = React.createElement(View, {
			tag = "size-200 radius-xsmall",
			backgroundStyle = tokens.Inverse.Surface.Surface_0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 1, 0.5, 0),
			Rotation = 45,
			stateLayer = { mode = StateLayerMode.Inverse },
		}),
	})
end

return CardTooltip