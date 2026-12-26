local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)

local function useTouchScrollEnabled()
	local function isNonTouch(lastInputType): boolean -- 2 equivalent calls inferred from this helper
		return lastInputType == Enum.UserInputType.MouseWheel
			or lastInputType == Enum.UserInputType.MouseButton1
			or lastInputType == Enum.UserInputType.MouseMovement
			or lastInputType == Enum.UserInputType.Keyboard
	end

	local state, setState = React.useState(function()
		return not isNonTouch(UserInputService:GetLastInputType()) -- inferred equivalent call
	end)

	React.useEffect(function()
		local lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
			if lastInputType == Enum.UserInputType.Touch then
				setState(true)
			elseif isNonTouch(lastInputType) then -- inferred equivalent call
				setState(false)
			end
		end)
		return function()
			lastInputTypeChangedConnection:Disconnect()
		end
	end, {})

	return state
end

return useTouchScrollEnabled