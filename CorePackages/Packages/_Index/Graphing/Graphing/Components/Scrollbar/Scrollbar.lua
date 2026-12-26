local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local CanvasContext = require(Graphing.CanvasContext)
local ScrollbarButton = require(Graphing.Components.ScrollbarButton)
local StyleUtil = require(Graphing.Util.StyleUtil)
local Types = require(Graphing.Types)
local useViewportBinding = require(Graphing.Util.useViewportBinding).useViewportBinding

local function getDim(vector, axis) -- 12 equivalent calls inferred from this helper
	return if axis == Types.AXIS_X then vector.X else vector.Y
end

local function makeUDim2(udim: UDim, udim_2: UDim, axis): UDim2 -- 8 equivalent calls inferred from this helper
	return if axis == Types.AXIS_X then UDim2.new(udim, udim_2) else UDim2.new(udim_2, udim)
end

function Scrollbar(props)
	local distance = props.Distance or StyleUtil.SCROLLBAR_DISTANCE
	local size = props.Size or StyleUtil.SCROLLBAR_SIZE
	local scrollButtonSize = props.ScrollButtonSize or StyleUtil.SCROLLBAR_SCROLL_BUTTON_SIZE
	local zoomButtonSize = props.ZoomButtonSize or StyleUtil.SCROLLBAR_ZOOM_BUTTON_SIZE

	local canvas = React.useContext(CanvasContext)

	local viewportBinding = useViewportBinding(function(data)
		local fn = if props.Axis == Types.AXIS_X then data.plotToGraphX else data.plotToGraphY
		local viewportRect = data.getViewportRect()
		local scale = fn(getDim(viewportRect.Min, props.Axis)) -- inferred equivalent call
		local result = fn(getDim(viewportRect.Max, props.Axis)) -- inferred equivalent call
		return {
			position = makeUDim2(UDim.new(scale, 0), UDim.new(0, 0), props.Axis), -- inferred equivalent call
			size = makeUDim2(UDim.new(result - scale), UDim.new(1, 0), props.Axis), -- inferred equivalent call
		}
	end, { props.Axis })

	local callback = React.useCallback(function(x: number)
		if props.OnViewChanged then
			local fn
			if props.Axis == Types.AXIS_X then
				fn = canvas.plotToGraphX
			else
				fn = canvas.plotToGraphY
			end
			local fn2
			if props.Axis == Types.AXIS_X then
				fn2 = canvas.graphToPlotX
			else
				fn2 = canvas.graphToPlotY
			end

			local viewportRect = canvas.getViewportRect()
			local result = fn(getDim(viewportRect.Min, props.Axis)) -- inferred equivalent call
			local result2 = fn(getDim(viewportRect.Max, props.Axis)) -- inferred equivalent call

			local v = if props.ExpandedBounds then fn(props.ExpandedBounds.Min) else 0
			local v2 = if props.ExpandedBounds then fn(props.ExpandedBounds.Max) else 1

			local v3 = result + x
			local v4 = result2 + x

			local v5 = 0
			local min = math.min(v3, v4)
			local max = math.max(v3, v4)
			if min < v then
				v5 = v - min
			elseif max > v2 then
				v5 = v2 - max
			end
			v3 += v5
			v4 += v5

			v3 = fn2(v3)
			v4 = fn2(v4)

			props.OnViewChanged(v3, v4)
		end
	end, { props.OnViewChanged, props.Axis, props.ExpandedBounds })

	local onMoved = React.useCallback(function(vector2: Vector2)
		local fn = if props.Axis == Types.AXIS_X then canvas.plotToGraphX else canvas.plotToGraphY
		local viewportRect = canvas.getViewportRect()
		local result = fn(getDim(viewportRect.Min, props.Axis)) -- inferred equivalent call
		local plotToView = canvas.plotToView(vector2)
		callback(getDim(plotToView, props.Axis) - result) -- inferred equivalent call
	end, { callback, props.Axis })

	local onMoved2 = React.useCallback(function(vector2: Vector2)
		if props.OnViewChanged then
			local plotToView = canvas.plotToView(vector2)
			local graphToPlot = canvas.graphToPlot(plotToView)

			local graphRect = canvas.getGraphRect()
			local dim = getDim(graphRect.Min, props.Axis) -- inferred equivalent call
			local viewportRect = canvas.getViewportRect()
			local dim2 = getDim(viewportRect.Max, props.Axis) -- inferred equivalent call

			local v = math.min(getDim(graphToPlot, props.Axis), dim2 - props.MinZoom) -- inferred equivalent call
			v = math.max(v, dim)

			props.OnViewChanged(v, dim2)
		end
	end, { props.OnViewChanged, props.Axis, props.MinZoom })

	local onMoved3 = React.useCallback(function(vector2: Vector2)
		if props.OnViewChanged then
			local plotToView = canvas.plotToView(vector2)
			local graphToPlot = canvas.graphToPlot(plotToView)

			local graphRect = canvas.getGraphRect()
			local dim = getDim(graphRect.Max, props.Axis) -- inferred equivalent call
			local viewportRect = canvas.getViewportRect()
			local dim2 = getDim(viewportRect.Min, props.Axis) -- inferred equivalent call

			local v = math.max(getDim(graphToPlot, props.Axis), dim2 + props.MinZoom) -- inferred equivalent call
			v = math.min(v, dim)

			props.OnViewChanged(dim2, v)
		end
	end, { props.OnViewChanged, props.Axis, props.MinZoom })

	local onClick = React.useCallback(function()
		callback(-0.04)
	end, { callback })

	local onClick2 = React.useCallback(function()
		callback(0.04)
	end, { callback })

	local udim2 = makeUDim2(UDim.new(0, -scrollButtonSize - zoomButtonSize), UDim.new(1, 0) + distance, props.Axis) -- inferred equivalent call
	local udim2_2 = makeUDim2(UDim.new(1, 0), size, props.Axis) -- inferred equivalent call
	local udim2_3 = makeUDim2(UDim.new(0, (scrollButtonSize + zoomButtonSize) * 2), UDim.new(0, 0), props.Axis) -- inferred equivalent call
	local udim2_4 = makeUDim2(UDim.new(0, scrollButtonSize), UDim.new(1, 0), props.Axis) -- inferred equivalent call
	local udim2_5 = makeUDim2(UDim.new(0, zoomButtonSize), UDim.new(1, 0), props.Axis) -- inferred equivalent call
	local rotation = if props.Axis == Types.AXIS_X then 0 else 90

	return React.createElement("Frame", {
		Position = udim2,
		Size = udim2_2 + udim2_3,
		BorderSizePixel = props.OutlineThickness or StyleUtil.SCROLLBAR_OUTLINE_THICKNESS,
		BorderColor3 = props.OutlineColor3 or StyleUtil.SCROLLBAR_OUTLINE_COLOR3,
		BackgroundColor3 = props.Color3 or StyleUtil.SCROLLBAR_COLOR3,
		ZIndex = props.ZIndex,
		[React.Tag] = "ScrollbarFrame",
	}, {
		MinScrollButton = React.createElement(ScrollbarButton, {
			Position = UDim2.fromScale(0, 0),
			Rotation = rotation,
			Size = udim2_4,
			Image = StyleUtil.SCROLLBAR_LEFT_SCROLL_BUTTON_IMAGE,
			OnClick = onClick,
		}),
		MaxScrollButton = React.createElement(ScrollbarButton, {
			AnchorPoint = if props.Axis == Types.AXIS_X then Vector2.new(1, 0) else Vector2.new(0, 1),
			Position = makeUDim2(UDim.new(1, 0), UDim.new(0, 0), props.Axis), -- inferred equivalent call
			Rotation = rotation,
			Size = udim2_4,
			Image = StyleUtil.SCROLLBAR_RIGHT_SCROLL_BUTTON_IMAGE,
			OnClick = onClick2,
		}),
		Inner = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1) - udim2_3,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Body = React.createElement("Frame", {
				Position = viewportBinding:map(function(value)
					return value.position
				end),
				Size = viewportBinding:map(function(value)
					return value.size
				end),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				MainButton = React.createElement(ScrollbarButton, {
					AnchorPoint = if props.Axis == Types.AXIS_X then Vector2.new(0, 0) else Vector2.new(0, 1),
					Position = if props.Axis == Types.AXIS_X then UDim2.fromScale(0, 0) else UDim2.fromScale(0, 1),
					Size = UDim2.fromScale(1, 1),
					OnMoved = onMoved,
				}),
				LeftButton = React.createElement(ScrollbarButton, {
					AnchorPoint = if props.Axis == Types.AXIS_X then Vector2.new(1, 0) else Vector2.new(0, 0),
					Position = if props.Axis == Types.AXIS_X then UDim2.fromScale(0, 0) else UDim2.fromScale(0, 1),
					Rotation = rotation,
					Size = udim2_5,
					Image = StyleUtil.SCROLLBAR_LEFT_ZOOM_BUTTON_IMAGE,
					OnMoved = onMoved2,
				}),
				RightButton = React.createElement(ScrollbarButton, {
					AnchorPoint = if props.Axis == Types.AXIS_X then Vector2.new(0, 0) else Vector2.new(0, 1),
					Position = if props.Axis == Types.AXIS_X then UDim2.fromScale(1, 0) else UDim2.fromScale(0, 0),
					Rotation = rotation,
					Size = udim2_5,
					Image = StyleUtil.SCROLLBAR_RIGHT_ZOOM_BUTTON_IMAGE,
					OnMoved = onMoved3,
				}),
			}),
		}),
	})
end

return Scrollbar