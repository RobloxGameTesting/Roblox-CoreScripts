local PeekView = script:FindFirstAncestor("PeekView")
local parent = PeekView.Parent
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local React = require(parent.React)

local function usePeekViewFocusNavigationBindings(callback)
	React.useEffect(function()
		local currentInput
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if currentInput and currentInput.KeyCode == Enum.KeyCode.Thumbstick2 then
				callback(currentInput, dt)
			end
		end)
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input, _)
			if input.KeyCode == Enum.KeyCode.Thumbstick2 then
				if input.UserInputState == Enum.UserInputState.Change then
					currentInput = input
				elseif input.UserInputState == Enum.UserInputState.End then
					currentInput = nil
				end
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
			inputChangedConnection:Disconnect()
		end
	end, { callback })
end

return usePeekViewFocusNavigationBindings