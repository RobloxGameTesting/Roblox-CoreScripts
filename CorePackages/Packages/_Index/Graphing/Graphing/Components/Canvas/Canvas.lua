local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local CanvasContext = require(Graphing.CanvasContext)
local CanvasUtil = require(Graphing.Util.CanvasUtil)
local StyleUtil = require(Graphing.Util.StyleUtil)
local Types = require(Graphing.Types)

local rect = Rect.new(0, 0, 1, 1)

function Canvas(props, p)
	local ref = React.useRef(nil)

	local position = if props.Position then props.Position else UDim2.fromOffset(0, 0)
	local size = if props.Size then props.Size else UDim2.fromScale(1, 1)
	local v = if props.ViewportPaddingLeft then props.ViewportPaddingLeft else UDim.new(0, 25)
	local v2 = if props.ViewportPaddingRight then props.ViewportPaddingRight else UDim.new(0, 25)
	local v3 = if props.ViewportPaddingTop then props.ViewportPaddingTop else UDim.new(0, 25)
	local v4 = if props.ViewportPaddingBottom then props.ViewportPaddingBottom else UDim.new(0, 25)

	local udim = UDim2.new(v, v3)
	local udim_2 = UDim2.new(v2, v4)

	local ref2 = React.useRef(nil)
	if ref2.current == nil then
		local graphRect = props.GraphRect or rect
		local rect2 = if props.ViewportRect then props.ViewportRect else graphRect
		local stableContext, update = CanvasUtil.createStableContext(
			ref,
			graphRect,
			rect2,
			props.XAxisScaling,
			props.YAxisScaling,
			props.CullingEpsilon
		)
		ref2.current = { context = stableContext, update = update }
	end
	local current = ref2.current
	local context = current.context
	local update = current.update

	local ref3 = React.useRef({
		graphRect = props.GraphRect or rect,
		viewportRect = props.ViewportRect or props.GraphRect or rect,
		xAxisScaling = props.XAxisScaling,
		yAxisScaling = props.YAxisScaling,
		cullingEpsilon = props.CullingEpsilon,
	})

	React.useImperativeHandle(p, function()
		return {
			setViewportRect = function(viewportRect: Rect)
				local current = ref3.current
				current.viewportRect = viewportRect
				update(
					current.graphRect,
					viewportRect,
					current.xAxisScaling,
					current.yAxisScaling,
					current.cullingEpsilon
				)
			end,
			setGraphRect = function(graphRect: Rect)
				local current = ref3.current
				current.graphRect = graphRect
				update(
					graphRect,
					current.viewportRect,
					current.xAxisScaling,
					current.yAxisScaling,
					current.cullingEpsilon
				)
			end,
			update = function(graphRect: Rect, viewportRect: Rect, xAxisScaling, yAxisScaling, cullingEpsilon: number?)
				local current = ref3.current
				current.graphRect = graphRect
				current.viewportRect = viewportRect
				current.xAxisScaling = xAxisScaling
				current.yAxisScaling = yAxisScaling
				current.cullingEpsilon = cullingEpsilon
				update(graphRect, viewportRect, xAxisScaling, yAxisScaling, cullingEpsilon)
			end,
		}
	end, {})

	React.useLayoutEffect(
		function()
			if props.GraphRect then
				local graphRect = props.GraphRect
				local viewportRect = if props.ViewportRect then props.ViewportRect else graphRect
				ref3.current.graphRect = graphRect
				ref3.current.viewportRect = viewportRect
				ref3.current.xAxisScaling = props.XAxisScaling
				ref3.current.yAxisScaling = props.YAxisScaling
				ref3.current.cullingEpsilon = props.CullingEpsilon
				update(graphRect, viewportRect, props.XAxisScaling, props.YAxisScaling, props.CullingEpsilon)
			end
		end,
		{ props.GraphRect, props.ViewportRect, props.XAxisScaling, props.YAxisScaling, props.CullingEpsilon }
	)

	return React.createElement(CanvasContext.Provider, { value = context }, {
		MainPanel = React.createElement(
			"Frame",
			{
				Position = position,
				Size = size,
				LayoutOrder = props.LayoutOrder,
				ZIndex = props.ZIndex,

				BackgroundColor3 = props.CanvasBackgroundColor3 or StyleUtil.CANVAS_BACKGROUND_COLOR3,
				BackgroundTransparency = props.CanvasBackgroundTransparency or StyleUtil.CANVAS_BACKGROUND_TRANSPARENCY,
				BorderSizePixel = 0,
			},
			Dash.join({
				Viewport = React.createElement("CanvasGroup", {
					Position = udim,
					Size = UDim2.fromScale(1, 1) - (udim + udim_2),
					ref = ref,
					BackgroundColor3 = props.ViewportBackgroundColor3 or StyleUtil.VIEWPORT_BACKGROUND_COLOR3,
					BackgroundTransparency = props.ViewportBackgroundTransparency
						or StyleUtil.VIEWPORT_BACKGROUND_TRANSPARENCY,
					BorderSizePixel = 0,
					ZIndex = 1,
				}, props.children),
				ViewportUnclipped = React.createElement(
					"Frame",
					{
						Position = udim,
						Size = UDim2.fromScale(1, 1) - (udim + udim_2),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ZIndex = 2,
					},
					props.childrenUnclipped
				),
			})
		),
	})
end

return React.forwardRef(Canvas)