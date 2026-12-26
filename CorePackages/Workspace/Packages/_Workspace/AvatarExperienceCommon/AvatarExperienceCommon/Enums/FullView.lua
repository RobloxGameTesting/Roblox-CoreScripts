local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local enumerate = require(parent.enumerate)

local result = enumerate(script.Name, {
	"None",
	"SceneFullView",
	"UIFullView",
})

return result