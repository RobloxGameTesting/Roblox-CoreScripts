local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local Enums = require(ProfilePlatform.Common.Enums)

local function useIsMeTab(): boolean
	local profileWrapperContext = useProfileWrapperContext()
	return profileWrapperContext.headerVariant == Enums.ProfileTabVariants.MeTab
end

return useIsMeTab