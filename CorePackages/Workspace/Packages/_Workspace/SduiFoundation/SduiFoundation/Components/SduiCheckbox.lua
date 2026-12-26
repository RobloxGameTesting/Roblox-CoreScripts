local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Checkbox = Foundation.Checkbox

local function SduiCheckbox(props)
	local isChecked, setIsChecked = React.useState(props.isChecked == true)

	local onActivated = props.onActivated
	local onActivated2 = React.useCallback(function(isChecked: boolean)
		setIsChecked(isChecked)
		if onActivated then
			local v = { isChecked = isChecked }
			onActivated(nil, nil, v)
		end
	end, { onActivated })

	return React.createElement(Checkbox, {
		label = props.label or "",
		hint = props.hint,
		isChecked = isChecked,
		isIndeterminate = props.isIndeterminate,
		isDisabled = props.isDisabled,
		onActivated = onActivated2,
		size = props.size,
		placement = props.placement,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex,
		Selectable = props.selectable,
		testId = props.testId or "--sdui-checkbox",
	})
end

return React.memo(SduiCheckbox)