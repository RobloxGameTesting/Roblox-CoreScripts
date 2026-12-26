local UserInputService = game:GetService("UserInputService")
local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)

local function SwipeDetectionWrapper(props)
	local ref = React.createRef()
	local state, setState = React.useState(false)
	React.useEffect(
		function()
			if props.swipeEnabled and props.swipeCallback then
				local touchStartedConnection = UserInputService.TouchStarted:Connect(function(p)
					local current = ref and ref.current
					if not current then
						return
					end

					local vector = Vector2.new(p.Position.X, p.Position.Y) - current.AbsolutePosition

					if
						vector.X >= 0
						and vector.Y >= 0
						and vector.X <= current.AbsoluteSize.X
						and vector.Y <= current.AbsoluteSize.Y
					then
						setState(true)
					end
				end)
				local touchEndedConnection = UserInputService.TouchEnded:Connect(function()
					setState(false)
				end)

				local touchSwipeConnection = if state
					then UserInputService.TouchSwipe:Connect(function(p)
						if state then
							props.swipeCallback(p)
						end
					end)
					else nil

				return function()
					touchStartedConnection:Disconnect()
					touchEndedConnection:Disconnect()
					if touchSwipeConnection then
						touchSwipeConnection:Disconnect()
					end
				end
			end
			setState(false)

			return nil
		end,
		{
			props.swipeEnabled,
			props.swipeCallback,
			ref,
			state,
		}
	)

	return React.createElement("Frame", {
		Size = props.Size,
		AutomaticSize = props.AutomaticSize,
		BackgroundTransparency = 1,
		Active = true,
		ref = ref,
	}, props.children)
end

return SwipeDetectionWrapper