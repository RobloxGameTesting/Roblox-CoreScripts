local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local Badge = Foundation.Badge

local FFlagSduiBadgeShape = require(parent.SharedFlags).FFlagSduiBadgeShape

local function SduiBadge(props)
	return React.createElement(Badge, {
		text = props.text,
		icon = props.icon,
		variant = props.variant,
		shape = if FFlagSduiBadgeShape then props.shape else nil,
		testId = props.testId,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		onAbsolutePositionChanged = props.onAbsolutePositionChanged,
		AnchorPoint = props.anchorPoint,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Visible = props.visible,
		ZIndex = props.zIndex,
	})
end

return React.memo(SduiBadge)