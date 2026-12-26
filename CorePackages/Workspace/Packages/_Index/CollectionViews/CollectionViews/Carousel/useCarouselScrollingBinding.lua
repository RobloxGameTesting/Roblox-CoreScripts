local RunService = game:GetService("RunService")

local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)

local function useCarouselScrollingBinding(p, flag: boolean)
	local state, setState = React.useBinding(false)

	React.useEffect(function()
		local current = p.current
		if not flag or not current then
			return nil
		end

		assert(current, "scrollingFrame must exist")
		local endTime = 0
		local heartbeatConnection

		local canvasPositionChangedConnection = current:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			endTime = os.clock() + 0.01
			if not heartbeatConnection then
				setState(true)
				heartbeatConnection = RunService.Heartbeat:Connect(function()
					if os.clock() >= endTime then
						setState(false)
						if heartbeatConnection then
							heartbeatConnection:Disconnect()
							heartbeatConnection = nil
						end
					end
				end)
			end
		end)

		return function()
			canvasPositionChangedConnection:Disconnect()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end
	end, { p })

	return state
end

return useCarouselScrollingBinding