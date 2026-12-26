local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Wrappers = require(Foundation.Utility.Wrappers)
local Signal = Wrappers.Signal
local Connection = Wrappers.Connection

local function usePointerPosition(data)
	local state, setState = React.useBinding(Vector2.zero)

	React.useEffect(function()
		if not data then
			return
		end

		local function setPositionFromInput(positionFromInput)
			if positionFromInput.Position.X > 0 or positionFromInput.Position.Y > 0 then
				setState(Vector2.new(positionFromInput.Position.X, positionFromInput.Position.Y))
			end
		end

		local list = {
			Signal.Connect(data.InputBegan, setPositionFromInput),
			Signal.Connect(data.InputChanged, setPositionFromInput),
			Signal.Connect(data.InputEnded, setPositionFromInput),
		}

		return function()
			for _, item in list do
				Connection.Disconnect(item)
			end
		end
	end, { data })

	return state
end

return usePointerPosition