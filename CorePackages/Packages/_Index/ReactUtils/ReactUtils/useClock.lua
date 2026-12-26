local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)

local function useClock()
	local state, setState = React.useBinding(0)

	React.useEffect(function()
		local thread = task.spawn(function()
			while true do
				local dt = task.wait()
				setState(state:getValue() + dt)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return state
end

return useClock