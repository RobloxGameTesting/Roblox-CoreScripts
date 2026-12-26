local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local EmoteUtility = require(parent.Thumbnailing).EmoteUtility

local function applyCloseupPreviewPose(playerCharacterNeutralPose, p: string?)
	local v = if p then tonumber(p) else nil
	local keyframesForPose = EmoteUtility.LoadKeyframesForPose(playerCharacterNeutralPose, v, nil, true, true)

	if keyframesForPose then
		EmoteUtility.ApplyKeyframesForPose(playerCharacterNeutralPose, keyframesForPose)
	else
		EmoteUtility.SetPlayerCharacterNeutralPose(playerCharacterNeutralPose)
		local humanoid = playerCharacterNeutralPose:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.RigType == Enum.HumanoidRigType.R6 then
			EmoteUtility.AdjustArmOnR6ForTool(playerCharacterNeutralPose)
		end
	end

	local RunService = game:GetService("RunService")
	RunService.PreAnimation:Wait()
	RunService.PostSimulation:Wait()
end

return applyCloseupPreviewPose