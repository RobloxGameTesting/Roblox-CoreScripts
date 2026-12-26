local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Component = require(ProfilePlatform.Types.Component)
local Enums = require(ProfilePlatform.Common.Enums)
local getSupportedActionsForProfileType = require(ProfilePlatform.Hooks.getSupportedActionsForProfileType)

local FFlagAddCommunityLockedToCommunityProfile = require(parent.SharedFlags).FFlagAddCommunityLockedToCommunityProfile
local FFlagAddEventsToCommunityProfile = require(ProfilePlatform.Flags.FFlagAddEventsToCommunityProfile)
local FFlagHideLeaveFromOpenCommunityOwner = require(ProfilePlatform.Flags.FFlagHideLeaveFromOpenCommunityOwner)
local FFlagGroupAnnouncementsSdui = require(parent.SharedFlags).FFlagGroupAnnouncementsSdui
local FFlagGroupForumsDiscoverySdui = require(parent.SharedFlags).FFlagGroupForumsDiscoverySdui

return function()
	local list = {
		{ component = Enums.Components.CommunityProfileHeader },
		{ component = Enums.Components.About },
		{
			component = Enums.Components.Actions,
			supportedActions = getSupportedActionsForProfileType(Enums.ProfileTypes.Community),
			isActionsV2Supported = true,
		},
		{ component = Enums.Components.Experiences },
		{ component = Enums.Components.Store },
		{ component = Enums.Components.ViewFullProfile },
		{ component = Enums.Components.CoverPhoto },
	}
	table.insert(list, { component = Enums.Components.SocialLinks })

	if FFlagAddCommunityLockedToCommunityProfile then
		table.insert(list, { component = Enums.Components.CommunityLocked })
	end

	if FFlagHideLeaveFromOpenCommunityOwner then
		table.insert(list, { component = Enums.Components.CommunityDeactivated })
	end

	if FFlagAddEventsToCommunityProfile then
		table.insert(list, { component = Enums.Components.Events })
	end

	if FFlagGroupAnnouncementsSdui then
		table.insert(list, { component = Enums.Components.Announcements })
	end

	if FFlagGroupForumsDiscoverySdui then
		table.insert(list, { component = Enums.Components.GroupForumsDiscovery })
	end

	return list
end