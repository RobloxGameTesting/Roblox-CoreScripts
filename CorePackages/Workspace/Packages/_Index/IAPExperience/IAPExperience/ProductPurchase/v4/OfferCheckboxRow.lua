local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Checkbox = Foundation.Checkbox
local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local BadgeShape = Foundation.Enums.BadgeShape
local IconVariant = Foundation.Enums.IconVariant
local IconPosition = Foundation.Enums.IconPosition
local useTokens = Foundation.Hooks.useTokens

local BuilderIcons = require(parent.BuilderIcons)

local InExperienceOffers = require(parent.InExperienceOffers)
local useRemainingTimeText = InExperienceOffers.Hooks.useRemainingTimeText

local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagEnableInExperienceOfferExpiryBadge = require(parent.SharedFlags).FFlagEnableInExperienceOfferExpiryBadge

local function OfferCheckboxRow(props)
	local tokens = useTokens()
	local timeRemaining = useRemainingTimeText(props.expirationTimeUtc)

	local localization = useLocalization({
		endTime = { "Feature.InExperienceShop.Label.EndTime", timeRemaining = timeRemaining or "" },
	})

	local layoutOrder = props.LayoutOrder or 0

	return React.createElement(View, {
		tag = "row wrap align-x-left items-center gap-small size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		padding = { right = UDim.new(0, tokens.Size.Size_400 + tokens.Gap.Medium) },
	}, {
		Checkbox = React.createElement(Checkbox, {
			LayoutOrder = layoutOrder,
			size = Foundation.Enums.InputSize.XSmall,
			label = props.label,
			isChecked = props.isChecked,
			isDisabled = props.isDisabled,
			onActivated = props.onActivated,
		}),
		ExpiryBadge = if FFlagEnableInExperienceOfferExpiryBadge and timeRemaining ~= nil
			then React.createElement(Badge, {
				LayoutOrder = layoutOrder + 1,
				icon = {
					name = BuilderIcons.Icon.Clock,
					variant = IconVariant.Filled,
					position = IconPosition.Left,
				},
				text = localization.endTime,
				variant = BadgeVariant.Standard,
				shape = BadgeShape.Box,
			})
			else nil,
	})
end

return OfferCheckboxRow