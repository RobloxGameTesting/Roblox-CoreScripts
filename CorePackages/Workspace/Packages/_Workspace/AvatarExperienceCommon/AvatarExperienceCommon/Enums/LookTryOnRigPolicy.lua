local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local enumerate = require(parent.enumerate)

local result = enumerate(script.Name, {
	"KeepUserRig",
	"UpgradeR6ToR15",
})

return result