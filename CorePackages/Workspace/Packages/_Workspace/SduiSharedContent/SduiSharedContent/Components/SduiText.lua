local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local FFlagSduiTextEmptyFallback = require(parent.SharedFlags).FFlagSduiTextEmptyFallback
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)
local FFlagSduiImageShare = require(parent.SharedFlags).FFlagSduiImageShare

local function SduiText(props)
	return React.createElement(Foundation.Text, {
		AnchorPoint = props.anchorPoint,
		AutomaticSize = props.automaticSize,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		RichText = props.richText,
		Rotation = props.rotation,
		Size = props.size,
		SizeConstraint = props.sizeConstraint,
		Text = if FFlagSduiTextEmptyFallback then props.text or "" else props.text,
		TextScaled = if FFlagSduiImageShare then props.textScaled else nil,
		TextTruncate = props.textTruncate,
		TextWrapped = props.textWrapped,
		TextXAlignment = props.textXAlignment,
		TextYAlignment = props.textYAlignment,
		Visible = props.visible,
		ZIndex = props.zIndex,
		aspectRatio = props.aspectRatio,
		backgroundStyle = props.backgroundStyle,
		cornerRadius = props.cornerRadius,
		cursor = props.cursorType,
		fontStyle = props.fontStyle,
		isDisabled = props.isDisabled,
		onActivated = props.onActivated,
		onSecondaryActivated = props.onSecondaryActivated,
		padding = props.padding,
		scale = props.scale,
		selection = if props.selectable ~= nil then { Selectable = props.selectable } else nil,
		tag = props.tag,
		testId = props.testId,
		textStyle = props.textStyle,
	}, props.children)
end

return SduiText