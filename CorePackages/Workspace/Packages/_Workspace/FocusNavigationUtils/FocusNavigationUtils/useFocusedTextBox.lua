local UserInputService = game:GetService("UserInputService")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")

local parent = FocusNavigationUtils.Parent
local React = require(parent.React)

return function(callback, callback2)
	local state, setState = React.useState(nil)
	React.useEffect(function()
		local textBoxFocusedConnection = UserInputService.TextBoxFocused:Connect(function(textBox)
			setState(textBox)
			if callback then
				callback(textBox)
			end
		end)

		local textBoxFocusReleasedConnection = UserInputService.TextBoxFocusReleased:Connect(
			function(textBox)
				setState(nil)
				if callback2 then
					callback2(textBox)
				end
			end
		)

		return function()
			textBoxFocusedConnection:Disconnect()
			textBoxFocusReleasedConnection:Disconnect()
		end
	end, { setState })

	return state
end