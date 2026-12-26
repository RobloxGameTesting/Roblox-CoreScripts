local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Types = require(Foundation.Components.Types)
local withDefaults = require(Foundation.Utility.withDefaults)
local withGuiObjectProps = require(Foundation.Utility.withGuiObjectProps)

local useCursor = require(Foundation.Providers.Cursor.useCursor)
local useStyleTags = require(Foundation.Providers.Style.useStyleTags)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Visibility = require(Foundation.Enums.Visibility)

local ControlState = require(Foundation.Enums.ControlState)

local v = { frequency = 2 }

local v2 = { scrollBarVisibility = "Auto" }

local function ScrollingFrame(props, ref)
	local scrollingFrame = withDefaults(props, v2)
	local result = withGuiObjectProps({ selection = scrollingFrame.selection }, {})
	local tokens = useTokens()
	local styleTags = useStyleTags(props.tag)
	local shift_400 = tokens.Color.Shift.Shift_400

	local scrollBarThickness = React.useMemo(function()
		if scrollingFrame.scrollBarVisibility == Visibility.None then
			return 0
		end
		return tokens.Size.Size_150
	end, { scrollingFrame.scrollBarVisibility })
	local cursor = useCursor()

	local ref2 = React.useRef(nil)
	local scrollBarImageTransparency, fn = ReactOtter.useAnimatedBinding(1)
	local callback = React.useCallback(function(flag: boolean, duration: number?)
		if ref2.current then
			task.cancel(ref2.current)
		end

		if flag then
			fn(ReactOtter.spring(shift_400.Transparency, v))
		end

		if duration ~= nil then
			ref2.current = task.delay(duration, function()
				fn(ReactOtter.spring(1, v))
			end)
		end
	end, { shift_400 })

	React.useEffect(function()
		if scrollingFrame.scrollBarVisibility == "None" then
			callback(false, 0)
		elseif scrollingFrame.scrollBarVisibility == "Always" then
			callback(true)
		else
			callback(
				scrollingFrame.controlState == ControlState.Hover
					or scrollingFrame.controlState == ControlState.Selected
					or scrollingFrame.controlState == ControlState.Pressed,
				if scrollingFrame.controlState == ControlState.Default then 0 else nil
			)
		end
	end, { scrollingFrame.scrollBarVisibility, scrollingFrame.controlState })

	return React.createElement("ScrollingFrame", {
		AutomaticCanvasSize = scrollingFrame.AutomaticCanvasSize,
		CanvasSize = scrollingFrame.CanvasSize,
		ClipsDescendants = scrollingFrame.ClipsDescendants,
		ScrollingDirection = scrollingFrame.ScrollingDirection,
		ScrollingEnabled = scrollingFrame.ScrollingEnabled,
		ScrollBarImageColor3 = shift_400.Color3,
		ScrollBarImageTransparency = scrollBarImageTransparency,
		ScrollBarThickness = scrollBarThickness,
		VerticalScrollBarInset = scrollingFrame.VerticalScrollBarInset,
		HorizontalScrollBarInset = scrollingFrame.HorizontalScrollBarInset,

		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = scrollingFrame.AutomaticSize,
		Size = UDim2.fromScale(1, 1),

		Selectable = result.Selectable,
		NextSelectionUp = result.NextSelectionUp,
		NextSelectionDown = result.NextSelectionDown,
		NextSelectionLeft = result.NextSelectionLeft,
		NextSelectionRight = result.NextSelectionRight,
		SelectionImageObject = result.SelectionImageObject or cursor,
		SelectionOrder = result.SelectionOrder,

		[React.Change.CanvasPosition] = if scrollingFrame.scrollBarVisibility == "Auto"
			then function(p)
				callback(true, 3)
				if scrollingFrame.onCanvasPositionChanged then
					scrollingFrame.onCanvasPositionChanged(p)
				end
			end
			else scrollingFrame.onCanvasPositionChanged,
		[React.Change.AbsoluteCanvasSize] = scrollingFrame.onAbsoluteCanvasSizeChanged,
		[React.Change.AbsoluteWindowSize] = scrollingFrame.onAbsoluteWindowSizeChanged,

		ref = ref,
		[React.Tag] = styleTags,
	}, scrollingFrame.children)
end

return React.memo(React.forwardRef(ScrollingFrame))