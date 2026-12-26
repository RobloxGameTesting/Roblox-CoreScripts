local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRevealProgress = require(ProfilePlatform.Components.InspectAvatar.SpinnableAvatarViewport.useRevealProgress)

local Chip = Foundation.Chip
local View = Foundation.View
local usePreferences = Foundation.Hooks.usePreferences
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconName = Foundation.Enums.IconName

local ids = { "ShopChip" }

local function InspectAvatarShopChip(props)
	local localization = useLocalization({ label = "Feature.Profile.Header.InspectAndBuy.Tooltip" })

	local chip = React.createElement(Chip, {
		text = localization.label,
		leading = IconName.ShoppingCart,
		size = ChipSize.Small,
		variant = ChipVariant.Utility,
		onActivated = props.onActivated,
		testId = "InspectAvatarShopChip",
	})

	local reducedMotion = usePreferences().reducedMotion == true
	local progress = useRevealProgress({ ids = ids, isShown = props.isReady, isInstant = reducedMotion }).progress
	local fade = props.fade
	local groupTransparency = React.useMemo(function()
		local hidden = progress:map(function(value)
			return 1 - (value.ShopChip or 0)
		end)
		if fade then
			return (React.joinBindings({ hidden = hidden, fade = fade }):map(function(value)
				return math.max(value.hidden, value.fade)
			end))
		end
		return hidden
	end, { progress, fade })
	local visible = React.useMemo(function()
		return groupTransparency:map(function(value: number)
			return value < 0.99
		end)
	end, { groupTransparency })

	return React.createElement(View, {
		tag = "anchor-bottom-right auto-xy radius-circle bg-over-media-100",
		Position = UDim2.new(1, -12, 1, -(12 + (props.bottomInset or 0))),
		ZIndex = 5,
		GroupTransparency = groupTransparency,
		Visible = visible,
	}, { Chip = chip })
end

return InspectAvatarShopChip