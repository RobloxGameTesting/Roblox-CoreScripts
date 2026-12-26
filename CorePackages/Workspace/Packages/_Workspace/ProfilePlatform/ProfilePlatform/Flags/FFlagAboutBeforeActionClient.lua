local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader

local defineFastFlag = game:DefineFastFlag("ProfilePlatformAboutBeforeActionClient", false)

return defineFastFlag and FFlagProfilePlatformNewProfileHeader