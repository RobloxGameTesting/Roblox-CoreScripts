local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local Chip = Foundation.Chip

local FFlagSduiChipAccessoryProps = require(parent.SharedFlags).FFlagSduiChipAccessoryProps
local FFlagSduiChipSizeAndVariant = require(parent.SharedFlags).FFlagSduiChipSizeAndVariant

local function SduiChip(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local position = props.position

	local leading
	if FFlagSduiChipAccessoryProps and props.leading then
		leading = props.leading
	elseif props.leadingIconName then
		if props.leadingIconVariant or props.leadingIsCircular or props.leadingOnActivated then
			leading = {
				iconName = props.leadingIconName,
				iconVariant = props.leadingIconVariant,
				isCircular = props.leadingIsCircular,
				onActivated = props.leadingOnActivated,
			}
		else
			leading = props.leadingIconName
		end
	end

	local trailing
	if FFlagSduiChipAccessoryProps and props.trailing then
		trailing = props.trailing
	elseif props.trailingIconName then
		if props.trailingIconVariant or props.trailingIsCircular or props.trailingOnActivated then
			trailing = {
				iconName = props.trailingIconName,
				iconVariant = props.trailingIconVariant,
				isCircular = props.trailingIsCircular,
				onActivated = props.trailingOnActivated,
			}
		else
			trailing = props.trailingIconName
		end
	end

	return React.createElement(Chip, {
		text = props.text,
		leading = leading,
		trailing = trailing,
		onActivated = props.onActivated,
		isChecked = props.isChecked,
		Selectable = props.selectable,
		size = if FFlagSduiChipSizeAndVariant then props.chipSize else props.size,
		variant = if FFlagSduiChipSizeAndVariant then props.variant else nil,
		LayoutOrder = layoutOrder,
		AnchorPoint = anchorPoint,
		Position = position,
	})
end

return React.memo(SduiChip)