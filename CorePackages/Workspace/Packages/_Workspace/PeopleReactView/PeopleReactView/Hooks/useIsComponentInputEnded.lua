local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)

local function useIsComponentInputEnded(input)
	local state, setState = React.useState(false)

	React.useEffect(function()
		local inputBeganConnection
		local inputEndedConnection

		if input.current then
			inputBeganConnection = input.current.InputBegan:Connect(function()
				setState(false)
			end)
			inputEndedConnection = input.current.InputEnded:Connect(function()
				setState(true)
			end)
		end

		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
			end
			if inputEndedConnection then
				inputEndedConnection:Disconnect()
			end
		end
	end, {})

	return state
end

return useIsComponentInputEnded