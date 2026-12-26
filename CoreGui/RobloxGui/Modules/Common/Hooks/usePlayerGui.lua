local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local useLocalPlayer = require(script.Parent.useLocalPlayer)

local function usePlayerGui()
	local localPlayer = useLocalPlayer()
	local state, setState = React.useState(nil)

	React.useEffect(function()
		local childAddedConnection

		if localPlayer then
			setState(localPlayer:FindFirstChildOfClass("PlayerGui"))

			childAddedConnection = localPlayer.ChildAdded:Connect(function(playerGui)
				if playerGui:IsA("PlayerGui") then
					setState(playerGui)
				end
			end)
		end

		return function()
			if childAddedConnection then
				childAddedConnection:Disconnect()
			end
		end
	end, { localPlayer })

	return state
end

return usePlayerGui