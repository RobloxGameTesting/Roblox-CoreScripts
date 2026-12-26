local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local Types = require(ProfilePlatform.Common.Types)
local Foundation = require(parent.Foundation)

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useAreWebViewsSupported = require(ProfilePlatform.Hooks.useAreWebViewsSupported)
local ChipGroup = require(ProfilePlatform.Components.ChipGroup).ChipGroup

local useLocalUserId = RobloxAppHooks.useLocalUserId
local useSignalProfileInsightsByUserId = require(parent.ProfileInsights).useSignalProfileInsightsByUserId

local parent2 = script.Parent
local useSocialCountsData = require(parent2.hooks.useSocialCountsData)
local useSocialCountsActions = require(parent2.hooks.useSocialCountsActions)
local useSchoolChip = require(parent2.hooks.useSchoolChip)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)

local ChipSize = Foundation.Enums.ChipSize

local SharedFlags = require(parent.SharedFlags)
local FFlagAddIEMProfilePage = SharedFlags.FFlagAddIEMProfilePage
local FFlagEnableSocialTabsPage = SharedFlags.FFlagEnableSocialTabsPage
local FFlagProfilePlatformEnableSchoolChip = SharedFlags.FFlagProfilePlatformEnableSchoolChip
local FFlagProfilePlatformGracefulVisibility = require(ProfilePlatform.Flags.FFlagProfilePlatformGracefulVisibility)
local FFlagSocialTabsPageIxpEnabled = require(ProfilePlatform.Flags.FFlagSocialTabsPageIxpEnabled)
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow

local function SocialCountsChipRowContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local areWebViewsSupported = useAreWebViewsSupported()
	local localUserId = useLocalUserId()
	local dynamicSizeMargin, v = useDynamicSizeMargin()

	local profileId = profileWrapperContext.profileId
	local source = if FFlagAddIEMProfilePage then profileWrapperContext.sourceInfo.source else nil
	local flag = profileId == tostring(localUserId)

	local signalProfileInsightsByUserId = useSignalProfileInsightsByUserId({
		userId = profileId,
		rankingStrategy = "tc_info_boost",
	})

	local mutualFriends
	if signalProfileInsightsByUserId and signalProfileInsightsByUserId.mutualFriends then
		mutualFriends = signalProfileInsightsByUserId.mutualFriends
	else
		mutualFriends = {}
	end

	local list = {}
	for _, mutualFriend in ipairs(mutualFriends) do
		table.insert(list, mutualFriend.id)
	end

	local socialCountsData = useSocialCountsData(profileId, flag, areWebViewsSupported, list)

	local socialCountsActions = useSocialCountsActions(
		profileId,
		flag,
		profileAnalyticsContext,
		list,
		if FFlagEnableSocialTabsPage then props.title else nil,
		if FFlagSocialTabsPageIxpEnabled then areWebViewsSupported else nil
	)

	local schoolChip
	if FFlagProfilePlatformEnableSchoolChip then
		schoolChip = useSchoolChip(profileAnalyticsContext)
	end

	local chips = React.useMemo(function()
		local result = {}

		local isInExperienceProfile = FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile
		if FFlagProfilePlatformEnableSchoolChip and schoolChip and not isInExperienceProfile then
			table.insert(result, schoolChip)
		end

		for _, v in ipairs(socialCountsData) do
			if v.fieldName ~= "mutualFriendsCount" or tonumber(v.count) ~= 0 then
				local isDisabled = FFlagProfilePlatformGracefulVisibility
					and v.fieldName == "friendsCount"
					and v.isDisabled
				table.insert(result, {
					count = v.count,
					text = v.text,
					layoutOrder = v.layoutOrder,
					onActivated = if isDisabled or FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile
						then nil
						else socialCountsActions[v.fieldName],
					isDisabled = v.isDisabled,
					size = ChipSize.Medium,
					leading = v.leading,
					testId = if FFlagLuaAppAddTestIdsForArrow then `--profile-social-count-{v.fieldName}` else nil,
				})
			end
		end

		return result
	end, { socialCountsData, socialCountsActions, schoolChip, source })

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		Size = props.size,
		BackgroundTransparency = 1,
		[React.Change.AbsoluteSize] = v,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, dynamicSizeMargin),
			PaddingRight = UDim.new(0, dynamicSizeMargin),
		}),
		ChipGroup = React.createElement(ChipGroup, {
			chips = chips,
			automaticSize = Enum.AutomaticSize.Y,
			scrollingEnabledOverride = true,
			size = UDim2.new(1, 0, 0, 32),
			layoutOrder = props.layoutOrder,
		}),
	})
end

return SocialCountsChipRowContainer