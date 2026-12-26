local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ChipGroupVariant = require(Foundation.Enums.ChipGroupVariant)

local ChipSize = require(Foundation.Enums.ChipSize)

local ChipVariant = require(Foundation.Enums.ChipVariant)

local Accessory = require(Foundation.Components.Chip.Accessory)

local Chip = require(Foundation.Components.Chip)
local OverflowScrollContainer = require(Foundation.Components.OverflowScrollContainer)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useChipGroupVariants = require(Foundation.Components.ChipGroup.useChipGroupVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	size = ChipSize.Medium,
	variant = ChipGroupVariant.Row,
	testId = "--foundation-chip-group",
}

local function ChipGroup(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local chipGroupVariants = useChipGroupVariants(tokens, result.variant, result.size)
	local size = result.size
	local children = {}
	for layoutOrder, chip in result.chips do
		children[`Chip{layoutOrder}`] = React.createElement(Chip, {
			text = chip.text,
			leading = chip.leading,
			trailing = chip.trailing,
			onActivated = chip.onActivated,
			isChecked = chip.isChecked,
			variant = chip.variant,
			size = size,
			LayoutOrder = layoutOrder,
			testId = `{result.testId}--chip-{layoutOrder}`,
		})
	end

	local chipContainer = React.createElement(View, {
		tag = "auto-xy",
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, chipGroupVariants.gap),
			Wraps = chipGroupVariants.isWrapped,
		},
	}, children)

	if chipGroupVariants.isWrapped then
		return React.createElement(
			View,
			withCommonProps(result, {
				tag = "size-full-0 auto-y",
				ref = ref,
			}),
			{ ChipContainer = chipContainer }
		)
	end

	return React.createElement(
		OverflowScrollContainer,
		withCommonProps(result, {
			size = result.size,
			ref = ref,
		}),
		{ ChipContainer = chipContainer }
	)
end

return React.memo(React.forwardRef(ChipGroup))