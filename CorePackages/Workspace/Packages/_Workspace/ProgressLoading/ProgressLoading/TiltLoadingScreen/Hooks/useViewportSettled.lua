local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local function useViewportSettled(vector: Vector2)
	local state, setState = React.useState(false)

	React.useEffect(function()
		setState(false)
		local thread = task.delay(0.1, function()
			setState(true)
		end)
		return function()
			pcall(task.cancel, thread)
		end
	end, { vector.X, vector.Y })

	return state
end

return useViewportSettled