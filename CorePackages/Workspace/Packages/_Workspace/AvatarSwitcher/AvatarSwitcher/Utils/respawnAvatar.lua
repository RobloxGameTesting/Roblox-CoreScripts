local Players = game:GetService("Players")

local function respawnAvatar(callback)
	local success, result = callback()
	if not success then
		return
	end

	if result then
		result:Fire()
		return
	end

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		local character = localPlayer.Character
		if character then
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid and humanoid:IsA("Humanoid") then
				humanoid.Health = 0
			end
		end
	end
end

return respawnAvatar