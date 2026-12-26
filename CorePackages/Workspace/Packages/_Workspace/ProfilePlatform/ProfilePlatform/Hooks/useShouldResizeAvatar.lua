local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)

local FFlagProfilePlatformMeTabMobileProfileHero = require(parent.SharedFlags).FFlagProfilePlatformMeTabMobileProfileHero
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab

local FFlagProfilePlatformEnableAvatarBackground = require(parent.SharedFlags).FFlagProfilePlatformEnableAvatarBackground

local defineFastFlag = game:DefineFastFlag("ProfilePlatformMeTabHeroDecoupleAvatarBackground", false)

local function useShouldResizeAvatar(): boolean
	if not FFlagProfilePlatformMeTabMobileProfileHero then
		return false
	end

	if not (FFlagAXEnableProfileTab and (defineFastFlag or FFlagProfilePlatformEnableAvatarBackground)) then
		return false
	end

	local profileWrapperContext = useProfileWrapperContext()
	local isWide = useProfileFormFactor().formFactor == Enums.ProfileFormFactor.Wide

	return profileWrapperContext.forceFullView == true and not isWide
end

return useShouldResizeAvatar