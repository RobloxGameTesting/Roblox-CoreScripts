local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Chip = Foundation.Chip

local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconName = Foundation.Enums.IconName

local function CreatorCreditBalanceChipView(props)
	if props.balanceText == nil then
		return nil
	end
	return React.createElement(Chip, {
		text = props.balanceText,
		leading = IconName.Robux,
		variant = ChipVariant.Standard,
		size = ChipSize.Medium,
		onActivated = props.onActivated,
		testId = "creator-credit-balance-chip",
	})
end

return CreatorCreditBalanceChipView