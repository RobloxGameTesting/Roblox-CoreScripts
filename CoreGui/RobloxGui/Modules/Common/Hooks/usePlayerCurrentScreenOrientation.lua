local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local usePlayerGui = require(script.Parent.usePlayerGui)

local function usePlayerCurrentScreenOrientation()
	local playerGui = usePlayerGui()
	local state, setState = React.useState(nil)

	React.useEffect(function()
		local currentScreenOrientationChangedConnection

		if playerGui then
			setState(playerGui.CurrentScreenOrientation)

			currentScreenOrientationChangedConnection = playerGui:GetPropertyChangedSignal("CurrentScreenOrientation")
				:Connect(function()
					setState(playerGui.CurrentScreenOrientation)
				end)
		end

		return function()
			if currentScreenOrientationChangedConnection then
				currentScreenOrientationChangedConnection:Disconnect()
			end
		end
	end, { playerGui })

	return state
end

return usePlayerCurrentScreenOrientation