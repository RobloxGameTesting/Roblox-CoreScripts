local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local Enums = require(ProfilePlatform.Common.Enums)
local SupportedProfileTypes = require(ProfilePlatform.Components.CTARow.ProfileActions.SupportedProfileTypes)

return function(key)
	return SupportedProfileTypes[key] or {}
end