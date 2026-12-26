local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local Types = require(Graphing.Types)
local useViewportBinding = require(Graphing.Util.useViewportBinding)
local useViewportBinding2 = useViewportBinding.useViewportBinding
local useViewportVisibility = useViewportBinding.useViewportVisibility

local function isX(side): boolean -- 2 equivalent calls inferred from this helper
	return side == Types.SIDE_TOP or side == Types.SIDE_BOTTOM
end

function SidePositioner(props)
	local position = useViewportBinding2(function(p): UDim2
		local xScale = 0
		local yScale = 0
		if isX(props.Side) then -- inferred equivalent call
			xScale = p.plotToViewX(props.Position)
			if props.Side == Types.SIDE_BOTTOM then
				yScale = 1
			end
		else
			yScale = p.plotToViewY(props.Position)
			if props.Side == Types.SIDE_RIGHT then
				xScale = 1
			end
		end

		return UDim2.fromScale(xScale, yScale)
	end, { props.Side, props.Position })

	local viewportVisibility = useViewportVisibility(function(p)
		if isX(props.Side) then -- inferred equivalent call
			return (p.isPointInViewportX(props.Position))
		end
		return (p.isPointInViewportY(props.Position))
	end, { props.Side, props.Position })

	if not viewportVisibility then
		return nil
	end

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
	}, props.children)
end

return SidePositioner