local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local CanvasContext = require(Graphing.CanvasContext)
local Types = require(Graphing.Types)
local GridLine = require(Graphing.Components.GridLine)
local GridUtil = require(Graphing.Util.GridUtil)
local StyleUtil = require(Graphing.Util.StyleUtil)

function Grid(props)
	local canvas = React.useContext(CanvasContext)

	SignalsReact.useSignalState(canvas.viewportRectGetter)

	local zIndex = props.ZIndex or -1

	local values = if props.XAxis then GridUtil.getValues(Types.AXIS_X, props.XAxis, canvas) else {}
	local values2 = if props.YAxis then GridUtil.getValues(Types.AXIS_Y, props.YAxis, canvas) else {}
	local values3
	if props.XAxisMinor then
		values3 = GridUtil.getValues(Types.AXIS_X, props.XAxisMinor, canvas, values)
	else
		values3 = {}
	end
	local values4
	if props.YAxisMinor then
		values4 = GridUtil.getValues(Types.AXIS_Y, props.YAxisMinor, canvas, values2)
	else
		values4 = {}
	end

	local children = {}
	for _, position in values do
		children[`X{position}`] = React.createElement(GridLine, {
			Orientation = "Vertical",
			Position = position,
			Tag = props.Tag,

			Color3 = StyleUtil.GRID_COLOR3,
			Thickness = StyleUtil.GRID_THICKNESS,
			Transparency = StyleUtil.GRID_TRANSPARENCY,
		})
	end
	for _, position in values3 do
		children[`Xm{position}`] = React.createElement(GridLine, {
			Orientation = "Vertical",
			Position = position,
			Tag = props.Tag,

			Color3 = StyleUtil.GRID_COLOR3_MINOR,
			Thickness = StyleUtil.GRID_THICKNESS_MINOR,
			Transparency = StyleUtil.GRID_TRANSPARENCY_MINOR,
		})
	end
	for _, position in values2 do
		children[`Y{position}`] = React.createElement(GridLine, {
			Orientation = "Horizontal",
			Position = position,
			Tag = props.Tag,

			Color3 = StyleUtil.GRID_COLOR3,
			Thickness = StyleUtil.GRID_THICKNESS,
			Transparency = StyleUtil.GRID_TRANSPARENCY,
		})
	end
	for _, position in values4 do
		children[`Ym{position}`] = React.createElement(GridLine, {
			Orientation = "Horizontal",
			Position = position,
			Tag = props.Tag,

			Color3 = StyleUtil.GRID_COLOR3_MINOR,
			Thickness = StyleUtil.GRID_THICKNESS_MINOR,
			Transparency = StyleUtil.GRID_TRANSPARENCY_MINOR,
		})
	end

	return React.createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			ZIndex = zIndex,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		},
		children
	)
end

return Grid