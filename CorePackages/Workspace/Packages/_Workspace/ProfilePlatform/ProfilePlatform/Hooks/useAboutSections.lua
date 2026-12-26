local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local parseSectionsFromData = require(ProfilePlatform.Components.About.parseSectionsFromData)
local AboutBadges = require(ProfilePlatform.Components.About.Sections.AboutBadges)
local FFlagProfileAboutDetailsUseSheet = require(parent.SharedFlags).FFlagProfileAboutDetailsUseSheet
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

return function()
	local profileWrapperContext = useProfileWrapperContext()
	local profileType = profileWrapperContext.profileType
	local aboutDetails = useProfileJsonComponent(Enums.Components.About) or {}

	local profileJsonComponent =
		if FFlagTrustedFriendStarEnabled then useProfileJsonComponent(Enums.Components.UserProfileHeader) or {} else nil

	local aboutSections = React.useMemo(
		function()
			local sectionsFromData = parseSectionsFromData(
				aboutDetails,
				profileType,
				if profileType == Enums.ProfileTypes.User and aboutDetails.name then `@{aboutDetails.name}` else aboutDetails.name or ""
			)
			if FFlagTrustedFriendStarEnabled and profileType == Enums.ProfileTypes.User then
				table.insert(
					sectionsFromData,
					1,
					React.createElement(AboutBadges, {
						layoutOrder = 0,
						userId = tostring(profileWrapperContext.profileId),
						isVerified = profileJsonComponent.isVerified,
						isRobloxAdmin = profileJsonComponent.isRobloxAdmin,
					})
				)
			end

			return sectionsFromData
		end,
		{
			aboutDetails,
			profileType,
			aboutDetails.name,
			profileWrapperContext.profileId,
			if FFlagTrustedFriendStarEnabled then profileJsonComponent else nil,
		}
	)

	local profileName
	if FFlagProfileAboutDetailsUseSheet then
		profileName = if profileType == Enums.ProfileTypes.User and aboutDetails.name
			then `@{aboutDetails.name}`
			else aboutDetails.name
	end

	return {
		aboutDetails = aboutDetails,
		aboutSections = aboutSections,
		profileName = profileName,
	}
end