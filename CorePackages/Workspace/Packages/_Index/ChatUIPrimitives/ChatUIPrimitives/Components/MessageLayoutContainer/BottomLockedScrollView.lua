local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Types = require(ChatUIPrimitives.Types)

local function isNearBottom(scrollingFrame): boolean -- 1 equivalent call inferred from this helper
	local y = scrollingFrame.AbsoluteWindowSize.Y
	local y2 = scrollingFrame.AbsoluteCanvasSize.Y
	if y >= y2 then
		return true
	end
	return scrollingFrame.CanvasPosition.Y / (y2 - y) >= 0.9
end

local function BottomLockedScrollView(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(true)

	local onScroll = props.onScroll
	local onCanvasPositionChanged = React.useCallback(function(scrollingFrame)
		ref2.current = isNearBottom(scrollingFrame) -- inferred equivalent call

		if onScroll and not ref2.current then
			onScroll()
		end
	end, { onScroll })

	local onAbsoluteCanvasSizeChanged = React.useCallback(function(scrollingFrame)
		if ref2.current then
			scrollingFrame.CanvasPosition = Vector2.new(0, 9007199254740992)
		end
	end, {})

	React.useEffect(function()
		local current = ref.current
		if current then
			current.CanvasPosition = Vector2.new(0, 9007199254740992)
		end
	end, {})

	local children = props.children
	if props.contentPadding then
		children = {
			paddedContent = React.createElement(Foundation.View, {
				tag = "auto-y",
				Size = UDim2.fromScale(1, 0),
				padding = props.contentPadding,
			}, props.children),
		}
	end

	return React.createElement(Foundation.ScrollView, {
		tag = "fill",
		Size = props.Size or UDim2.fromScale(1, 1),
		scrollingFrameRef = ref,
		scrollBarVisibility = "Auto",
		selection = if props.selectableRows then { Selectable = false } else nil,
		scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.fromScale(0, 0),
		},
		onCanvasPositionChanged = onCanvasPositionChanged,
		onAbsoluteCanvasSizeChanged = onAbsoluteCanvasSizeChanged,
	}, children)
end

return React.memo(BottomLockedScrollView)