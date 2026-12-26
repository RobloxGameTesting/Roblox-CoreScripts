local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local AppPage = require(parent.RobloxAppEnums).AppPage

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts

local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)

return function()
	local profileWrapperContext = useProfileWrapperContext()

	return React.useMemo(function()
		if profileWrapperContext.profileType == Enums.ProfileTypes.Community then
			return Contexts.CommunityProfile
		elseif profileWrapperContext.profileType == Enums.ProfileTypes.User then
			return Contexts.PlayerProfile
		end
		return AppPage.ProfilePlatform
	end, { profileWrapperContext.profileType })
end