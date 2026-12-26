local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)

return function()
	local state, setState = React.useState(function()
		local currentCamera = workspace.CurrentCamera
		return if currentCamera then currentCamera.ViewportSize else Vector2.new(math.huge, math.huge)
	end)
	local state2, setState2 = React.useState(workspace.CurrentCamera)

	React.useEffect(function()
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			setState(currentCamera.ViewportSize)
		end

		local currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			setState2(workspace.CurrentCamera)
		end)

		return function()
			currentCameraChangedConnection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		if not state2 then
			return
		end

		setState(state2.ViewportSize)

		local viewportSizeChangedConnection = state2:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if state2 then
				setState(state2.ViewportSize)
			end
		end)

		return function()
			viewportSizeChangedConnection:Disconnect()
		end
	end, { state2 })

	return state
end