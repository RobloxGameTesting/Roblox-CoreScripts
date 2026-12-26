local Package = script.Parent.Parent.Parent.Parent
local HttpService = game:GetService("HttpService")

local React = require(Package.React)

local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local FFlagMobileGameJoinCardEDPFromTitle = require(GameJoinCard.Flags.FFlagMobileGameJoinCardEDPFromTitle)
local FFlagMobileGameJoinCardEDPFromThumbnail = require(GameJoinCard.Flags.FFlagMobileGameJoinCardEDPFromThumbnail)
local FFlagGameJoinCardChatEntryPoint = require(GameJoinCard.Flags.FFlagGameJoinCardChatEntryPoint)
local FFlagMobileGameJoinCardVideo = require(Package.SharedFlags).FFlagMobileGameJoinCardVideo
local useJoinCardBannerVideoId = require(GameJoinCard.Hooks.useJoinCardBannerVideoId)

local AnalyticsConstants = require(script.Parent.Parent.Parent.Analytics.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local GameJoinCardSurface = AnalyticsConstants.GameJoinCardSurface
local viewEDPsourceValues = AnalyticsConstants.viewEDPsourceValues
local viewProfileSourceValues = AnalyticsConstants.viewProfileSourceValues
local useGameJoinCardAnalytics = require(script.Parent.Parent.Parent.Analytics.useGameJoinCardAnalytics)
local useAgeCheckUpsellAnalytics = require(script.Parent.Parent.Parent.Analytics.useAgeCheckUpsellAnalytics)
local useAgeCheckCompletionLogger = useAgeCheckUpsellAnalytics.useAgeCheckCompletionLogger
local useAgeCheckPressLogger = useAgeCheckUpsellAnalytics.useAgeCheckPressLogger
local GameJoinCardTelemetry = require(script.Parent.Parent.Parent.Telemetry.GameJoinCardTelemetry)
local FFlagMobileGameJoinCardThumbnail = require(script.Parent.Parent.Parent.Flags.FFlagMobileGameJoinCardThumbnail)
local Foundation = require(Package.Foundation)
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local RobloxAppEnums = require(Package.RobloxAppEnums)
local RoactUtils = require(Package.RoactUtils)
local SocialExperienceJoin = require(Package.SocialExperienceJoin)
local useNavigation = require(Package.Navigation).useNavigation
local useNavigationFocus = require(Package.Navigation).useNavigationFocus
local usePlayerName = require(GameJoinCard.Hooks.usePlayerName)

local UserProfiles = require(Package.UserProfiles)
local SocialCommon = require(Package.SocialCommon)
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames
local PresenceTypes = SocialCommon.Enums.PresenceTypes
local EnteredChatFromEntryPoint = SocialCommon.Actions.EnteredChatFromEntryPoint
local VideoUtils = require(Package.VideoUtils)

local SharedFlags = require(Package.SharedFlags)

local FFlagSocialCarouselUseProfileStore = SharedFlags.FFlagSocialCarouselUseProfileStore
local FFlagUserProfilePlatformProfile = SharedFlags.FFlagUserProfilePlatformProfile
local FFlagSocialCarouselBuildPresence = SharedFlags.FFlagSocialCarouselBuildPresence
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane
local FFlagGameJoinCardSourceAttribution = SharedFlags.FFlagGameJoinCardSourceAttribution
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor
local FFlagJoinUserCTAsIxpEnabled = SharedFlags.FFlagJoinUserCTAsIxpEnabled
local FStringJoinUserCTAsIxpLayer = SharedFlags.FStringJoinUserCTAsIxpLayer
local FFlagMobileGameJoinCardGamepadSupport = SharedFlags.FFlagMobileGameJoinCardGamepadSupport
local FFlagCoplayHistoryGameJoinCard = SharedFlags.FFlagCoplayHistoryGameJoinCard
local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo

local ixpServiceWrapper =
	if FFlagJoinUserCTAsIxpEnabled then require(Package.IXPServiceWrapper).IXPServiceWrapper else nil

local DataHydration = require(Package.DataHydration)
local userCtaAction = require(Package.UserCtaCommon).Enums.UserCtaAction
local useLocalization = require(Package.Localization).Hooks.useLocalization
local Signals = require(Package.Signals)
local SignalsReact = require(Package.SignalsReact)

local userProfileStore = if FFlagSocialCarouselUseProfileStore then UserProfiles.Stores.UserProfileStore.get() else nil

local GameDetail = require(Package.GameDetail)
local useExperienceBannerImage = GameDetail.useExperienceBannerImage
local OpenGameDetails = GameDetail.OpenGameDetails
local DiscoveryAnalytics = require(Package.DiscoveryAnalytics)
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent
local gameDetailReferral = DiscoveryAnalytics.Events.gameDetailReferral
local PeopleListInHomePage = DiscoveryAnalytics.Constants.Context.PeopleListInHomePage
local RoactServiceTags = require(Package.RoactServiceTags)
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local AppGuiService = RoactServiceTags.AppGuiService
local AppSessionService = RoactServiceTags.AppSessionService
local useRoactService = require(Package.RobloxAppHooks).useRoactService
local RobloxAppSessionization = require(Package.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType

local useAppPolicy = require(Package.UniversalAppPolicy).useAppPolicy

local AppPage = RobloxAppEnums.AppPage
local NotificationType = RobloxAppEnums.NotificationType

local dependencyArray = RoactUtils.Hooks.dependencyArray
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useJoinUserInExperience = SocialExperienceJoin.useJoinUserInExperience

local MobileGameJoinCard = require(script.Parent.MobileGameJoinCard)

local FFlagMobileGameJoinCardServerChatWithName = require(GameJoinCard.Flags.FFlagMobileGameJoinCardServerChatWithName)
local Actions = require(GameJoinCard.Components.Actions)
local containsAction = require(GameJoinCard.Components.Actions.containsAction)
local useJoinUserActions = require(GameJoinCard.Hooks.useJoinUserActions)

local useExperienceDetails =
	if FFlagCoplayHistoryGameJoinCard then require(GameJoinCard.Hooks.useExperienceDetails) else nil

local resolveGameJoinCardUniverse = require(GameJoinCard.Utils.resolveGameJoinCardUniverse)
local UniverseSource = require(GameJoinCard.Enums.UniverseSource)

local useLogActionsResolveTime = require(GameJoinCard.Telemetry.useLogActionsResolveTime)

local DataStatus = DataHydration.DataStatus

local presenceStore = DataHydration.Presence.PresenceStore.get()

local FFlagProfileCTAHydratePresenceFromMetadata = require(Package.DataHydration.FFlagProfileCTAHydratePresenceFromMetadata)

local v = {
	universeId = "",
	lastLocation = "",
	userPresenceType = "",
	placeId = "",
	rootPlaceId = "",
	gameId = "",
}

local v2 = { skipFetch = true }
local function MobileGameJoinCardContainer()
	local dispatch = if FFlagMobileGameJoinCardEDPFromTitle or FFlagMobileGameJoinCardEDPFromThumbnail or FFlagGameJoinCardChatEntryPoint or FFlagJoinabilityCTARefactor
		then useDispatch()
		else nil

	local navigation = useNavigation()

	local isNavigationFocused = if FFlagMobileGameJoinCardGamepadSupport then useNavigationFocus() else nil
	local param = navigation.getParam("userId") or ""
	local param2 = if FFlagSocialPlayIarcRatingLogo then navigation.getParam("presence") else nil
	local param3 = navigation.getParam("homepageCarouselAbsolutePosition")

	local param4 = if FFlagGameJoinCardSourceAttribution or FFlagSocialPlayIarcRatingLogo
		then navigation.getParam("joinSource")
		else nil

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local joinGameCardId = React.useMemo(function()
		return HttpService:GenerateGUID(false)
	end, {})
	local eventIngest = useRoactService(AppEventIngestService)
	local guiService = useRoactService(AppGuiService)

	local roactService = if FFlagMobileGameJoinCardEDPFromTitle or FFlagMobileGameJoinCardEDPFromThumbnail
		then useRoactService(AppSessionService)
		else nil

	local canUsePlatformChat = useAppPolicy(function(p)
		return p.getCanUsePlatformChat()
	end)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return presenceStore.GetPresenceByUserId(
				param,
				if FFlagJoinabilityCTARefactor and FFlagProfileCTAHydratePresenceFromMetadata then v2 else nil
			).data(p)
		end)
	end, { param })

	local presence = SignalsReact.useSignalState(computed)

	if FFlagSocialPlayIarcRatingLogo then
		presence = presence or param2
	end

	local v3 = {
		universeId = "",
		experienceName = "",
		userPresenceType = nil,
	}
	if
		FFlagCoplayHistoryGameJoinCard
		and presence
		and tostring(presence.universeId) ~= ""
		and presence.userPresenceType == PresenceTypes.InGame
	then
		v3 = {
			universeId = tostring(presence.universeId),
			experienceName = presence.lastLocation,
			userPresenceType = presence.userPresenceType,
		}
	end

	local state, setState = React.useState(v3)

	React.useEffect(function()
		if
			not presence
			or tostring(presence.universeId) == ""
			or FFlagCoplayHistoryGameJoinCard and presence.userPresenceType ~= PresenceTypes.InGame
		then
			return
		end
		setState({
			universeId = tostring(presence.universeId),
			experienceName = presence.lastLocation,
			userPresenceType = if FFlagCoplayHistoryGameJoinCard then presence.userPresenceType else nil,
		})
	end, { presence })

	local universeId = state.universeId
	local source
	if FFlagCoplayHistoryGameJoinCard then
		local gameJoinCardUniverse = resolveGameJoinCardUniverse(
			navigation.getParam("isCoplayInviteCard"),
			navigation.getParam("universeId"),
			state.userPresenceType,
			state.universeId
		)
		universeId = gameJoinCardUniverse.universeId
		source = gameJoinCardUniverse.source
	end
	local name = state.experienceName

	React.useEffect(function()
		if param == "" then
			return
		end

		local universeId2
		if FFlagCoplayHistoryGameJoinCard then
			universeId2 = if universeId ~= "" then universeId else nil
		elseif presence and presence.universeId ~= nil and tostring(presence.universeId) ~= "" then
			universeId2 = tostring(presence.universeId)
		end

		if FFlagJoinUserCTAsIxpEnabled then
			ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringJoinUserCTAsIxpLayer)
		end
		useGameJoinCardAnalytics.logGameJoinCardPageLoaded({
			friendId = param,
			universeId = universeId2,
			absolutePosition = param3,
			joinGameCardId = joinGameCardId,
		})
	end, {})

	local v4

	if FFlagSocialCarouselBuildPresence then
		v4 = usePlayerName(param)
	elseif FFlagSocialCarouselUseProfileStore then
		local namesByUserIds = React.useMemo(function()
			return userProfileStore.fetchNamesByUserIds({ param })
		end, { param })

		local computed2 = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v and v.names then v.names.getCombinedName(p) else nil
			end)
		end, { namesByUserIds })

		v4 = SignalsReact.useSignalState(computed2) or ""
	else
		local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = { param },
			query = if FFlagUserProfilePlatformProfile
				then UserProfiles.Queries.userProfilesCombinedNameByUserIds
				else UserProfiles.Queries.userProfilesCombinedAndPlatformByUserIds,
		})

		v4 = React.useMemo(function()
			if not userProfilesFetch.data then
				return ""
			end
			return UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, param) or ""
		end, { userProfilesFetch.data, param })
	end

	local rootPlaceId
	if presence and presence.rootPlaceId ~= nil then
		rootPlaceId = tostring(presence.rootPlaceId)
	end

	local experienceDetails
	if FFlagCoplayHistoryGameJoinCard then
		experienceDetails = useExperienceDetails(
			if source == UniverseSource.Coplay then universeId else nil,
			FFlagMobileGameJoinCardVideo and navigation.getParam("isBannerVideoEnabled") == true
		)
		if source == UniverseSource.Coplay then
			name = experienceDetails.name or ""
			rootPlaceId = experienceDetails.rootPlaceId
		end
	end
	local experienceBannerImage = useExperienceBannerImage(universeId, rootPlaceId)

	local rbxThumb
	if FFlagMobileGameJoinCardThumbnail and universeId ~= "" then
		rbxThumb = getRbxThumb(ThumbnailType.GameIcon, universeId, ThumbnailSize.Medium)
	end

	React.useEffect(
		function()
			if universeId == "" then
				return
			end
			if FFlagCoplayHistoryGameJoinCard and experienceDetails and experienceDetails.isLoading then
				return
			end
			GameJoinCardTelemetry.logBannerLoadResult(experienceBannerImage.status)
		end,
		{
			experienceBannerImage.status,
			universeId,
			if FFlagCoplayHistoryGameJoinCard and experienceDetails then experienceDetails.isLoading else nil,
		}
	)

	local onBeforeJoin = React.useCallback(function()
		if not FFlagJoinabilityCTARefactor then
			navigation.goBack()
		end
	end, { navigation })

	local onAgeCheckCompletion = useAgeCheckCompletionLogger(universeId)

	local analyticProps = if FFlagGameJoinCardSourceAttribution or FFlagSocialPlayIarcRatingLogo
		then React.useMemo(function()
			if param4 == nil then
				return nil
			end
			return { context = param4.surface, subpage = param4.subpage }
		end, { param4 })
		else nil

	local joinUserInExperience = useJoinUserInExperience(param, {
		isHomePageCarousel = not FFlagGameJoinCardSourceAttribution and not FFlagSocialPlayIarcRatingLogo
			or param4 == nil,

		analyticProps = analyticProps,
		joinAttemptOrigin = if FFlagGameJoinCardSourceAttribution and param4 ~= nil then param4.surface else nil,

		presence = presence or v,
		onBeforeJoin = onBeforeJoin,
		onAgeCheckCompletion = onAgeCheckCompletion,
	})

	local bannerVideoId
	if FFlagMobileGameJoinCardVideo then
		bannerVideoId = useJoinCardBannerVideoId(
			universeId,
			if FFlagCoplayHistoryGameJoinCard and experienceDetails and source == UniverseSource.Coplay then experienceDetails.playabilityStatus else joinUserInExperience.cachedPlayabilityStatus,
			navigation.getParam("isBannerVideoEnabled") == true
		)
	end

	local param5 = if FFlagMobileGameJoinCardVideo then navigation.getParam("videoPlaybackContext") else nil

	local joinUserActions
	local v5
	local localized
	if FFlagJoinabilityCTARefactor then
		local text = `{tostring(presence and presence.userPresenceType)}:{tostring(presence and presence.universeId)}:{tostring(presence and presence.placeId)}:{tostring(presence and presence.rootPlaceId)}:{tostring(joinUserInExperience.ageCheckRequired)}`
		joinUserActions, v5 = useJoinUserActions(param, true, text)
		local localization = useLocalization(Actions.TextKeys)
		if FFlagMobileGameJoinCardServerChatWithName then
			localization.chatWithName = useLocalization({
				chatWithName = {
					"Feature.Home.PeopleList.ChatWith",
					username = v4,
				},
			}).chatWithName
		end
		localized = localization
	end

	useLogActionsResolveTime(
		if FFlagJoinabilityCTARefactor then v5 else nil,
		true,
		GameJoinCardSurface.Mobile
	)

	local onAgeCheckPressed = useAgeCheckPressLogger({
		userId = param,
		universeId = universeId,
		absolutePosition = param3,
		joinGameCardId = joinGameCardId,
		joinAgeCheckUpsellFlow = joinUserInExperience.joinAgeCheckUpsellFlow,
	})

	local v6 = if FFlagJoinabilityCTARefactor
		then v5 == DataStatus.Ready and containsAction(
			joinUserActions,
			userCtaAction.UnlockExperience
		)
		else joinUserInExperience.ageCheckRequired == true

	React.useEffect(function()
		if not v6 or universeId == "" then
			return
		end
		useGameJoinCardAnalytics.logJoinCardAgeCheckUpsellImpression({ universeId = universeId })
	end, { v6, universeId })

	local callback = React.useCallback(function()
		if param ~= "" then
			useGameJoinCardAnalytics.logGameJoinCardButtonEvent(GameJoinCardButtonAction.JoinGame, {
				friendId = param,
				universeId = if universeId ~= "" then universeId else nil,
				absolutePosition = param3,
				joinGameCardId = joinGameCardId,
			})
		end
		if param == "" or not presence then
			return
		end
		local placeId
		if presence.placeId ~= nil and tostring(presence.placeId) ~= "" then
			placeId = tostring(presence.placeId)
		else
			placeId = ""
		end

		local rootPlaceId = tonumber(presence.rootPlaceId)
		if placeId == "" or rootPlaceId == nil then
			return
		end
		gamePlayIntent(eventIngest, PeopleListInHomePage, {
			placeId = placeId,
			rootPlaceId = rootPlaceId,
			friendId = param,
			joinAttemptId = HttpService:GenerateGUID(false),
		})
	end, dependencyArray(param, universeId, param3, presence))

	local callback2 = React.useCallback(function()
		local fn = if FFlagEnableSplitPane then navigation.push else navigation.navigate
		fn(AppPage.ProfilePlatform, { detail = param })
	end, { navigation, param })

	local onViewProfile = React.useCallback(function(p)
		if param ~= "" then
			local v = {
				friendId = param,
				universeId = if universeId ~= "" then universeId else nil,
				absolutePosition = param3,
				joinGameCardId = joinGameCardId,
			}
			if p == viewProfileSourceValues.UserTile then
				useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
					GameJoinCardButtonAction.OpenProfileFromUserTile,
					v
				)
			elseif p == viewProfileSourceValues.ViewProfileButton then
				useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
					GameJoinCardButtonAction.OpenProfileFromViewProfile,
					v
				)
			end
		end
		callback2()
	end, dependencyArray(callback2, param, universeId, param3))

	local fn = if FFlagMobileGameJoinCardEDPFromTitle or FFlagMobileGameJoinCardEDPFromThumbnail
		then React.useCallback(
			function()
				local rootPlaceId2
				if FFlagCoplayHistoryGameJoinCard then
					rootPlaceId2 = rootPlaceId
				else
					rootPlaceId2 = presence and presence.rootPlaceId
				end
				local pid
				if rootPlaceId2 ~= nil and tostring(rootPlaceId2) ~= "" then
					pid = tostring(rootPlaceId2)
				else
					pid = universeId
				end

				local param6 = param3 or 0
				if roactService then
					SetGamePlaySession(roactService, SessionType.StructuralIdentifier.GameDetailSource, false)
				end
				gameDetailReferral(eventIngest, "home", {
					ad = "no",
					friendId = param,
					pg = "home",
					pid = pid,
					pos = param6,
					rowOnPage = 1,
					sortPos = param6,
					tis = 1,
					universeId = universeId,
				})
				dispatch(OpenGameDetails(universeId, navigation))
			end,
			{
				dispatch,
				navigation,
				universeId,
				presence,
				param3,
				param,
				eventIngest,
				roactService,
				if FFlagCoplayHistoryGameJoinCard then rootPlaceId else nil,
			}
		)
		else nil

	local onViewExperienceDetails = if FFlagMobileGameJoinCardEDPFromTitle or FFlagMobileGameJoinCardEDPFromThumbnail
		then React.useCallback(
			function(p)
				if param ~= "" then
					local v = {
						friendId = param,
						universeId = if universeId ~= "" then universeId else nil,
						absolutePosition = param3,
						joinGameCardId = joinGameCardId,
					}
					local v7
					if p == viewEDPsourceValues.Thumbnail then
						v7 = GameJoinCardButtonAction.ViewExperienceDetailsFromThumbnail
					elseif p == viewEDPsourceValues.Title then
						v7 = GameJoinCardButtonAction.ViewExperienceDetailsFromTitle
					end

					if v7 then
						useGameJoinCardAnalytics.logGameJoinCardButtonEvent(v7, v)
					end
				end
				if universeId ~= "" then
					fn()
				end
			end,
			{ fn, universeId, param, param3, joinGameCardId }
		)
		else nil

	local onJoin = React.useCallback(function()
		callback()
		joinUserInExperience.joinExperience()
	end, dependencyArray(callback, joinUserInExperience))

	local onChat = React.useCallback(function()
		if param == "" then
			return
		end
		useGameJoinCardAnalytics.logGameJoinCardButtonEvent(GameJoinCardButtonAction.Chat, {
			friendId = param,
			universeId = if universeId ~= "" then universeId else nil,
			absolutePosition = param3,
			joinGameCardId = joinGameCardId,
		})
		if FFlagGameJoinCardChatEntryPoint then
			dispatch(EnteredChatFromEntryPoint(ChatEntryPointNames.GameJoinCard))
		end
		guiService:BroadcastNotification(param, NotificationType.LAUNCH_CONVERSATION)
	end, dependencyArray(param, universeId, param3, navigation, guiService, dispatch))

	local v7
	local isNotReady = false
	if FFlagJoinabilityCTARefactor then
		isNotReady = v5 == DataStatus.NotReady
		local joinCardActions = {}
		if v5 == DataStatus.Ready and localized ~= nil then
			local joinCardActions2 = Actions.resolveJoinCardActions(joinUserActions, {
				localized = localized,
				userId = param,
				telemetry = {
					universeId = if universeId ~= "" then universeId else nil,
					absolutePosition = param3,
					joinGameCardId = joinGameCardId,
				},
				presence = {
					placeId = if presence and presence.placeId ~= nil then tostring(presence.placeId) else nil,
					rootPlaceId = if FFlagCoplayHistoryGameJoinCard
						then (if presence and presence.rootPlaceId ~= nil then tostring(presence.rootPlaceId) else nil)
						else rootPlaceId,
				},

				experience = {
					isLoading = joinUserInExperience.isLoading,
					isInExperience = joinUserInExperience.isInExperience,
					joinExperience = joinUserInExperience.joinExperience,
					playExperience = joinUserInExperience.playExperience,
				},
				eventIngest = eventIngest,
				dispatch = dispatch,
				guiService = guiService,
				navigation = navigation,
				joinAgeCheckUpsellFlow = joinUserInExperience.joinAgeCheckUpsellFlow,
			})
			for _, joinCardAction in joinCardActions2 do
				if joinCardAction.id == userCtaAction.Chat and not canUsePlatformChat then
					continue
				end
				if joinCardAction.id == userCtaAction.ViewProfile or joinCardAction.id == userCtaAction.Chat then
					joinCardAction.keepOpenOnActivate = true
				end
				table.insert(joinCardActions, joinCardAction)
			end
		end

		v7 = joinCardActions
	end

	return React.createElement(MobileGameJoinCard, {
		isNavigationFocused = isNavigationFocused,
		onClose = onClose,
		onJoin = onJoin,
		onViewProfile = onViewProfile,
		onViewExperienceDetails = onViewExperienceDetails,
		onChat = onChat,
		canUsePlatformChat = canUsePlatformChat,
		userId = param,
		universeId = universeId,
		homepageCarouselAbsolutePosition = param3,
		playerName = v4,
		experienceName = name,
		bannerImageUrl = experienceBannerImage.url,
		thumbnailImageUrl = rbxThumb,
		bannerVideoId = bannerVideoId,
		bannerVideoPlaybackContext = param5,
		isLoading = joinUserInExperience.isLoading,
		isInExperience = joinUserInExperience.isInExperience,
		ageCheckRequired = joinUserInExperience.ageCheckRequired,
		onAgeCheckPressed = onAgeCheckPressed,
		wasPlayabilityCached = joinUserInExperience.playabilityFromCache,
		actions = if FFlagJoinabilityCTARefactor then v7 else {},
		areActionsLoading = if FFlagJoinabilityCTARefactor then isNotReady else nil,
		isCoplayInviteCard = if FFlagCoplayHistoryGameJoinCard then source == UniverseSource.Coplay else nil,
	})
end

return MobileGameJoinCardContainer