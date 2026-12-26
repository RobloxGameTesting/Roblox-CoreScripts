local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local Otter = require(parent.Otter)

function ZoomAnimatedFrame(props)
	local isZoomEnabled = props.isZoomEnabled

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = Otter.createSingleMotor(0)
	end

	assert(ref.current, "zoomMotorRef should always exist; assert only needed for the linter")

	local state, setState = React.useBinding(0)

	React.useEffect(function()
		local current = ref.current
		current:onStep(setState)
	end, {})

	React.useEffect(function()
		local current = ref.current
		current:setGoal(Otter.spring(if isZoomEnabled then 1 else 0, {
			frequency = if props.reducedMotion then 200 else 6.5,
		}))
	end, { isZoomEnabled })

	return React.createElement("Frame", {
		Position = state:map(function(value): UDim2
			local value2 = if value > 0.9 then 1 else value

			return UDim2.fromOffset(-props.expansionOffsetX * value2 / 2, -props.expansionOffsetTop * value2)
		end),

		Size = state:map(function(value): UDim2
			local value2 = if value > 0.9 then 1 else value

			return UDim2.new(
				1,
				props.expansionOffsetX * value2,
				1,
				props.expansionOffsetTop * value2 + props.expansionOffsetBottom * value2
			)
		end),
		BackgroundTransparency = 1,
	}, props.children)
end

return ZoomAnimatedFrame