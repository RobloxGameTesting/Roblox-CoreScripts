local UserGameSettings = UserSettings():GetService("UserGameSettings")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local function usePreferredTransparencyBinding()
	local state, setState = React.useBinding(UserGameSettings.PreferredTransparency)

	React.useEffect(function()
		setState(UserGameSettings.PreferredTransparency)
		local preferredTransparencyChangedConnection = UserGameSettings:GetPropertyChangedSignal("PreferredTransparency")
			:Connect(function()
				setState(UserGameSettings.PreferredTransparency)
			end)
		return function()
			preferredTransparencyChangedConnection:Disconnect()
		end
	end, {})

	return state
end

return usePreferredTransparencyBinding