local Players = game:GetService("Players")

local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent
local Signals = require(parent.Signals)

local function createCurrentScreenOrientationSignal()
	local signal, fn = Signals.createSignal(nil)
	local currentScreenOrientationChangedConnection
	local childAddedConnection

	local function connectToPlayerGui(playerGui) -- 2 equivalent calls inferred from this helper
		fn(playerGui.CurrentScreenOrientation)
		currentScreenOrientationChangedConnection = playerGui:GetPropertyChangedSignal("CurrentScreenOrientation")
			:Connect(function()
				fn(playerGui.CurrentScreenOrientation)
			end)
	end

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			connectToPlayerGui(playerGui) -- inferred equivalent call
		else
			childAddedConnection = localPlayer.ChildAdded:Connect(function(playerGui)
				if playerGui:IsA("PlayerGui") then
					if childAddedConnection then
						childAddedConnection:Disconnect()
					end
					childAddedConnection = nil
					connectToPlayerGui(playerGui) -- inferred equivalent call
				end
			end)
		end
	end

	return signal, function()
		if currentScreenOrientationChangedConnection then
			currentScreenOrientationChangedConnection:Disconnect()
		end
		if childAddedConnection then
			childAddedConnection:Disconnect()
		end
	end
end

return createCurrentScreenOrientationSignal