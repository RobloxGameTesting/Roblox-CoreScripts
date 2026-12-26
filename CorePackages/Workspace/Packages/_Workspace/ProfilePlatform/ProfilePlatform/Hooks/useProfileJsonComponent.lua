local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local Enums = require(ProfilePlatform.Common.Enums)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local useProfileJson = require(ProfilePlatform.Hooks.useProfileJson)

return function(p)
	local profileJson = useProfileJson()
	return getDeepValue(profileJson, `components.{p}`) or {}
end