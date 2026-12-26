local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)

local function MaybeSendEmoteFailureAnalyticsFromPlayer(player, callback): boolean
	local character = player.Character
	if not character then
		callback(Constants.ErrorTypes.TemporarilyUnavailable)
		return true
	end

	local humanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
	if not humanoid then
		callback(Constants.ErrorTypes.TemporarilyUnavailable)
		return true
	end

	if humanoid and humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		callback(Constants.ErrorTypes.SwitchToR15)
		return true
	end

	local animate = character and character:FindFirstChild("Animate") or nil
	local humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription") or nil
	if not animate or not humanoidDescription then
		callback(Constants.ErrorTypes.NotSupported)
		return true
	end

	local playEmote = animate and animate:FindFirstChild("PlayEmote") or nil
	if not playEmote or not playEmote:IsA("BindableFunction") then
		callback(Constants.ErrorTypes.NotSupported)
		return true
	end

	return false
end

return MaybeSendEmoteFailureAnalyticsFromPlayer