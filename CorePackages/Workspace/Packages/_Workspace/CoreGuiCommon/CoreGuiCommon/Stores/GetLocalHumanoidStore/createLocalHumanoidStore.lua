local Players = game:GetService("Players")

local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)
local createSignal = Signals.createSignal

return function()
	local signal, fn = createSignal(nil)

	local signal2, fn2 = createSignal({}, Cryo.Dictionary.equals)

	local healthChangedConnection
	local diedConnection
	local childAddedConnection

	local localPlayer = Players.LocalPlayer
	while not localPlayer do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		localPlayer = Players.LocalPlayer
	end
	local localPlayer2 = localPlayer

	local function updateHealthValue()
		local result = signal(false)
		fn2(if result then {
			health = result.Health,
			maxHealth = result.MaxHealth,
			isDead = result.Health <= 0,
		} else {})
	end

	local function unobserveHumanoid() -- 2 equivalent calls inferred from this helper
		if childAddedConnection then
			childAddedConnection:Disconnect()
			childAddedConnection = nil
		end
		if healthChangedConnection then
			healthChangedConnection:Disconnect()
			healthChangedConnection = nil
		end
		if diedConnection then
			diedConnection:Disconnect()
			diedConnection = nil
		end

		fn(nil)
	end

	local function observeHumanoid()
		unobserveHumanoid() -- inferred equivalent call
		local character = localPlayer2.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				fn(humanoid)
				healthChangedConnection = humanoid.HealthChanged:Connect(updateHealthValue)
				diedConnection = humanoid.Died:Connect(updateHealthValue)
			else
				childAddedConnection = character.ChildAdded:Connect(function(humanoid)
					if humanoid:IsA("Humanoid") then
						observeHumanoid()
					end
				end)
			end
		end
		updateHealthValue()
	end

	local characterAddedConnection = localPlayer2.CharacterAdded:Connect(observeHumanoid)
	local characterRemovingConnection = localPlayer2.CharacterRemoving:Connect(observeHumanoid)
	observeHumanoid()

	local function cleanup()
		characterAddedConnection:Disconnect()
		characterRemovingConnection:Disconnect()
		unobserveHumanoid() -- inferred equivalent call
	end

	return {
		getLocalHumanoid = signal,
		getHealthValue = signal2,
		cleanup = cleanup,
	}
end