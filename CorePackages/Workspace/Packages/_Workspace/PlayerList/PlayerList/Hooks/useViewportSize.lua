local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local function useViewportSize()
	local currentCamera = workspace.CurrentCamera
	local v = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local state, setState = React.useState(v)

	React.useEffect(function()
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return function() end
		end
		setState(currentCamera.ViewportSize)
		local viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			setState(currentCamera.ViewportSize)
		end)
		return function()
			viewportSizeChangedConnection:Disconnect()
		end
	end, {})

	return state
end

return useViewportSize