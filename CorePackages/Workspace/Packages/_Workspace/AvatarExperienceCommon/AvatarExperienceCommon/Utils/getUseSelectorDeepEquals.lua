local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local tutils = require(parent.tutils)

local function getUseSelectorDeepEquals()
	return tutils.deepEqual
end

return getUseSelectorDeepEquals