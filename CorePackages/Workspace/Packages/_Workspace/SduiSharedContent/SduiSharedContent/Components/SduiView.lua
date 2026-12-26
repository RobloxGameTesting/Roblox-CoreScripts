local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)
local SharedFlags = require(parent.SharedFlags)
local FFlagSduiViewContainerRefEnabled = SharedFlags.FFlagSduiViewContainerRefEnabled
local FFlagSduiViewStateLayerAffordance = SharedFlags.FFlagSduiViewStateLayerAffordance

local function SduiView(props)
	return React.createElement(Foundation.View, {
		ref = if FFlagSduiViewContainerRefEnabled then props.containerRef else nil,
		AnchorPoint = props.anchorPoint,
		AutomaticSize = props.automaticSize,
		ClipsDescendants = props.clipsDescendants,
		GroupTransparency = props.groupTransparency,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Rotation = props.rotation,
		Size = props.size,
		SizeConstraint = props.sizeConstraint,
		Visible = props.visible,
		ZIndex = props.zIndex,
		aspectRatio = props.aspectRatio,
		backgroundStyle = props.backgroundStyle,
		cornerRadius = props.cornerRadius,
		cursor = props.cursorType,
		isDisabled = props.isDisabled,
		onActivated = props.onActivated,
		onSecondaryActivated = props.onSecondaryActivated,
		padding = props.padding,
		scale = props.scale,
		selection = if props.selectable ~= nil then { Selectable = props.selectable } else nil,
		selectionGroup = props.selectionGroup,
		stateLayer = if FFlagSduiViewStateLayerAffordance and props.stateLayerAffordance ~= nil
			then { affordance = props.stateLayerAffordance }
			else nil,

		tag = props.tag,
		testId = props.testId,
	}, props.children)
end

return React.memo(SduiView)