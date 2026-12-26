local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local FFlagAvatarWorkshopDisableExperienceAvatarClassification = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopDisableExperienceAvatarClassification)
local createExperienceAvatarSupportStore = require(AvatarWorkshop.Stores.Creators.createExperienceAvatarSupportStore)

local function getAppliedExperienceAvatarSupport(p)
	if p and FFlagAvatarWorkshopDisableExperienceAvatarClassification then
		return {
			supportType = p.supportType,
			forcedRigType = p.forcedRigType,
		}
	end
	return p
end

return getAppliedExperienceAvatarSupport