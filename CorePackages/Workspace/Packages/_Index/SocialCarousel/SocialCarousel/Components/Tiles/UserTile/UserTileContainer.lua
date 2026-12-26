local IXPService = game:GetService("IXPService")

local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local GameJoinCard = require(parent.GameJoinCard)
local PlayerContextualMenu = require(parent.PlayerContextualMenu)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DataStatus = require(parent.DataHydration).DataStatus
local UserProfiles = require(parent.UserProfiles)
local SocialCommon = require(parent.SocialCommon)
local useJoinUserInExperience = require(parent.SocialExperienceJoin).useJoinUserInExperience
local Enums = require(parent.FriendsNetworking).Enums
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local FFlagSocialCarouselUseProfileStore = require(parent.SharedFlags).FFlagSocialCarouselUseProfileStore
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile
local FFlagMobileGameJoinCardVideo = require(parent.SharedFlags).FFlagMobileGameJoinCardVideo
local FFlagSocialCarouselBuildPresence = require(parent.SharedFlags).FFlagSocialCarouselBuildPresence
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local userProfileStore = UserProfiles.Stores.UserProfileStore.get()
local PresenceTypes = SocialCommon.Enums.PresenceTypes
local enums = require(parent.SocialLuaAnalytics).Analytics.Enums
local Enums2 = require(SocialCarousel.Common.Enums)
local Localization = require(parent.Localization)
local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local usePreferredInput = Responsive.usePreferredInput
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useDeviceType = require(parent.RobloxAppHooks).useDeviceType

local useNavigation = require(parent.Navigation).useNavigation
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local View = Foundation.View
local AppPage = RobloxAppEnums.AppPage
local useLocalization = Localization.Hooks.useLocalization
local Tile = Enums2.Tile

local UserTile = require(script.Parent.UserTile)
local UserTileEventHandlers = require(parent.UserTile).UserTileEventHandlers
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local Constants = require(SocialCarousel.Common.Constants)
local TILE_CLICK_TARGETS = Constants.ANALYTICS.TILE_CLICK_TARGETS
local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local useBuildCard = require(script.Parent.useBuildCard)

local useJoinCardSurface = GameJoinCard.useJoinCardSurface
local usePlayerNameWithPlatform = GameJoinCard.usePlayerNameWithPlatform
local JoinCardSurface = GameJoinCard.JoinCardSurface
local DesktopGameJoinCardContainer = GameJoinCard.DesktopGameJoinCardContainer
local useAgeCheckCompletionLogger = GameJoinCard.Analytics.useAgeCheckUpsellAnalytics.useAgeCheckCompletionLogger
local useGameJoinCardNavigation = GameJoinCard.useGameJoinCardNavigation
local GameJoinCardTTI = GameJoinCard.Telemetry.GameJoinCardTTI

local defineFastString = game:DefineFastString(
	"SocialCarouselVendorImagePath",
	"rbxasset://textures/ui/Shell/Icons/PlatformLogo.png"
)
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local FFlagSocialCarouselEnableUserSeenEvents = require(SocialCarousel.Flags.FFlagSocialCarouselEnableUserSeenEvents)

local FFlagSocialCarouselUseConsolePolicyForCta = require(parent.SharedFlags).FFlagSocialCarouselUseConsolePolicyForCta
local FFlagSocialPlayIarcRatingLogo = require(parent.SharedFlags).FFlagSocialPlayIarcRatingLogo
local FFlagSocialCarouselShowPlusBadge = require(SocialCarousel.Flags.FFlagSocialCarouselShowPlusBadge)
local FFlagSocialCarouselInGamePlayIcon = require(parent.SharedFlags).FFlagSocialCarouselInGamePlayIcon

local DiscoveryAnalytics = if FFlagSocialCarouselInGamePlayIcon then require(parent.DiscoveryAnalytics) else nil

local HttpService = if FFlagSocialCarouselInGamePlayIcon then game:GetService("HttpService") else nil
local FFlagConsoleOpenMobileGameJoinCard = require(parent.SharedFlags).FFlagConsoleOpenMobileGameJoinCard
local FFlagConsoleOpenGameJoinCard = require(parent.SharedFlags).FFlagConsoleOpenGameJoinCard
local FFlagShowRequestsInCarouselForAllUsers = require(parent.SharedFlags).FFlagShowRequestsInCarouselForAllUsers
local FFlagMobileGameJoinCardGamepadSupport = require(parent.SharedFlags).FFlagMobileGameJoinCardGamepadSupport
local FFlagDesktopGameJoinCardGamepadSupport = require(parent.SharedFlags).FFlagDesktopGameJoinCardGamepadSupport
local FFlagCoplayHistoryGameJoinCard = require(parent.SharedFlags).FFlagCoplayHistoryGameJoinCard

local useFriendCoplayHistory =
	if FFlagCoplayHistoryGameJoinCard then require(SocialCarousel.Hooks.useFriendCoplayHistory) else nil

local defineFastString2 = game:DefineFastString(
	"SocialViewFriendSortInGameFriendsLayer",
	"Social.ViewFriendSortInGameFriends"
)

local function fn(data)
	if FFlagShowRequestsInCarouselForAllUsers and data.tileType == Tile.FriendRequest then
		return Enum.FriendStatus.FriendRequestReceived
	end

	if data.tileType ~= Tile.Recommendation then
		return Enum.FriendStatus.Friend
	end

	if data.isFriendWithUser then
		return Enum.FriendStatus.Friend
	elseif data.hasIncomingFriendRequest then
		return Enum.FriendStatus.FriendRequestReceived
	elseif data.hasPendingFriendRequest then
		return Enum.FriendStatus.FriendRequestSent
	end
	return Enum.FriendStatus.NotFriend
end

local function fn2(presence, p): boolean -- 1 equivalent call inferred from this helper
	return presence ~= nil or p == DataStatus.Ready or p == DataStatus.Failed
end

local function fn3(item, isFriendRequest: boolean?, presence) -- 1 equivalent call inferred from this helper
	if isFriendRequest and presence then
		local clone = table.clone(item)
		clone.presence = presence
		return clone
	end
	return item
end

local function UserTileContainer(props)
	local ref = React.useRef(nil)
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local preferredInput, v, isPhoneOrTablet, v2, v3, isConsole

	if FFlagSocialPlayIarcRatingLogo then
		local joinCardSurface = useJoinCardSurface()
		preferredInput = joinCardSurface.preferredInput
		v = joinCardSurface.isDirectionalInput
		isPhoneOrTablet = joinCardSurface.isPhoneOrTablet

		v2 = joinCardSurface.surface == JoinCardSurface.ConsoleMenu
		v3 = joinCardSurface.surface == JoinCardSurface.MobileSheet
		isConsole = joinCardSurface.isConsoleCard
	else
		local deviceType
		if FFlagMobileGameJoinCardGamepadSupport or FFlagDesktopGameJoinCardGamepadSupport then
			deviceType = useDeviceType()
		end

		preferredInput = usePreferredInput()
		local isDirectional = preferredInput == Responsive.Input.Directional

		v2 = isDirectional
		if FFlagSocialCarouselUseConsolePolicyForCta or FFlagMobileGameJoinCardGamepadSupport then
			v2 = useAppPolicy(function(p)
				return p.getUseConsoleGameJoinCard()
			end)
		end

		if FFlagDesktopGameJoinCardGamepadSupport and deviceType == RobloxAppEnums.DeviceType.Desktop then
			v2 = false
		end

		v = preferredInput == Responsive.Input.Directional

		isPhoneOrTablet = deviceType == RobloxAppEnums.DeviceType.Phone
			or deviceType == RobloxAppEnums.DeviceType.Tablet

		v3 = (if FFlagMobileGameJoinCardGamepadSupport then isPhoneOrTablet or preferredInput == Responsive.Input.Touch else preferredInput == Responsive.Input.Touch)
			or FFlagConsoleOpenMobileGameJoinCard and v2

		if FFlagDesktopGameJoinCardGamepadSupport then
			isConsole = isDirectional and deviceType ~= RobloxAppEnums.DeviceType.Desktop
		else
			isConsole = isDirectional
		end

		if FFlagConsoleOpenGameJoinCard then
			isConsole = v2
		end
	end

	local socialCarouselContext = useSocialCarouselContext()
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local userPressed = socialCarouselAnalytics.userPressed
	local userSeen = socialCarouselAnalytics.userSeen
	local localization = useLocalization({
		suggestedLabel = "Feature.Friends.Label.Suggested",
		friendRequestLabel = FFlagShowRequestsInCarouselForAllUsers and "Feature.Friends.Label.FriendRequest" or nil,

		playedWithLabel = FFlagCoplayHistoryGameJoinCard and "Feature.GameJoin.Label.PlayedWith" or nil,
	})

	local isFriendRequest, presence, v4
	if FFlagShowRequestsInCarouselForAllUsers then
		isFriendRequest = props.item.tileType == Tile.FriendRequest

		presence, v4 = useGetPresenceByUserId(if isFriendRequest then props.item.id else nil)
	end
	local result = React.useMemo(function()
		if FFlagShowRequestsInCarouselForAllUsers then
			return fn3(props.item, isFriendRequest, presence) -- inferred equivalent call
		end
		return props.item
	end, { props.item, isFriendRequest, presence })
	local result2 = fn2(presence, v4) -- inferred equivalent call
	local result3 = React.useMemo(function()
		if FFlagShowRequestsInCarouselForAllUsers and isFriendRequest and result2 then
			local clone = table.clone(props.item)
			clone.presence = presence or { userPresenceType = PresenceTypes.Offline }
			return clone
		end
		return props.item
	end, { props.item, isFriendRequest, presence, result2 })

	local subjectPresence = if (not FFlagShowRequestsInCarouselForAllUsers or not isFriendRequest) and props.item.presence
		then (if FFlagSocialPlayIarcRatingLogo then SocialCommon.Utils.toSubjectPresence(props.item.presence) else {
			locationString = props.item.presence.lastLocation,
			locationPlaceId = props.item.presence.placeId,
			locationRootPlaceId = props.item.presence.rootPlaceId,
			locationUniverseId = props.item.presence.universeId,
			status = props.item.presence.userPresenceType,
		})
		else nil
	local playerName, platformName, platformProfileId

	if FFlagSocialPlayIarcRatingLogo then
		local playerNameWithPlatform = usePlayerNameWithPlatform(props.item.id)
		playerName = playerNameWithPlatform.combinedName
		platformName = playerNameWithPlatform.platformName
		platformProfileId = playerNameWithPlatform.platformProfileId
	elseif FFlagSocialCarouselUseProfileStore then
		local namesByUserIds = React.useMemo(function()
			return userProfileStore.fetchNamesByUserIds({ props.item.id }, nil, FFlagUserProfilePlatformProfile)
		end, { props.item.id })

		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v and v.names then v.names.getCombinedName(p) else nil
			end)
		end, { namesByUserIds })

		local computed2 = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v and v.names then v.names.getPlatformName(p) else nil
			end)
		end, { namesByUserIds })

		playerName = SignalsReact.useSignalState(computed)
		platformName = SignalsReact.useSignalState(computed2)

		local computed3 = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v then v.getPlatformProfileId(p) else nil
			end)
		end, { namesByUserIds })

		platformProfileId = SignalsReact.useSignalState(computed3)
	else
		local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = { props.item.id },
			query = UserProfiles.Queries.userProfilesDisplayUserPlatformNamesByUserIds,
		})

		playerName = React.useMemo(function()
			if not userProfilesFetch.data then
				return nil
			end

			return UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, props.item.id)
		end, { userProfilesFetch.data })

		platformName = React.useMemo(function()
			if not userProfilesFetch.data then
				return nil
			end

			return UserProfiles.Selectors.getPlatformNameFromId(userProfilesFetch.data, props.item.id)
		end, { userProfilesFetch.data })

		platformProfileId = React.useMemo(function()
			if not userProfilesFetch.data then
				return nil
			end

			return UserProfiles.Selectors.getPlatformProfileIdFromId(userProfilesFetch.data, props.item.id)
		end, { userProfilesFetch.data, props.item.id })
	end

	local isRobloxSubscriber
	if FFlagSocialCarouselShowPlusBadge then
		isRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber(props.item.id)
	end

	local v5, fn4 = React.useState(false)
	local setOpenGameJoinCardUserId = socialCarouselContext.setOpenGameJoinCardUserId
	if setOpenGameJoinCardUserId then
		v5 = socialCarouselContext.openGameJoinCardUserId == props.item.id

		fn4 = function(flag)
			if flag then
				setOpenGameJoinCardUserId(props.item.id)
			else
				setOpenGameJoinCardUserId(function(id: string?): string?
					if id == props.item.id then
						return nil
					end
					return id
				end)
			end
		end
	end

	local buildCard = if FFlagSocialCarouselBuildPresence
		then useBuildCard({
			userId = props.item.id,
			playerName = playerName or "",
			presence = props.item.presence,
			preferredInput = preferredInput,
			isPhoneOrTablet = isPhoneOrTablet,
			anchorRef = ref,
		})
		else nil
	local v6 = if FFlagMobileGameJoinCardGamepadSupport then v3 else nil

	local v7
	if FFlagMobileGameJoinCardGamepadSupport or FFlagDesktopGameJoinCardGamepadSupport then
		v7 = v2
	end

	local joinSheetUserIdRef =
		if FFlagSocialCarouselInGameTitleMarquee then socialCarouselContext.joinSheetUserIdRef else nil

	local callback
	if FFlagShowRequestsInCarouselForAllUsers then
		callback = React.useCallback(function()
			local fn5 = if FFlagEnableSplitPane then navigation.push else navigation.navigate
			fn5(AppPage.ProfilePlatform, {
				detail = props.item.id,
				extraProps = { source = enums.Sources.HomePageFriendsCarousel },
			})
		end, { navigation, props.item.id })
	end

	local isInGame = FFlagSocialCarouselInGamePlayIcon
		and props.item.onActivated == nil
		and props.item.tileType == Tile.Friend
		and props.item.presence ~= nil
		and props.item.presence.userPresenceType == PresenceTypes.InGame

	local mostFrequentUniverseId
	local v8
	if FFlagCoplayHistoryGameJoinCard then
		local v9 = not v2 or FFlagConsoleOpenGameJoinCard or FFlagConsoleOpenMobileGameJoinCard and v3

		local v10 = v9
			and props.item.onActivated == nil
			and props.item.tileType == Tile.Friend
			and props.item.presence ~= nil
			and props.item.presence.userPresenceType == PresenceTypes.Online
			and not (FFlagSocialCarouselBuildPresence and buildCard.isInBuild)
		local friendCoplayHistory = useFriendCoplayHistory(props.item.id, v10)
		mostFrequentUniverseId = if v10 then friendCoplayHistory.mostFrequentUniverseId else nil
		v8 = mostFrequentUniverseId ~= nil
	end

	local joinUserInExperience = if FFlagSocialCarouselInGamePlayIcon
		then useJoinUserInExperience(props.item.id, {
			isHomePageCarousel = true,
			homepageCarouselAbsolutePosition = props.index,
			presence = props.item.presence,
			onAgeCheckCompletion = useAgeCheckCompletionLogger(
				if props.item.presence then tostring(props.item.presence.universeId) else ""
			),
		})
		else nil

	local callback2 = React.useCallback(
		function(_, tileClickTarget: string?)
			if
				FFlagSocialCarouselInGamePlayIcon
				and isInGame
				and not joinUserInExperience.isLoading
				and tileClickTarget == TILE_CLICK_TARGETS.PLAY_ICON
			then
				local presence = props.item.presence
				local placeId = if presence and presence.placeId ~= nil then tostring(presence.placeId) else ""
				local rootPlaceId = if presence then tonumber(presence.rootPlaceId) else nil
				if placeId ~= "" and rootPlaceId ~= nil then
					DiscoveryAnalytics.Events.gamePlayIntent(
						socialCarouselContext.eventIngest,
						DiscoveryAnalytics.Constants.Context.PeopleListInHomePage,
						{
							placeId = placeId,
							rootPlaceId = rootPlaceId,
							friendId = props.item.id,
							joinAttemptId = HttpService:GenerateGUID(false),
						}
					)
				end
				userPressed(result3, {
					absolutePosition = props.index,
					tileClickTarget = tileClickTarget,
				})
				joinUserInExperience.joinExperience()
				return
			end
			if props.item.onActivated then
				props.item.onActivated(props.item)
			else
				local isInGame2 = props.item.presence ~= nil
					and props.item.presence.userPresenceType == PresenceTypes.InGame
				local v = v2 and isInGame2
				if FFlagShowRequestsInCarouselForAllUsers and isFriendRequest and callback then
					callback()
				elseif
					v
					and not (FFlagConsoleOpenMobileGameJoinCard and v3 and isInGame2 or FFlagConsoleOpenGameJoinCard)
				then
					dispatch(PlayerContextualMenu.openPlayerContextualMenu({
						subjectUserId = props.item.id,
						subjectPresence = subjectPresence,
						robloxFriendshipStatus = fn(props.item),
						friendshipOriginSourceType = Enums.FriendshipOriginSourceType.FriendRecommendations.rawValue(),
					}))
				elseif props.item.presence and props.item.presence.userPresenceType == PresenceTypes.InGame then
					IXPService:LogFlagLinkedUserLayerExposure(defineFastString2)
					if v3 then
						GameJoinCardTTI.trackMobileCardClickStart()

						if joinSheetUserIdRef ~= nil then
							joinSheetUserIdRef.current = props.item.id
						end
						navigation.navigate(AppPage.GameJoinCard, {
							userId = props.item.id,
							homepageCarouselAbsolutePosition = props.index,
							isBannerVideoEnabled = if FFlagMobileGameJoinCardVideo
								then socialCarouselContext.isJoinCardVideoEnabled
								else nil,

							videoPlaybackContext =
								if FFlagMobileGameJoinCardVideo then socialCarouselContext.videoPlaybackContext else nil,
						})
					else
						fn4(not v5)
					end
				elseif FFlagSocialCarouselBuildPresence and buildCard.isInBuild and buildCard.canOpen then
					buildCard.onActivated()
				elseif FFlagCoplayHistoryGameJoinCard and v8 then
					if v3 then
						GameJoinCardTTI.trackMobileCardClickStart()
						if joinSheetUserIdRef ~= nil then
							joinSheetUserIdRef.current = props.item.id
						end
						navigation.navigate(AppPage.GameJoinCard, {
							userId = props.item.id,
							homepageCarouselAbsolutePosition = props.index,
							universeId = mostFrequentUniverseId,
							isCoplayInviteCard = true,
							isBannerVideoEnabled = if FFlagMobileGameJoinCardVideo
								then socialCarouselContext.isJoinCardVideoEnabled
								else nil,

							videoPlaybackContext =
								if FFlagMobileGameJoinCardVideo then socialCarouselContext.videoPlaybackContext else nil,
						})
					else
						fn4(not v5)
					end
				elseif FFlagShowRequestsInCarouselForAllUsers and callback then
					callback()
				else
					local fn5 = if FFlagEnableSplitPane then navigation.push else navigation.navigate
					fn5(AppPage.ProfilePlatform, {
						detail = props.item.id,
						extraProps = { source = enums.Sources.HomePageFriendsCarousel },
					})
				end
			end

			userPressed(result3, {
				absolutePosition = props.index,
				tileClickTarget = if FFlagSocialCarouselInGamePlayIcon and isInGame then tileClickTarget else nil,
			})
		end,
		{
			props.item,
			v5,
			if FFlagSocialCarouselInGamePlayIcon then isInGame else nil,
			if FFlagSocialCarouselInGamePlayIcon then joinUserInExperience.joinExperience else nil,
			if FFlagSocialCarouselInGamePlayIcon then joinUserInExperience.isLoading else nil,
			if FFlagSocialCarouselInGamePlayIcon then socialCarouselContext.eventIngest else nil,
			v6,
			v7,
			if FFlagSocialCarouselInGameTitleMarquee then joinSheetUserIdRef else nil,
			FFlagSocialCarouselBuildPresence and buildCard,
			if FFlagShowRequestsInCarouselForAllUsers then isFriendRequest else nil,
			if FFlagShowRequestsInCarouselForAllUsers then callback else nil,
			if FFlagShowRequestsInCarouselForAllUsers then navigation else nil,
			result3,
			dispatch,
			userPressed,
			v2,
			props.index,
			v3,
			subjectPresence,
			if FFlagMobileGameJoinCardVideo then socialCarouselContext.isJoinCardVideoEnabled else nil,
			if FFlagMobileGameJoinCardVideo then socialCarouselContext.videoPlaybackContext else nil,
			if FFlagCoplayHistoryGameJoinCard then v8 else nil,
			if FFlagCoplayHistoryGameJoinCard then mostFrequentUniverseId else nil,
		}
	)

	local onActivated = if FFlagSocialCarouselInGamePlayIcon
		then React.useCallback(function()
			callback2(nil, TILE_CLICK_TARGETS.AVATAR)
		end, { callback2 })
		else callback2

	local v9 = if FFlagSocialCarouselInGamePlayIcon
		then React.useCallback(function()
			callback2(nil, TILE_CLICK_TARGETS.TILE_TEXT)
		end, { callback2 })
		else nil

	local v10 = if FFlagSocialCarouselInGamePlayIcon
		then React.useCallback(function()
			callback2(nil, TILE_CLICK_TARGETS.PLAY_ICON)
		end, { callback2 })
		else nil

	local contextualText = React.useMemo(
		function()
			if FFlagShowRequestsInCarouselForAllUsers and isFriendRequest then
				return localization.friendRequestLabel
			elseif props.item.tileType == Tile.Recommendation then
				return localization.suggestedLabel
			elseif props.item.presence and props.item.presence.userPresenceType == PresenceTypes.InGame then
				return props.item.presence.lastLocation
			elseif FFlagCoplayHistoryGameJoinCard and v8 then
				return localization.playedWithLabel
			end
			return nil
		end,
		{
			props.item,
			isFriendRequest,
			localization.friendRequestLabel,
			localization.suggestedLabel,
			if FFlagCoplayHistoryGameJoinCard then v8 else nil,
			if FFlagCoplayHistoryGameJoinCard then localization.playedWithLabel else nil,
		}
	)

	local contextualInfo
	if FFlagSocialCarouselBuildPresence and buildCard.isInBuild then
		contextualInfo = buildCard.contextualInfo
	end

	local state, setState = React.useState(nil)

	local ref2 = React.useRef(nil)

	local onActivated2 = React.useCallback(
		function()
			if FFlagShowRequestsInCarouselForAllUsers and callback then
				callback()
			else
				local fn5 = if FFlagEnableSplitPane then navigation.push else navigation.navigate
				fn5(AppPage.ProfilePlatform, {
					detail = props.item.id,
					extraProps = { source = enums.Sources.HomePageFriendsCarousel },
				})
			end
			userPressed(result3, { absolutePosition = props.index })
		end,
		{
			props.item,
			props.index,
			if FFlagShowRequestsInCarouselForAllUsers then callback else nil,
			if FFlagShowRequestsInCarouselForAllUsers then nil else navigation.navigate,
			if FFlagShowRequestsInCarouselForAllUsers then nil else navigation.push,
			userPressed,
			result3,
		}
	)

	local buttons = React.useMemo(function()
		return {
			{
				onActivated = onActivated2,
				focusEventName = FocusNavigationEventNameEnum.ViewProfile,
			},
			{ onActivated = function() end },
		}
	end, { onActivated2 })

	local onCardGuiObjectChanged = React.useCallback(function(current)
		ref2.current = current
		if setState then
			setState(current)
		end
	end, { setState })

	React.useEffect(function()
		if socialCarouselContext.unifiedLogging then
			socialCarouselContext.unifiedLogging.tagTileForImpressions(ref, props.index)
		end
	end, { props.index })

	React.useEffect(function()
		socialCarouselContext.onSuccessfulRender(Constants.ANALYTICS.UI_LOADING_EVENTS.CAROUSEL_FRIEND)
		if FFlagSocialCarouselEnableUserSeenEvents and not FFlagShowRequestsInCarouselForAllUsers then
			userSeen(props.item, { absolutePosition = props.index })
		end
	end, {})

	local ref3 = React.useRef(nil)
	React.useEffect(
		function()
			if
				FFlagShowRequestsInCarouselForAllUsers
				and FFlagSocialCarouselEnableUserSeenEvents
				and (not isFriendRequest or result2)
				and ref3.current ~= props.item.id
			then
				ref3.current = props.item.id
				userSeen(result3, { absolutePosition = props.index })
			end
		end,
		{
			result3,
			isFriendRequest,
			result2,
			userSeen,
			props.item.id,
			props.index,
		}
	)

	if FFlagShowRequestsInCarouselForAllUsers then
		React.useEffect(
			function()
				if props.onTileContentChanged then
					props.onTileContentChanged(props.item.id, props.index, result3)
				end
			end,
			{
				props.item.id,
				props.index,
				result3,
				props.onTileContentChanged,
			}
		)
	else
		React.useEffect(function()
			if props.onTileContentChanged then
				props.onTileContentChanged(props.item.id, props.index)
			end
		end, { props.item.id, props.index })
	end

	local id = props.item.id
	local onClose = React.useCallback(function()
		if setOpenGameJoinCardUserId then
			setOpenGameJoinCardUserId(function(id2: string?): string?
				if id2 == id then
					return nil
				end
				return id2
			end)
		elseif fn4 then
			fn4(false)
		end
	end, { id, setOpenGameJoinCardUserId })

	local state2
	if FFlagConsoleOpenGameJoinCard and isConsole then
		state2 = nil
	elseif FFlagDesktopGameJoinCardGamepadSupport and not isConsole then
		state2 = nil
	else
		state2 = state
	end

	local isFocused = useGameJoinCardNavigation(state2, isConsole and not FFlagConsoleOpenGameJoinCard, ref)

	local itemPresence = props.item.presence
	local isInGame2 = itemPresence and itemPresence.userPresenceType == PresenceTypes.InGame

	local v11 = (v5 or isFocused) and (isInGame2 or FFlagCoplayHistoryGameJoinCard and v8) and subjectPresence ~= nil
	local v12 = isInGame2 and isConsole and v11
	local v13 = if FFlagCoplayHistoryGameJoinCard then v11 and isInGame2 else v11
	React.useEffect(function()
		if v13 then
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString2)
		end
	end, { v13 })

	local userTile = React.createElement(
		UserTile,
		Cryo.Dictionary.join(props, {
			item = if FFlagShowRequestsInCarouselForAllUsers then result else nil,
			itemSize = UDim2.fromScale(1, 1),
			onActivated = onActivated,
			name = if props.item.tileType == Tile.Recommendation then platformName else playerName,
			contextualText = contextualText,
			overlayIcon = if FFlagShowRequestsInCarouselForAllUsers and isFriendRequest
				then Foundation.Enums.IconName.PersonPlus
				else nil,

			contextualInfo = if FFlagSocialCarouselBuildPresence and contextualInfo then contextualInfo.text else nil,
			contextualInfoIcon =
				if FFlagSocialCarouselBuildPresence and contextualInfo then contextualInfo.icon else nil,

			tileRef = ref,
			titleIcon = if props.item.tileType == Tile.Recommendation then defineFastString else nil,

			isRobloxSubscriber = if FFlagSocialCarouselShowPlusBadge then isRobloxSubscriber else nil,
			showPlayIcon = if FFlagSocialCarouselInGamePlayIcon then isInGame else nil,
			onPlayIconActivated = if FFlagSocialCarouselInGamePlayIcon and isInGame then v10 else nil,

			onTextActivated = if FFlagSocialCarouselInGamePlayIcon and isInGame then v9 else nil,
		})
	)
	return React.createElement(View, {
		Size = props.itemSize,
		LayoutOrder = props.index,
		BackgroundTransparency = 1,
		ref = ref,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
	}, {
		UserTile = userTile,
		GameJoinCardPopover = if FFlagSocialCarouselBuildPresence and buildCard.isInBuild then nil
			elseif subjectPresence and itemPresence then React.createElement(DesktopGameJoinCardContainer, {
				layoutOrder = 1,
				playerName = playerName or "",
				platformName = platformName or "",
				platformProfileId = platformProfileId,
				universeId = if FFlagCoplayHistoryGameJoinCard and v11 and mostFrequentUniverseId ~= nil
					then mostFrequentUniverseId
					else tostring(itemPresence.universeId),
				experienceName = itemPresence.lastLocation,
				userId = props.item.id,
				presence = itemPresence,
				anchorRef = ref,
				isOpen = v11 == true,
				onClose = onClose,
				homepageCarouselAbsolutePosition = props.index,
				showGamepadJoinFocus = v12 == true,
				onCardGuiObjectChanged = onCardGuiObjectChanged,
				isFocused = isFocused,
				isConsole = isConsole,
				experienceUtilities = if FFlagSocialCarouselInGamePlayIcon then joinUserInExperience else nil,
				isCoplayInviteCard = if FFlagCoplayHistoryGameJoinCard then v11 == true and v8 == true else nil,
			})
			else nil,

		BuildJoinCardPopover = if FFlagSocialCarouselBuildPresence then buildCard.popover else nil,
		TileEventHandlers = React.createElement(UserTileEventHandlers, {
			tileRef = ref,
			buttons = if v then buttons else nil,
			onTileActivated = function() end,
		}),
		CardEventHandlers = if v and state
			then React.createElement(UserTileEventHandlers, {
				tileRef = ref2,
				buttons = buttons,
				onTileActivated = function() end,
			})
			else nil,
	})
end

return UserTileContainer