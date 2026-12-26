local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local StyleUtil = require(Graphing.Util.StyleUtil)
local Types = require(Graphing.Types)
local useViewportBinding = require(Graphing.Util.useViewportBinding)
local useViewportBinding2 = useViewportBinding.useViewportBinding
local useViewportVisibility = useViewportBinding.useViewportVisibility

local function anchorForAlignment(textXAlignment, textYAlignment): Vector2
	local x = 0
	local y = 0

	if textXAlignment == Enum.TextXAlignment.Left then
		x = 0
	elseif textXAlignment == Enum.TextXAlignment.Center then
		x = 0.5
	elseif textXAlignment == Enum.TextXAlignment.Right then
		x = 1
	end

	if textYAlignment == Enum.TextYAlignment.Top then
		y = 0
	elseif textYAlignment == Enum.TextYAlignment.Center then
		y = 0.5
	elseif textYAlignment == Enum.TextYAlignment.Bottom then
		y = 1
	end

	return Vector2.new(x, y)
end

function Label(props)
	local textXAlignment = if props.TextXAlignment then props.TextXAlignment else Enum.TextXAlignment.Center
	local textYAlignment = if props.TextYAlignment then props.TextYAlignment else Enum.TextYAlignment.Center

	local anchorPoint = React.useMemo(function()
		return anchorForAlignment(textXAlignment, textYAlignment)
	end, { props.TextXAlignment, props.TextYAlignment })

	local position = useViewportBinding2(function(p): UDim2
		local vector = if props.Offset then props.Offset else Vector2.new(0, 0)
		local plotToView = p.plotToView(props.Position)
		return UDim2.new(plotToView.X, vector.X, plotToView.Y, vector.Y)
	end, { props.Position, props.Offset })

	local viewportVisibility = useViewportVisibility(function(p)
		return p.isPointInViewport(props.Position)
	end, { props.Position })

	if not viewportVisibility then
		return nil
	end

	return React.createElement("TextLabel", {
		AnchorPoint = anchorPoint,
		Position = position,
		Text = props.Text,
		TextXAlignment = textXAlignment,
		TextYAlignment = textYAlignment,
		BackgroundTransparency = 1,
		TextColor3 = props.Color3 or StyleUtil.GRID_LABEL_COLOR3,
		TextSize = props.FontSize or StyleUtil.GRID_LABEL_FONT_SIZE,
		ZIndex = props.ZIndex,
	}, props.children)
end

return Label