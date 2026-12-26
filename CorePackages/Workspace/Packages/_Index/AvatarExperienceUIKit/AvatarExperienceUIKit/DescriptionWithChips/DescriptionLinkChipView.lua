local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Chip = Foundation.Chip
local ChipSize = Foundation.Enums.ChipSize

local function DescriptionLinkChipView(props, p)
	return React.createElement(Chip, {
		text = props.text,
		leading = props.icon,
		size = ChipSize.Small,
		onActivated = props.onActivated,
		isDisabled = props.isInvalid,
		LayoutOrder = props.LayoutOrder,
		testId = props.isInvalid and "--item-description-link-chip-invalid" or "--item-description-link-chip",
		ref = if props.isInvalid then nil else p,
	})
end

return React.forwardRef(DescriptionLinkChipView)