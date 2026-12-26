local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local UserInputService = game:GetService("UserInputService")

local computeKeyboardInset = require(MomentsCreation.Utils.computeKeyboardInset)

local function useDescriptionKeyboardInset(flag: boolean)
	local state, setState = React.useBinding(0)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		local current = ref.current
		local y = if current ~= nil then current.AbsolutePosition.Y + current.AbsoluteSize.Y else 0
		local keyboardInset = computeKeyboardInset(
			flag,
			UserInputService.OnScreenKeyboardVisible,
			UserInputService.OnScreenKeyboardPosition.Y,
			y,
			UserInputService.OnScreenKeyboardSize.Y
		)
		setState(keyboardInset)
	end, { flag })

	local callback2 = React.useCallback(function(current)
		ref.current = current
		callback()
	end, { callback })

	React.useEffect(function()
		callback()
		if not flag then
			return
		end

		local connections = {
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(callback),
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(callback),
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardSize"):Connect(callback),
		}

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag, callback })

	return state, callback2
end

return useDescriptionKeyboardInset