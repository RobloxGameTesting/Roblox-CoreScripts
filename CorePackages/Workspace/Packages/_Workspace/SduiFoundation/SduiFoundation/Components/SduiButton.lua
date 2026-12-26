local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback

local function SduiButton(props)
	return React.createElement(Foundation.Button, {
		ref = if FFlagLuaAppSduiGameTileFeedback then props.buttonRef else nil,
		AnchorPoint = props.anchorPoint,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Selectable = props.selectable,
		Visible = props.visible,
		ZIndex = props.zIndex,
		cursor = props.cursorType,
		fillBehavior = props.fillBehavior,
		icon = props.icon,
		inputDelay = props.inputDelay,
		isDisabled = props.isDisabled,
		isLoading = props.isLoading,
		onActivated = props.onActivated,
		size = props.size,
		tag = props.tag,
		testId = props.testId,
		text = props.text,
		variant = props.variant,
		width = props.width,
	})
end

return SduiButton