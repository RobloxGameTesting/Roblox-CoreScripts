local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local DataHydration = require(parent.DataHydration)

local AvatarCompatibilityState = require(AvatarWorkshop.Enums.AvatarCompatibilityState)
local ExperienceAvatarSupportType = require(AvatarWorkshop.Enums.ExperienceAvatarSupportType)
local getEffectiveRigType = require(script.Parent.getEffectiveRigType)
local ExperienceAvatarSettingsTypes = require(AvatarWorkshop.Utils.ExperienceAvatarSettings.ExperienceAvatarSettingsTypes)

local DataStatus = DataHydration.DataStatus

local function getAvatarCompatibilityState(p, p2, p3, humanoidRigType)
	if p ~= DataStatus.Ready or p2 == nil then
		return nil
	end

	if p2.supportType == ExperienceAvatarSupportType.NoSupport then
		return AvatarCompatibilityState.PresetAvatars
	end

	local isHumanoidRigTypeR6 = getEffectiveRigType(p2.forcedRigType, p3) == Enum.HumanoidRigType.R6
	if isHumanoidRigTypeR6 and humanoidRigType ~= Enum.HumanoidRigType.R6 or next(p3.assetOverrides) ~= nil then
		return AvatarCompatibilityState.Modified
	end

	if p2.supportType == ExperienceAvatarSupportType.UnknownSupport then
		return AvatarCompatibilityState.Unpredictable
	end

	return AvatarCompatibilityState.FullySupported
end

return getAvatarCompatibilityState