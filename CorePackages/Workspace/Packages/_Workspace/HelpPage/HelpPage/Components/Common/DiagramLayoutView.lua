local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local View = Foundation.View

local function DiagramLayoutView(props)
	local layout = props.layout
	local tokens = Foundation.Hooks.useTokens()
	local xOffset = if layout.columnWidth == 0.5 then -tokens.Gap.XXLarge else 0
	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		padding = { top = layout.topPadding, bottom = layout.bottomPadding },
		onAbsoluteSizeChanged = props.onSizeChanged,
		testId = props.testId,
	}, {
		LeftColContainer = React.createElement(View, {
			tag = { ["auto-y"] = layout.columnWidth ~= nil, ["auto-xy"] = layout.columnWidth == nil },
			Size = if layout.columnWidth then UDim2.new(layout.columnWidth, xOffset, 0, 0) else nil,
			padding = { top = layout.columnTopPadding },
			AnchorPoint = layout.leftAnchor,
			Position = layout.leftPosition,
			scale = layout.columnScale,
			testId = if props.testId then props.testId .. "LeftColumn" else nil,
			onAbsoluteSizeChanged = props.onLeftSizeChanged,
		}, { LeftCol = props.left }),
		ImageComponentContainer = React.createElement(View, {
			tag = "anchor-top-center",
			Position = UDim2.new(0.5, 0, 0, layout.diagramOffsetY or 0),
			Size = UDim2.fromOffset(layout.diagramSize.X, layout.diagramSize.Y),
			testId = props.diagramTestId,
		}, {
			ImageComponent = if props.renderDiagram then props.renderDiagram(layout.diagramSize) else props.diagram,
		}),
		RightColContainer = React.createElement(View, {
			tag = { ["auto-y"] = layout.columnWidth ~= nil, ["auto-xy"] = layout.columnWidth == nil },
			Size = if layout.columnWidth then UDim2.new(layout.columnWidth, xOffset, 0, 0) else nil,
			padding = { top = layout.columnTopPadding },
			AnchorPoint = layout.rightAnchor,
			Position = layout.rightPosition,
			scale = layout.columnScale,
			testId = if props.testId then props.testId .. "RightColumn" else nil,
			onAbsoluteSizeChanged = props.onRightSizeChanged,
		}, { RightCol = props.right }),
	})
end

return React.memo(DiagramLayoutView)