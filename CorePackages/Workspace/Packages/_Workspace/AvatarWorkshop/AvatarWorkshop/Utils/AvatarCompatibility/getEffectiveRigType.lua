local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local ExperienceAvatarSettingsTypes = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.ExperienceAvatarSettingsTypes)

local byAvatarType = {
	[Enum.GameAvatarType.R6] = Enum.HumanoidRigType.R6,
	[Enum.GameAvatarType.R15] = Enum.HumanoidRigType.R15,
}

local function getEffectiveRigType(p, p2)
	local effectiveRigType = if p2.avatarType then byAvatarType[p2.avatarType] else nil
	return effectiveRigType or p
end

return getEffectiveRigType