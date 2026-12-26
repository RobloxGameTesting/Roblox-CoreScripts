local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local FFlagAXCustomizeBackgrounds = require(parent.AvatarExperienceFlags).FFlagAXCustomizeBackgrounds

local defineFastFlag = game:DefineFastFlag("ProfilePlatformEditBackgroundMenuItem", false)

return defineFastFlag and FFlagAXCustomizeBackgrounds