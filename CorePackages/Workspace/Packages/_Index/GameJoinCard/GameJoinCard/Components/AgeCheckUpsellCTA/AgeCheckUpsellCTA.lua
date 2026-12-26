local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local Button = Foundation.Button
local Divider = Foundation.Divider
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local DividerVariant = Foundation.Enums.DividerVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize

local useLocalization = Localization.Hooks.useLocalization
local SharedFlags = require(parent.SharedFlags)
local FFlagMobileGameJoinCardGamepadSupport = SharedFlags.FFlagMobileGameJoinCardGamepadSupport
local FFlagDesktopGameJoinCardGamepadSupport = SharedFlags.FFlagDesktopGameJoinCardGamepadSupport
local v = FFlagMobileGameJoinCardGamepadSupport or FFlagDesktopGameJoinCardGamepadSupport

local function AgeCheckUpsellCTA(props)
	local localization = useLocalization({
		unlock = "Feature.ExperienceDetails.PlayButtonText.Unlock",
		bodyText = "Feature.FAE.CheckIfYouCanJoinGame",
	})

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
	}, {
		Banner = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y", LayoutOrder = 1 },
			{
				TopDivider = React.createElement(Divider, {
					variant = DividerVariant.Default,
					LayoutOrder = 1,
				}),
				BannerContent = React.createElement(
					View,
					{
						tag = "row align-x-left align-y-center gap-medium size-full-0 auto-y padding-y-medium",
						LayoutOrder = 2,
					},
					{
						BannerIcon = React.createElement(Icon, {
							tag = "content-emphasis",
							name = IconName.LockClosed,
							size = IconSize.Large,
							variant = IconVariant.Regular,
						}),
						BannerText = React.createElement(Text, {
							tag = "shrink auto-xy text-wrap text-align-x-left text-body-medium content-emphasis",
							Text = localization.bodyText,
						}),
					}
				),
			}
		),
		UnlockButton = React.createElement(Button, {
			ref = if v then props.focusRef else nil,
			text = localization.unlock,
			onActivated = props.onUnlockPressed,
			variant = ButtonVariant.Emphasis,
			inputSize = InputSize.Medium,
			width = UDim.new(1, 0),
			LayoutOrder = 2,
		}),
	})
end

return AgeCheckUpsellCTA