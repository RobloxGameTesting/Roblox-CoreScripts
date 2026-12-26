local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local UserInputService = game:GetService("UserInputService")

local function readKeyboardTop() -- 1 equivalent call inferred from this helper
	return if UserInputService.OnScreenKeyboardVisible then UserInputService.OnScreenKeyboardPosition.Y else nil
end

local function useOnScreenKeyboardTop()
	local state, setState = React.useState(readKeyboardTop)

	React.useEffect(function()
		local function update() -- 1 equivalent call inferred from this helper
			setState(readKeyboardTop()) -- inferred equivalent call
		end
		local connections = {
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(update),
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(update),
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardSize"):Connect(update),
		}
		update() -- inferred equivalent call

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, {})

	return state
end

return useOnScreenKeyboardTop