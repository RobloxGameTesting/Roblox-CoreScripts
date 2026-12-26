local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Foundation = require(parent.Foundation)

local View = Foundation.View

local Constants = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local SocialIdentityContainer = require(ProfilePlatform.Components.UserProfileHeader.SocialIdentityContainer)
local ContextualInformation = require(ProfilePlatform.Components.UserProfileHeader.ContextualInformation)

local SocialChipCountsRowContainer = require(ProfilePlatform.Components.UserProfileHeader.SocialChipCountsRow).SocialChipCountsRowContainer
local UserProfileAvatar = require(ProfilePlatform.Components.UserProfileHeader.UserProfileAvatar)
local UserProfileSettingsToggle = require(ProfilePlatform.Components.UserProfileHeader.UserProfileSettingsToggle)
local AvatarHeadshotComponent = require(ProfilePlatform.Components.UserProfileHeader.AvatarHeadshotComponent)
local InspectAvatarTooltip = require(ProfilePlatform.Components.InspectAvatar.InspectAvatarTooltip)

local FFlagMoveInExperienceModeToEditProfile = require(parent.SharedFlags).FFlagMoveInExperienceModeToEditProfile
local defineFastFlag = game:DefineFastFlag("DisableStreamerModeToggle", false)
local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local FFlagSwitchProfileWidthHookToSocialCommon = SharedFlags.FFlagSwitchProfileWidthHookToSocialCommon
local FFlagTrustedFriendStarEnabled = SharedFlags.FFlagTrustedFriendStarEnabled
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)
local useProfileCardWidth = require(ProfilePlatform.Hooks.useProfileCardWidth)
local hooksUseProfileCardWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileCardWidth
local useShouldShowContextualInformation = require(ProfilePlatform.Hooks.useShouldShowContextualInformation)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useShouldResizeAvatar = require(ProfilePlatform.Hooks.useShouldResizeAvatar)
local useOpenAboutDetailsSheet = require(ProfilePlatform.Hooks.useOpenAboutDetailsSheet)
local FFlagProfilePlatformMeTabMobileProfileHero = SharedFlags.FFlagProfilePlatformMeTabMobileProfileHero
local Presence = require(ProfilePlatform.Rodux.Presence)
local convertPresenceEnum = require(ProfilePlatform.Utils.convertPresenceEnum)
local RoactUtils = require(parent.RoactUtils)
local useEffectOnMount = RoactUtils.Hooks.useEffectOnMount
local FFlagSocialEnableProfileInspectAndBuy = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuy
local FFlagProfileInspectAvatarCWEntry = require(ProfilePlatform.Flags.FFlagProfileInspectAvatarCWEntry)
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip

local InspectAvatarShopChip = if FFlagProfileInspectAvatarShopChip
	then require(ProfilePlatform.Components.InspectAvatar.InspectAvatarShopChip)
	else nil

local useInspectAvatarHeroRegistration = if FFlagProfileInspectAvatarSlideIn
	then require(ProfilePlatform.Components.InspectAvatar.SlideIn.useInspectAvatarHeroRegistration)
	else nil

local useInspectAvatarChromeFade = if FFlagProfileInspectAvatarSlideIn
	then require(ProfilePlatform.Components.InspectAvatar.SlideIn.useInspectAvatarChromeFade)
	else nil

local FFlagSocialEnableProfileInspectAndBuyAnalytics = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuyAnalytics
local FFlagEnableSocialTabsPage = require(parent.SharedFlags).FFlagEnableSocialTabsPage
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceStore = require(parent.DataHydration).Presence.PresenceStore.get()
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)

local v = { skipFetch = true }

local function UserProfileHeader(props)
	local userThumbnail = props.userThumbnail
	local isPeekView
	local v2 = if FFlagProfileInspectAvatarShopChip then true else nil
	local height
	local meTabMobile
	local shouldShowContextualInformation = false
	local userPresenceType
	local localUserId = if FFlagSocialEnableProfileInspectAndBuy then useLocalUserId() else nil

	local v3 = if FFlagSocialEnableProfileInspectAndBuy then tostring(props.userId) == tostring(localUserId) else nil

	local navigation = if FFlagSocialEnableProfileInspectAndBuy then useNavigation() else nil

	local ref = if FFlagSocialEnableProfileInspectAndBuy then React.useRef(nil) else nil

	local ref2 = if FFlagSocialEnableProfileInspectAndBuy then React.useRef(nil) else nil

	local profileAnalyticsContext =
		if FFlagSocialEnableProfileInspectAndBuyAnalytics then useProfileAnalyticsContext() else nil

	local profileSessionId =
		if FFlagSocialEnableProfileInspectAndBuyAnalytics then useProfileWrapperContext().profileSessionId else nil

	local fn = if FFlagSocialEnableProfileInspectAndBuy
		then React.useCallback(function(p: string?)
			if FFlagSocialEnableProfileInspectAndBuyAnalytics then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarOpened, {
					profileSessionId = profileSessionId,
					source = if FFlagProfileInspectAvatarShopChip then p else nil,
				})
			end
			if ref2.current then
				ref2.current.onDismiss()
			end
			navigation.navigate(Enums.Screens.InspectAvatarSheet)
		end, { profileAnalyticsContext, profileSessionId, navigation, ref2 })
		else nil

	local v4 = if FFlagProfileInspectAvatarShopChip
		then React.useCallback(function()
			fn("avatar")
		end, { fn })
		else nil

	local onActivated = if FFlagProfileInspectAvatarShopChip
		then React.useCallback(function()
			fn("shopChip")
		end, { fn })
		else nil

	local inspectAvatarHeroRegistration =
		if FFlagProfileInspectAvatarSlideIn then useInspectAvatarHeroRegistration(tostring(props.userId)) else nil

	local state, setState
	local v5
	if FFlagProfileInspectAvatarShopChip then
		state, setState = React.useState(nil)
		local ref3 = React.useRef(tostring(props.userId))
		ref3.current = tostring(props.userId)
		v5 = ref3
	end

	local isReady = if FFlagProfileInspectAvatarShopChip then state == tostring(props.userId) else false

	local v6 = if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip
		then React.useCallback(function(p)
			if inspectAvatarHeroRegistration then
				inspectAvatarHeroRegistration(p)
			end
			local userId = tostring(props.userId)
			if setState and v5 and v5.current == userId then
				setState(userId)
			end
		end, { inspectAvatarHeroRegistration, props.userId })
		else nil

	local inspectAvatarChromeFade
	if FFlagProfileInspectAvatarSlideIn then
		inspectAvatarChromeFade = useInspectAvatarChromeFade(tostring(props.userId))
	end

	local openAboutDetailsSheet = if FFlagTrustedFriendStarEnabled then useOpenAboutDetailsSheet() else nil

	if FFlagProfilePlatformNewProfileHeader then
		local profileFormFactor = useProfileFormFactor()
		isPeekView = profileFormFactor.formFactor == Enums.ProfileFormFactor.PeekView
		if FFlagProfileInspectAvatarShopChip then
			local isPeekViewFullyOpen = useProfileScrollContext().isPeekViewFullyOpen
			v2 = not isPeekView or isPeekViewFullyOpen
		end

		local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

		local profileCardWidth
		if FFlagSwitchProfileWidthHookToSocialCommon then
			profileCardWidth = hooksUseProfileCardWidth()
		else
			profileCardWidth = useProfileCardWidth(isWide)
		end

		local profileWrapperContext = useProfileWrapperContext()
		local profileId = profileWrapperContext.profileId
		useEffectOnMount(function()
			presenceStore.RefreshPresenceByUserId(tostring(profileId))
		end)
		local getPresenceByUserId = useGetPresenceByUserId(profileId, v)
		userPresenceType = convertPresenceEnum(
			if getPresenceByUserId then getPresenceByUserId.userPresenceType else Presence.Enums.PresenceType.Offline,
			if getPresenceByUserId and getPresenceByUserId.universeId ~= "" then tonumber(getPresenceByUserId.universeId) else nil
		)

		shouldShowContextualInformation = useShouldShowContextualInformation(userPresenceType)

		local shouldResizeAvatar = if FFlagProfilePlatformMeTabMobileProfileHero then useShouldResizeAvatar() else false

		if FFlagProfilePlatformMeTabMobileProfileHero and shouldResizeAvatar then
			height = profileCardWidth
				* (Constants.ME_TAB_MOBILE_AVATAR_HEIGHT_ASPECT + Constants.ME_TAB_MOBILE_TOP_BACKGROUND_INSET_RATIO)
		else
			height = profileCardWidth * 0.75
		end
		if FFlagProfilePlatformMeTabMobileProfileHero and shouldResizeAvatar then
			meTabMobile = Enums.ProfileAvatarLayoutVariant.MeTabMobile
		else
			meTabMobile = nil
		end
	end
	if FFlagProfileInspectAvatarShopChip then
		local v7 = FFlagProfilePlatformNewProfileHeader and not v3 and v2 and isReady

		local ref3 = React.useRef(nil)
		React.useEffect(function()
			if not v7 or not FFlagSocialEnableProfileInspectAndBuyAnalytics then
				return
			end
			local current = ref3.current
			if current and current.sessionId == profileSessionId then
				return
			end
			ref3.current = { sessionId = profileSessionId }
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarShopChipShown, {
				profileSessionId = profileSessionId,
			})
		end, { v7, profileAnalyticsContext, profileSessionId })
	end

	if FFlagProfilePlatformNewProfileHeader then
		return React.createElement(View, {
			tag = "col gap-large size-full-0 auto-y",
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
		}, {
			UserProfileAvatar = if FFlagSocialEnableProfileInspectAndBuy and not v3
				then React.createElement(
					"TextButton",
					{
						Size = UDim2.new(1, 0, 0, height or 0),
						BackgroundTransparency = 1,
						Text = "",
						LayoutOrder = 1,
						[React.Event.Activated] = if FFlagProfileInspectAvatarShopChip then v4 else fn,
					},
					{
						Avatar = React.createElement(UserProfileAvatar, {
							userThumbnail = userThumbnail,
							userId = props.userId,
							isPeekView = isPeekView,
							height = height,
							layoutVariant = meTabMobile,
							layoutOrder = 1,
							onSceneReady = if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip
								then v6
								else nil,
						}),

						ShopChip = if FFlagProfileInspectAvatarShopChip and v2
							then React.createElement(InspectAvatarShopChip, {
								onActivated = onActivated,
								bottomInset = Constants.AVATAR_HEADSHOT_HEIGHT / 2,
								fade = if FFlagProfileInspectAvatarSlideIn then inspectAvatarChromeFade else nil,
								isReady = isReady,
							})
							else nil,

						TooltipAnchor = if FFlagProfileInspectAvatarCWEntry
							then nil
							else React.createElement(View, {
								tag = "position-center-center anchor-center-center size-50",
								BackgroundTransparency = 1,
								ref = ref,
							}),
						Tooltip = if FFlagProfileInspectAvatarCWEntry
							then nil
							else React.createElement(InspectAvatarTooltip, {
								anchorRef = ref,
								ref = ref2,
							}),
					}
				)
				else React.createElement(UserProfileAvatar, {
					userThumbnail = userThumbnail,
					userId = props.userId,
					isPeekView = isPeekView,
					height = height,
					layoutVariant = meTabMobile,
					layoutOrder = 1,
				}),
			AvatarHeadshotContainer = React.createElement(View, {
				tag = { ["size-full-0 auto-y"] = true },
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				AvatarHeadshotComponent = React.createElement(AvatarHeadshotComponent, {
					layoutOrder = 1,
					groupTransparency = if FFlagProfileInspectAvatarSlideIn then inspectAvatarChromeFade else nil,
					userId = tostring(props.userId),
					primaryName = props.primaryName,
					username = props.username,
					userPresenceType = userPresenceType,
					isPremium = props.isPremium,
					isVerified = props.isVerified,
					isRobloxAdmin = props.isRobloxAdmin,
					platformName = props.platformName,
					showInsignia = if FFlagTrustedFriendStarEnabled then true else nil,
					openAboutDetailsSheet = if FFlagTrustedFriendStarEnabled then openAboutDetailsSheet else nil,
				}),
			}),

			ContextualInformation = if shouldShowContextualInformation
				then React.createElement(ContextualInformation, {
					size = UDim2.fromScale(1, 0),
					layoutOrder = 3,
				})
				else nil,

			SocialCountsRow = if props.shouldDisplayCounts
				then React.createElement(SocialChipCountsRowContainer, {
					size = UDim2.fromScale(1, 0),
					layoutOrder = 4,
					title = if FFlagEnableSocialTabsPage then `@{props.username}` else nil,
				})
				else nil,
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, Constants.USER_PROFILE_HEADER_HEIGHT),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		UserProfileAvatar = if FFlagSocialEnableProfileInspectAndBuy and not v3
			then React.createElement(
				"TextButton",
				{
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					[React.Event.Activated] = if FFlagProfileInspectAvatarShopChip then v4 else fn,
				},
				{
					Avatar = React.createElement(UserProfileAvatar, {
						userThumbnail = userThumbnail,
						userId = props.userId,
					}),
					TooltipAnchor = if FFlagProfileInspectAvatarCWEntry
						then nil
						else React.createElement(View, {
							tag = "position-center-center anchor-center-center size-50",
							BackgroundTransparency = 1,
							ref = ref,
						}),
					Tooltip = if FFlagProfileInspectAvatarCWEntry
						then nil
						else React.createElement(InspectAvatarTooltip, {
							anchorRef = ref,
							ref = ref2,
						}),
				}
			)
			else React.createElement(UserProfileAvatar, {
				userThumbnail = userThumbnail,
				userId = props.userId,
			}),

		ProfileTextFrame = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			ZIndex = 10,
		}, {
			UIListLayoutOrder = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, 8),
			}),

			SocialIdentity = React.createElement(SocialIdentityContainer, {
				size = UDim2.fromScale(1, 0),
				layoutOrder = 1,
				primaryName = props.primaryName,
				username = props.username,
				isPremium = props.isPremium,
				isVerified = props.isVerified,
				isEdited = props.isEdited,
				openEditName = props.openEditName,
				platformName = props.platformName,
			}),

			UserProfileSettingsToggle = if not FFlagMoveInExperienceModeToEditProfile and not defineFastFlag and props.shouldDisplayUserProfileSettings
				then React.createElement(UserProfileSettingsToggle, {
					size = UDim2.new(1, 0, 0, 30),
					layoutOrder = 2,
					isInExperienceNameEnabled = props.isInExperienceNameEnabled,
				})
				else nil,

			ContextualInformation = React.createElement(ContextualInformation, {
				size = UDim2.fromScale(1, 0),
				layoutOrder = if FFlagMoveInExperienceModeToEditProfile then 2 else 3,
			}),

			SocialCountsRow = if props.shouldDisplayCounts
				then React.createElement(SocialChipCountsRowContainer, {
					size = UDim2.fromScale(1, 0),
					layoutOrder = if FFlagMoveInExperienceModeToEditProfile then 3 else 4,
					title = if FFlagEnableSocialTabsPage then `@{props.username}` else nil,
				})
				else nil,
		}),
	})
end

return UserProfileHeader