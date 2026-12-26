local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local IconButton = Foundation.IconButton

local function fn() end

local function SduiIconButton(props)
	if not props.icon or not props.icon.name then
		return nil
	end

	return React.createElement(IconButton, {
		icon = props.icon,
		isCircular = props.isCircular,
		width = props.width,
		size = props.size,
		variant = props.variant,
		onActivated = props.onActivated or fn,
		LayoutOrder = props.layoutOrder,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		Visible = props.visible,
		ZIndex = props.zIndex,
		isDisabled = props.isDisabled,
		testId = props.testId,
	})
end

return React.memo(SduiIconButton)