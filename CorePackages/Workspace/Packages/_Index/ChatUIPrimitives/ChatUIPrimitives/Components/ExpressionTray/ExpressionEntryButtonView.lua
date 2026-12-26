local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local v = {
	name = "lightning-bolt",
	variant = "Regular",
}

local function ExpressionEntryButtonView(props)
	if props.isFullWidth then
		return React.createElement(Foundation.Button, {
			fillBehavior = Foundation.Enums.FillBehavior.Fit,
			onActivated = props.onActivated,
			text = props.text or "",
			variant = Foundation.Enums.ButtonVariant.Standard,
			width = UDim.new(1, 0),
			ref = props.buttonRef,
		})
	end

	local icon = props.icon or v
	local icon2 = if props.isActive then { name = icon.name, variant = "Filled" } else icon

	return React.createElement(Foundation.IconButton, {
		icon = icon2,
		variant = Foundation.Enums.ButtonVariant.Standard,
		size = if props.size ~= nil then props.size else Foundation.Enums.InputSize.Small,
		isCircular = true,
		isDisabled = false,
		onActivated = props.onActivated,
		ref = props.buttonRef,
	})
end

return React.memo(ExpressionEntryButtonView)