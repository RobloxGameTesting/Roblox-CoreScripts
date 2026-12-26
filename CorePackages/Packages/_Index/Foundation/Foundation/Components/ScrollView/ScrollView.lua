local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ScrollingFrame = require(script.Parent.ScrollingFrame)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useDefaultTags = require(Foundation.Utility.useDefaultTags)
local withDefaults = require(Foundation.Utility.withDefaults)

local useStyleTags = require(Foundation.Providers.Style.useStyleTags)

local Visibility = require(Foundation.Enums.Visibility)

local ControlState = require(Foundation.Enums.ControlState)

local v = {
	layout = { SortOrder = Enum.SortOrder.LayoutOrder },
	scroll = { scrollBarVisibility = Visibility.Auto },
	AutoLocalize = false,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	isDisabled = false,
	testId = "--foundation-scroll-view",
}

local function ScrollView(p, ref)
	local result = withDefaults(p, v)

	local defaultTags = useDefaultTags(result.tag, "gui-object-defaults")
	local styleTags = useStyleTags(defaultTags)

	local controlState, setControlState = React.useState(ControlState.Initialize)

	local clone = table.clone(result)

	function clone.onStateChanged(p)
		setControlState(p)
		if result.onStateChanged ~= nil then
			result.onStateChanged(p)
		end
	end

	if result.onStateChanged or result.onActivated then
		clone.stateLayer = result.stateLayer
	else
		clone.stateLayer = { affordance = "None" }
	end
	clone.selection = { Selectable = false }
	clone.ref = ref
	clone[React.Tag] = styleTags
	clone.scroll = nil
	clone.layout = nil

	local v2 = {
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = result.layout.FillDirection,
			ItemLineAlignment = result.layout.ItemLineAlignment,
			HorizontalAlignment = result.layout.HorizontalAlignment,
			HorizontalFlex = result.layout.HorizontalFlex,
			VerticalAlignment = result.layout.VerticalAlignment,
			VerticalFlex = result.layout.VerticalFlex,
			Padding = result.layout.Padding,
			SortOrder = result.layout.SortOrder,
			Wraps = result.layout.Wraps,
		}),
	}

	local children

	if
		result.children
		and typeof(result.children) == "table"
		and result.layout ~= nil
		and result.layout.FillDirection ~= nil
	then
		children = v2
		for k, child in result.children do
			children[k] = child
		end
	else
		children = result.children
	end

	return React.createElement(View, clone, {
		ScrollingFrame = React.createElement(ScrollingFrame, {
			controlState = controlState,
			selection = result.selection,
			scrollBarVisibility = result.scroll.scrollBarVisibility,
			onCanvasPositionChanged = result.onCanvasPositionChanged,
			onAbsoluteCanvasSizeChanged = result.onAbsoluteCanvasSizeChanged,
			onAbsoluteWindowSizeChanged = result.onAbsoluteWindowSizeChanged,

			AutomaticSize = result.scroll.AutomaticSize,
			AutomaticCanvasSize = result.scroll.AutomaticCanvasSize,
			CanvasSize = result.scroll.CanvasSize,
			ClipsDescendants = false,
			ScrollingDirection = result.scroll.ScrollingDirection,
			ScrollingEnabled = result.scroll.ScrollingEnabled,
			VerticalScrollBarInset = result.scroll.VerticalScrollBarInset,
			HorizontalScrollBarInset = result.scroll.HorizontalScrollBarInset,
			ref = result.scrollingFrameRef,
		}, children),
	})
end

return React.memo(React.forwardRef(ScrollView))