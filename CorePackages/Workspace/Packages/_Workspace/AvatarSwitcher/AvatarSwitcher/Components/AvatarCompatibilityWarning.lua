local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")

local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local FFlagAvatarSwitcherExpiredItemsWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherExpiredItemsWarning

local function AvatarCompatibilityWarning(props)
	local tokens = useTokens()
	local localization = useLocalization({
		partiallyUnsupported = if FFlagAvatarSwitcherExpiredItemsWarning
			then nil
			else "Feature.AvatarSwitcher.Message.PartiallyUnsupported",

		message = if FFlagAvatarSwitcherExpiredItemsWarning then props.message else nil,
	})

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
	}, {
		InfoIcon = React.createElement(Foundation.Image, {
			Image = "icons/actions/info",
			Size = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
			LayoutOrder = 1,
		}),

		CompatibilityWarning = React.createElement(Foundation.Text, {
			tag = "auto-y position-top-right anchor-top-right text-caption-small text-wrap text-align-x-left padding-top-xsmall",
			Size = UDim2.new(1, -tokens.Size.Size_500 - tokens.Gap.Small, 0, 0),
			Text = if FFlagAvatarSwitcherExpiredItemsWarning
				then localization.message
				else localization.partiallyUnsupported,
			LayoutOrder = 2,
		}),
	})
end

return AvatarCompatibilityWarning