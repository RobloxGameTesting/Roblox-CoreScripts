local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local getMaxMiddleHeight = require(script.Parent.getMaxMiddleHeight)
local SCROLL_GAP = getMaxMiddleHeight.SCROLL_GAP

local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal

local function ScrollablePartialPageModalView(props)
	local props2 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}
	props2[React.Tag] = "data-testid=ScrollablePartialPageModalView"
	props2[React.Change.AbsoluteSize] = props.onHostSizeChanged

	return React.createElement("Frame", props2, {
		Modal = React.createElement(PartialPageModal, props.modalProps, {
			ScrollingMiddle = React.createElement("ScrollingFrame", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, props.visibleHeight or 0),
				AutomaticSize = if props.visibleHeight == nil then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
				CanvasSize = UDim2.new(0, 0, 0, props.contentHeight or 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarThickness = props.scrollBarThickness,
				ScrollBarImageColor3 = props.scrollBarColor,
				ScrollBarImageTransparency = props.scrollBarTransparency,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Selectable = false,
				ref = props.scrollingFrameRef,
			}, {
				Content = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					ref = props.contentRef,
					[React.Change.AbsoluteSize] = props.onContentSizeChanged,
				}, props.children),
			}),
			ScrollGap = if props.isCapped
				then React.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, SCROLL_GAP),
					BackgroundTransparency = 1,
				})
				else nil,
		}),
	})
end

return ScrollablePartialPageModalView