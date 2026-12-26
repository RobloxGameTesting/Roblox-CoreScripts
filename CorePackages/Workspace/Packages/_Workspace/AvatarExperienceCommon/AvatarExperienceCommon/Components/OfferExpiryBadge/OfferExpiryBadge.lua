local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local BuilderIcons = require(parent.BuilderIcons)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useRemainingTimeText = require(AvatarExperienceCommon.Hooks.useRemainingTimeText)

local BadgeVariant = Foundation.Enums.BadgeVariant
local BadgeShape = Foundation.Enums.BadgeShape
local IconVariant = Foundation.Enums.IconVariant
local IconPosition = Foundation.Enums.IconPosition

local function OfferExpiryBadge(props)
	local timeRemaining = useRemainingTimeText(props.expirationTimeInUTC)
	local localization = useLocalization({
		endTime = { "Feature.InExperienceShop.Label.EndTime", timeRemaining = timeRemaining or "" },
	})

	if timeRemaining ~= nil then
		return (React.createElement(Foundation.Badge, {
			LayoutOrder = props.layoutOrder,
			icon = {
				name = BuilderIcons.Icon.Clock,
				variant = IconVariant.Filled,
				position = IconPosition.Left,
			},
			text = localization.endTime,
			variant = BadgeVariant.Standard,
			shape = BadgeShape.Box,
		}))
	end
	return nil
end

return OfferExpiryBadge