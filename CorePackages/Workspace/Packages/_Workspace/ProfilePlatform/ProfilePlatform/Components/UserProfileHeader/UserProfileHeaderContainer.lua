local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local UserLib = require(parent.UserLib)
local Navigation = require(parent.Navigation)
local RoactUtils = require(parent.RoactUtils)
local SetAlias = require(parent.SetAlias)

local NetworkingUsers = require(ProfilePlatform.Networking.NetworkingUsers)
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local useNavigation = Navigation.useNavigation

local ProfileWrapperContext = require(ProfilePlatform.Contexts.ProfileWrapperContext)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local SocialStopwatch = require(parent.SocialStopwatch)

local Constants2 = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)

local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local UserProfileHeader = require(ProfilePlatform.Components.UserProfileHeader.UserProfileHeader)
local FFlagMoveInExperienceModeToEditProfile = require(parent.SharedFlags).FFlagMoveInExperienceModeToEditProfile

local EditProfileEnums = require(parent.EditProfile.Enums)

local UserProfiles = require(parent.UserProfiles)
local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch

local function fn(profileJsonComponent, profileWrapperContext, flag: boolean?) -- 1 equivalent call inferred from this helper
	local primaryName = profileJsonComponent.names.primaryName or ""

	if profileWrapperContext.profileUserNickname and flag and profileWrapperContext.profileUserNickname ~= "" then
		return profileWrapperContext.profileUserNickname .. " (" .. primaryName .. ")"
	end

	return primaryName
end

local function UserProfileHeaderContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local ref = React.useRef(false)
	local profileAnalyticsContext = useProfileAnalyticsContext()

	local profileId = profileWrapperContext.profileId

	local rbxthumb = getRbxthumbWithTypeSizeAndOptions(
		profileId,
		Constants.RbxthumbTypes.Avatar,
		Constants2.AVATAR_THUMBNAIL_SIZE
	)

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.UserProfileHeader)

	local platformName
	local userProfilesFetch = useUserProfilesFetch({
		userIds = { profileId },
		query = UserProfiles.Queries.userProfilesDisplayUserPlatformNamesByUserIds,
	})
	if userProfilesFetch.data then
		local platformName2 = UserProfiles.Selectors.getPlatformNameFromId(userProfilesFetch.data, profileId)
		if platformName2 and platformName2 ~= "" then
			platformName = platformName2
		end
	end

	local callback = React.useCallback(function()
		if not profileJsonComponent.editName then
			return
		end

		if profileJsonComponent.editName.field == Enums.NameTypes.DisplayName then
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.EditDisplayNameButton, {
				canSetDisplayName = ref.current,
			})

			if ref.current then
				navigation.navigate(EditProfileEnums.Screens.EditProfileSubScreen, {
					screen = EditProfileEnums.Screens.EditDisplayName,
					initialDisplayName = profileJsonComponent.names.primaryName,
				})
			else
				navigation.navigate(Enums.Screens.EditDisplayNameErrorModal)
			end
		else
			SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CustomizeNameOpened)
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.SetAliasButton)
			navigation.navigate(Enums.Screens.SetAliasModal, {
				profileUserId = profileId,
				origin = SetAlias.Analytics.EntryPoints.ProfileCardName,
			})
		end
	end, { navigation, profileJsonComponent.editName, profileJsonComponent.names })

	useEffectOnce(function()
		local function fn2() -- 1 equivalent call inferred from this helper
			return dispatch(NetworkingUsers.GetDisplayNameValidation.API(profileId, "testName"))
		end

		fn2():andThen(function() -- inferred equivalent call
			ref.current = true
		end)
			:catch(function()
				ref.current = false
			end)
	end, profileJsonComponent.editName and profileJsonComponent.editName.field == Enums.NameTypes.DisplayName)

	local shouldDisplayCounts = profileJsonComponent.counts ~= nil

	local hasUserProfileSettings, isInExperienceNameEnabled

	if not FFlagMoveInExperienceModeToEditProfile then
		hasUserProfileSettings = profileJsonComponent.userProfileSettings ~= nil
		if hasUserProfileSettings then
			isInExperienceNameEnabled = profileJsonComponent.userProfileSettings.isInExperienceNameEnabled
		end
	end

	return React.createElement(UserProfileHeader, {
		userThumbnail = rbxthumb,
		layoutOrder = props.layoutOrder,
		userId = tonumber(profileId),
		openEditName = if profileJsonComponent.editName then callback else nil,
		primaryName = fn(profileJsonComponent, profileWrapperContext), -- inferred equivalent call
		username = profileJsonComponent.names.username,
		isPremium = profileJsonComponent.isPremium,
		isVerified = profileJsonComponent.isVerified,
		isRobloxAdmin = profileJsonComponent.isRobloxAdmin,
		isEdited = profileJsonComponent.editName and profileJsonComponent.editName.isEdited,
		shouldDisplayUserProfileSettings =
			if FFlagMoveInExperienceModeToEditProfile then nil else hasUserProfileSettings,

		isInExperienceNameEnabled = if FFlagMoveInExperienceModeToEditProfile then nil else isInExperienceNameEnabled,
		shouldDisplayCounts = shouldDisplayCounts,
		platformName = platformName,
	})
end

return UserProfileHeaderContainer