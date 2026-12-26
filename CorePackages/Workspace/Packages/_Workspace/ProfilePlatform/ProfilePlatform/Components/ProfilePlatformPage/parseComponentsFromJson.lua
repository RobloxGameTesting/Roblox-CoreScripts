local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local UserProfileHeader = require(ProfilePlatform.Components.UserProfileHeader)
local MeTabUserProfileHeader = require(ProfilePlatform.Components.UserProfileHeader.MeTabUserProfileHeader)
local About = require(ProfilePlatform.Components.About)
local ContactDescription = require(ProfilePlatform.Components.ContactDescription)
local CommunityProfileHeader = require(ProfilePlatform.Components.CommunityProfileHeader)
local CoverPhoto = require(ProfilePlatform.Components.CoverPhoto)
local CurrentlyWearing = require(ProfilePlatform.Components.CurrentlyWearing)
local Store = require(ProfilePlatform.Components.Store)
local ViewFullProfile = require(ProfilePlatform.Components.ViewFullProfile)
local ViewMore = require(ProfilePlatform.Components.ViewMore)
local ProfileTemplateSection = require(ProfilePlatform.Components.ProfileTemplateSection)
local profileTemplateSections = require(ProfilePlatform.Components.ProfileTemplateSection.profileTemplateSections)
local Inventory = require(ProfilePlatform.Components.Inventory)
local FavoriteExperiences = require(ProfilePlatform.Components.FavoriteExperiences)
local ContactProfileHeader = require(ProfilePlatform.Components.ContactProfileHeader)
local Experiences = require(ProfilePlatform.Components.Experiences)
local ExperiencesWideCarousel = require(ProfilePlatform.Components.ExperiencesWideCarousel)
local SocialLinks = require(ProfilePlatform.Components.SocialLinks)
local CommunityLocked = require(ProfilePlatform.Components.CommunityLocked)
local Events = require(ProfilePlatform.Components.Events)
local Announcements = require(ProfilePlatform.Components.Announcements)
local GroupForumsDiscovery = require(ProfilePlatform.Components.GroupForumsDiscovery)
local ProfileCompletion = require(ProfilePlatform.Components.ProfileCompletion)
local CurrentlyPlaying = require(ProfilePlatform.Components.CurrentlyPlaying)
local CTARow = require(ProfilePlatform.Components.CTARow)
local Moments = require(ProfilePlatform.Components.Moments)
local SeededPymkCarouselContainer = require(ProfilePlatform.Components.SeededPymkCarousel.SeededPymkCarouselContainer)

local Constants = require(parent.ProfilePlatform.Common.Constants)
local Enums = require(parent.ProfilePlatform.Common.Enums)
local getPeekViewOpenHeightByProfileType = require(ProfilePlatform.Utils.getPeekViewOpenHeightByProfileType)

local FFlagProfilePlatformEnableFavoriteExperiences = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableFavoriteExperiences)
local FFlagProfilePlatformEnableStore = require(parent.SharedFlags).FFlagProfilePlatformEnableStore
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagProfilePlatformEnableInventory = require(parent.SharedFlags).FFlagProfilePlatformEnableInventory

local FFlagAddCommunityLockedToCommunityProfile = require(parent.SharedFlags).FFlagAddCommunityLockedToCommunityProfile
local FFlagExperiencesOnProfile = require(parent.SharedFlags).FFlagExperiencesOnProfile
local FFlagEnableProfileCompletion = require(parent.SharedFlags).FFlagEnableProfileCompletion
local FFlagProfilePlatformEnableLazyLoadingComponents = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableLazyLoadingComponents)
local FFlagAddEventsToCommunityProfile = require(ProfilePlatform.Flags.FFlagAddEventsToCommunityProfile)
local FFlagGroupAnnouncementsSdui = require(parent.SharedFlags).FFlagGroupAnnouncementsSdui
local FFlagGroupForumsDiscoverySdui = require(parent.SharedFlags).FFlagGroupForumsDiscoverySdui
local FFlagProfilePlatformAddCurrentlyPlaying = require(ProfilePlatform.Flags.FFlagProfilePlatformAddCurrentlyPlaying)
local FFlagAboutBeforeActionClient = require(ProfilePlatform.Flags.FFlagAboutBeforeActionClient)
local FFlagProfilePlatformEnableMoments = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableMoments)
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk
local FFlagLuaProfileWebParity = require(parent.SharedFlags).FFlagLuaProfileWebParity

local function orderWithAboutBeforeActions(list)
	if not FFlagAboutBeforeActionClient then
		return list
	end
	local foundIndex, foundIndex2, foundIndex3
	for i, item in ipairs(list) do
		if item == Enums.Components.About then
			foundIndex = i
		elseif item == Enums.Components.Actions then
			foundIndex2 = i
		elseif FFlagProfilePlatformAddCurrentlyPlaying and item == Enums.Components.CurrentlyPlaying then
			foundIndex3 = i
		end
	end
	if foundIndex == nil or foundIndex2 == nil or foundIndex < foundIndex2 then
		return list
	end
	local joined = Cryo.List.join({}, list)
	if FFlagProfilePlatformAddCurrentlyPlaying and foundIndex3 then
		joined[foundIndex3], joined[foundIndex2], joined[foundIndex] = joined[foundIndex], joined[foundIndex3], joined[foundIndex2]
	else
		joined[foundIndex], joined[foundIndex2] = joined[foundIndex2], joined[foundIndex]
	end
	return joined
end

local function moveMomentsToTop(sections)
	local index
	for i, section in ipairs(sections) do
		if section == Enums.Components.Moments then
			index = i
			break
		end
	end
	if index == nil then
		return sections
	end
	local joined = Cryo.List.join({}, sections)
	table.remove(joined, index)
	local index2 = 1
	for i, v in ipairs(joined) do
		if v == Enums.Components.CurrentlyWearing then
			index2 = i
			break
		end
	end
	table.insert(joined, index2, Enums.Components.Moments)
	return joined
end

local v = {
	[Enums.Components.UserProfileHeader] = UserProfileHeader,
	[Enums.Components.CurrentlyWearing] = CurrentlyWearing,
	[Enums.Components.Actions] = CTARow,
	[Enums.Components.Experiences] = if FFlagExperiencesOnProfile then ExperiencesWideCarousel else Experiences,
	[Enums.Components.ViewFullProfile] = ViewFullProfile,
	[Enums.Components.About] = About.About,
	[Enums.Components.FavoriteExperiences] =
		if FFlagProfilePlatformEnableFavoriteExperiences then FavoriteExperiences else nil,

	[Enums.Components.Inventory] = if FFlagProfilePlatformEnableInventory then Inventory else nil,
	[Enums.Components.Store] = if FFlagProfilePlatformEnableStore then Store else nil,
	[Enums.Components.ProfileCompletion] = if FFlagEnableProfileCompletion then ProfileCompletion else nil,
	[Enums.Components.CurrentlyPlaying] = if FFlagProfilePlatformAddCurrentlyPlaying then CurrentlyPlaying else nil,
	[Enums.Components.Moments] = if FFlagProfilePlatformEnableMoments then Moments else nil,
	[Enums.Components.SeededPymk] = if FFlagProfilePlatformSeededPymk then SeededPymkCarouselContainer else nil,
}

local v2 = {
	[Enums.Components.CoverPhoto] = CoverPhoto,
	[Enums.Components.CommunityProfileHeader] = CommunityProfileHeader,
	[Enums.Components.About] = About.About,
	[Enums.Components.Actions] = CTARow,
	[Enums.Components.Experiences] = Experiences,
	[Enums.Components.Store] = Store,
	[Enums.Components.SocialLinks] = SocialLinks,
	[Enums.Components.ViewFullProfile] = ViewFullProfile,
	[Enums.Components.CommunityLocked] = if FFlagAddCommunityLockedToCommunityProfile then CommunityLocked else nil,
	[Enums.Components.Events] = if FFlagAddEventsToCommunityProfile then Events else nil,
	[Enums.Components.Announcements] = if FFlagGroupAnnouncementsSdui then Announcements else nil,
	[Enums.Components.GroupForumsDiscovery] = if FFlagGroupForumsDiscoverySdui then GroupForumsDiscovery else nil,
}

local v3 = {
	[Enums.Components.ContactProfileHeader] = ContactProfileHeader,
	[Enums.Components.ContactDescription] = ContactDescription,
	[Enums.Components.Actions] = CTARow,
}

local joined = if FFlagAXEnableProfileTab
	then Cryo.Dictionary.join(v, {
		[Enums.Components.UserProfileHeader] = MeTabUserProfileHeader,
		[Enums.Components.Actions] = Cryo.None,
	})
	else nil

return function(bySection, options, p, p2: string?, flag: boolean?)
	local options2 = options or {}
	local children = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, Constants.PAGE_PADDING),
		}),
	}

	if Cryo.isEmpty(options2) then
		children.loadingView = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, getPeekViewOpenHeightByProfileType(p)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})

		return children
	end

	local v4 = {}
	if p == Enums.ProfileTypes.User then
		v4 = if FFlagAXEnableProfileTab and flag then joined else v
	elseif p == Enums.ProfileTypes.Community then
		v4 = v2
	elseif p == Enums.ProfileTypes.Contact then
		v4 = v3
	end

	local sections
	if FFlagAboutBeforeActionClient and p == Enums.ProfileTypes.User then
		sections = orderWithAboutBeforeActions(options2)
	else
		sections = options2
	end

	if FFlagProfilePlatformEnableMoments and p == Enums.ProfileTypes.User and p2 == Enums.Sources.MomentsFeed then
		sections = moveMomentsToTop(sections)
	end

	for layoutOrder, section in sections do
		if FFlagLuaProfileWebParity and profileTemplateSections[section] then
			if bySection[section] then
				children[section] = React.createElement(ProfileTemplateSection, {
					section = section,
					layoutOrder = layoutOrder,
				})
			end
		else
			local entry = v4[section]

			if FFlagProfilePlatformEnableLazyLoadingComponents then
				if entry ~= nil and bySection[section] ~= nil then
					children[section] = React.createElement(entry, { layoutOrder = layoutOrder })
				end
			elseif entry ~= nil then
				children[section] = React.createElement(entry, { layoutOrder = layoutOrder })
			end
		end
	end

	if FFlagLuaProfileWebParity then
		local index = table.find(sections, Enums.Components.ViewMore)
		if index then
			local children2 = {}
			for i = index + 1, #sections do
				local section = sections[i]
				children2[section] = children[section]
				children[section] = nil
			end

			if next(children2) then
				children[Enums.Components.ViewMore] = React.createElement(ViewMore, { layoutOrder = index }, children2)
			end
		end
	end

	return children
end