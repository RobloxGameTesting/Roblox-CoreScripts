local Players = game:GetService("Players")

local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)
local Telemetry = require(AvatarWorkshop.Constants.Telemetry)
local sendCounter = if FFlagAvatarWorkshopTelemetry then require(AvatarWorkshop.Telemetry.sendCounter) else nil

local function sendRespawnResult(result: string) -- 4 equivalent calls inferred from this helper
	sendCounter(Telemetry.Counters.Respawn, { result = result })
end

local function respawnAvatar(callback)
	local success, result = callback()

	if not success then
		if FFlagAvatarWorkshopTelemetry then
			sendRespawnResult(Telemetry.RespawnResults.Disabled) -- inferred equivalent call
		end
		return
	end

	if result then
		result:Fire()
		if FFlagAvatarWorkshopTelemetry then
			sendRespawnResult(Telemetry.RespawnResults.DeveloperCallback) -- inferred equivalent call
		end
		return
	end

	local localPlayer = Players.LocalPlayer
	local character = if localPlayer then localPlayer.Character else nil
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.Health = 0
			if FFlagAvatarWorkshopTelemetry then
				sendRespawnResult(Telemetry.RespawnResults.Reset) -- inferred equivalent call
				return
			end
		end
	end
	if FFlagAvatarWorkshopTelemetry then
		sendRespawnResult(Telemetry.RespawnResults.NoCharacter) -- inferred equivalent call
	end
end

return respawnAvatar