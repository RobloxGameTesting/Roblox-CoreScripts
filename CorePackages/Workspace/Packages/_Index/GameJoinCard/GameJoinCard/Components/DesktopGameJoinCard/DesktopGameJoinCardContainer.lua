local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent
local HttpService = game:GetService("HttpService")
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local GameDetail = require(parent.GameDetail)
local DataHydration = require(parent.DataHydration)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SocialCommon = require(parent.SocialCommon)
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames
local EnteredChatFromEntryPoint = SocialCommon.Actions.EnteredChatFromEntryPoint
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local SocialExperienceJoin = require(parent.SocialExperienceJoin)
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent
local gameDetailReferral = DiscoveryAnalytics.Events.gameDetailReferral
local PeopleListInHomePage = DiscoveryAnalytics.Constants.Context.PeopleListInHomePage
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local NotificationType = RobloxAppEnums.NotificationType

local RoactServiceTags = require(parent.RoactServiceTags)
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local AppSessionService = RoactServiceTags.AppSessionService
local AppGuiService = RoactServiceTags.AppGuiService
local SetGamePlaySession = require(parent.RobloxAppSessionization).SetGamePlaySession
local SessionType = require(parent.RobloxAppSessionization).SessionType
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local useDeviceType = RobloxAppHooks.useDeviceType
local ContentProvider = game:GetService("ContentProvider")
local DesktopGameJoinCard = require(script.Parent.DesktopGameJoinCard)
local GamepadJoinFocusBehavior = require(script.Parent.GamepadJoinFocusBehavior)
local OpenGameDetails = GameDetail.OpenGameDetails

local useNavigation = require(parent.Navigation).useNavigation
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local Hooks = require(parent.RoactUtils).Hooks
local dependencyArray = Hooks.dependencyArray
local useDispatch = Hooks.RoactRodux.useDispatch
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize

local useJoinUserInExperience = SocialExperienceJoin.useJoinUserInExperience
local usePreferredInput = Responsive.usePreferredInput
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local SharedFlags = require(parent.SharedFlags)
local FFlagDesktopGameJoinCardGamepadSupport = SharedFlags.FFlagDesktopGameJoinCardGamepadSupport
local FFlagConsoleOpenGameJoinCard = SharedFlags.FFlagConsoleOpenGameJoinCard
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane
local FFlagEnableOnScreenAPIIntegration = SharedFlags.FFlagEnableOnScreenAPIIntegration
local FFlagSocialCarouselInGamePlayIcon = SharedFlags.FFlagSocialCarouselInGamePlayIcon
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor
local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo
local FFlagJoinUserCTAsIxpEnabled = SharedFlags.FFlagJoinUserCTAsIxpEnabled
local FStringJoinUserCTAsIxpLayer = SharedFlags.FStringJoinUserCTAsIxpLayer
local FFlagCoplayHistoryGameJoinCard = SharedFlags.FFlagCoplayHistoryGameJoinCard
local FFlagGameJoinCardSourceAttribution = SharedFlags.FFlagGameJoinCardSourceAttribution

local ixpServiceWrapper =
	if FFlagJoinUserCTAsIxpEnabled then require(parent.IXPServiceWrapper).IXPServiceWrapper else nil

local FFlagGameJoinCardChatEntryPoint = require(GameJoinCard.Flags.FFlagGameJoinCardChatEntryPoint)

local useIsRouteOnScreen =
	if FFlagEnableOnScreenAPIIntegration then require(parent.RobloxAppNavigation).useIsRouteOnScreen else nil

local getPlatformFriendsService = require(GameJoinCard.Utils.getPlatformFriendsService)

local AnalyticsConstants = require(script.Parent.Parent.Parent.Analytics.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local GameJoinCardSurface = AnalyticsConstants.GameJoinCardSurface
local viewEDPsourceValues = AnalyticsConstants.viewEDPsourceValues
local viewProfileSourceValues = AnalyticsConstants.viewProfileSourceValues
local useGameJoinCardAnalytics = require(script.Parent.Parent.Parent.Analytics.useGameJoinCardAnalytics)
local useAgeCheckUpsellAnalytics = require(script.Parent.Parent.Parent.Analytics.useAgeCheckUpsellAnalytics)
local useAgeCheckCompletionLogger = useAgeCheckUpsellAnalytics.useAgeCheckCompletionLogger
local useAgeCheckPressLogger = useAgeCheckUpsellAnalytics.useAgeCheckPressLogger
local Actions = require(GameJoinCard.Components.Actions)
local containsAction = require(GameJoinCard.Components.Actions.containsAction)
local useJoinUserActions = require(GameJoinCard.Hooks.useJoinUserActions)

local useExperienceDetails =
	if FFlagCoplayHistoryGameJoinCard then require(GameJoinCard.Hooks.useExperienceDetails) else nil

local resolveGameJoinCardUniverse = require(GameJoinCard.Utils.resolveGameJoinCardUniverse)
local UniverseSource = require(GameJoinCard.Enums.UniverseSource)

local useLogActionsResolveTime = require(GameJoinCard.Telemetry.useLogActionsResolveTime)

local DataStatus = DataHydration.DataStatus

local function DesktopGameJoinCardContainer(props)
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local v = if FFlagEnableOnScreenAPIIntegration then useIsRouteOnScreen() else useNavigationFocus() ~= false

	local joinGameCardId, setJoinGameCardId = React.useState(nil)
	local layoutOrder = props.layoutOrder
	local playerName = props.playerName
	local platformName = props.platformName
	local presence = props.presence
	local universeId = tostring(presence.universeId)
	local source
	if FFlagCoplayHistoryGameJoinCard then
		local gameJoinCardUniverse = resolveGameJoinCardUniverse(
			props.isCoplayInviteCard,
			props.universeId,
			presence.userPresenceType,
			presence.universeId
		)
		universeId = gameJoinCardUniverse.universeId
		source = gameJoinCardUniverse.source
	end
	local experienceName = presence.lastLocation
	local isLoading
	local rootPlaceId = if FFlagCoplayHistoryGameJoinCard then presence.rootPlaceId else nil
	if FFlagCoplayHistoryGameJoinCard then
		local experienceDetails = useExperienceDetails(if source == UniverseSource.Coplay then universeId else nil)
		if source == UniverseSource.Coplay then
			experienceName = experienceDetails.name or ""
			isLoading = experienceDetails.isLoading
			rootPlaceId = experienceDetails.rootPlaceId
		end
	end
	local rbxThumb = React.useMemo(function()
		return getRbxThumb(ThumbnailType.GameIcon, universeId, ThumbnailSize.Small)
	end, { universeId })
	local state, setState = React.useState(Enum.AssetFetchStatus.None)
	React.useEffect(function()
		setState(ContentProvider:GetAssetFetchStatus(rbxThumb))
	end, { rbxThumb })
	React.useEffect(function()
		local connection = ContentProvider:GetAssetFetchStatusChangedSignal(rbxThumb)
			:Connect(setState)
		return function()
			connection:Disconnect()
		end
	end, { rbxThumb })

	local joinSource = if FFlagSocialPlayIarcRatingLogo then props.joinSource else nil

	local analyticProps = if FFlagSocialPlayIarcRatingLogo
		then React.useMemo(function()
			if joinSource == nil then
				return nil
			end
			return { context = joinSource.surface, subpage = joinSource.subpage }
		end, { joinSource })
		else nil

	local v2 = if FFlagSocialCarouselInGamePlayIcon and props.experienceUtilities
		then props.experienceUtilities
		else useJoinUserInExperience(props.userId, {
			isHomePageCarousel = not FFlagSocialPlayIarcRatingLogo or joinSource == nil,
			analyticProps = analyticProps,
			joinAttemptOrigin =
				if FFlagGameJoinCardSourceAttribution and joinSource ~= nil then joinSource.surface else nil,

			homepageCarouselAbsolutePosition = props.homepageCarouselAbsolutePosition,
			presence = props.presence,
			onAgeCheckCompletion = useAgeCheckCompletionLogger(universeId),
		})

	local onAgeCheckPressed = useAgeCheckPressLogger({
		userId = props.userId,
		universeId = universeId,
		absolutePosition = props.homepageCarouselAbsolutePosition,
		joinGameCardId = joinGameCardId,
		joinAgeCheckUpsellFlow = v2.joinAgeCheckUpsellFlow,
	})

	local joinUserActions
	local v3
	local localized
	if FFlagJoinabilityCTARefactor then
		local text = `{tostring(presence.userPresenceType)}:{tostring(presence.universeId)}:{tostring(presence.placeId)}:{tostring(presence.rootPlaceId)}:{tostring(v2.ageCheckRequired)}`

		joinUserActions, v3 = useJoinUserActions(props.userId, props.isOpen == true and v, text)
		localized = useLocalization(Actions.TextKeys)
	end

	useLogActionsResolveTime(
		if FFlagJoinabilityCTARefactor then v3 else nil,
		props.isOpen == true and v,
		GameJoinCardSurface.Desktop
	)

	local v4 = if FFlagJoinabilityCTARefactor
		then v3 == DataStatus.Ready and containsAction(
			joinUserActions,
			userCtaAction.UnlockExperience
		)
		else v2.ageCheckRequired == true

	local ref = React.useRef(false)
	React.useEffect(
		function()
			local current = props.isOpen == true and v

			if current and not ref.current then
				local joinGameCardId = HttpService:GenerateGUID(false)
				setJoinGameCardId(joinGameCardId)
				if FFlagJoinUserCTAsIxpEnabled then
					ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringJoinUserCTAsIxpLayer)
				end
				local universeId2 = if FFlagCoplayHistoryGameJoinCard then universeId else props.presence.universeId
				useGameJoinCardAnalytics.logGameJoinCardPageLoaded({
					friendId = props.userId,
					universeId =
						if universeId2 ~= nil and tostring(universeId2) ~= "" then tostring(universeId2) else nil,

					absolutePosition = props.homepageCarouselAbsolutePosition,
					joinGameCardId = joinGameCardId,
				})
			end
			ref.current = current
		end,
		dependencyArray(
			props.isOpen,
			v,
			props.userId,
			props.presence,
			props.homepageCarouselAbsolutePosition,
			if FFlagCoplayHistoryGameJoinCard then universeId else nil
		)
	)

	React.useEffect(function()
		if props.isOpen and not v then
			props.onClose()
		end
	end, dependencyArray(v, props))

	React.useEffect(function()
		if not props.isOpen or not v or not v4 then
			return
		end
		useGameJoinCardAnalytics.logJoinCardAgeCheckUpsellImpression({
			universeId = if universeId ~= "" then universeId else nil,
		})
	end, dependencyArray(props.isOpen, v, v4, universeId))

	local isLoading2 = universeId == ""
		or experienceName == nil
		or experienceName == ""
		or state == Enum.AssetFetchStatus.Loading
	if FFlagCoplayHistoryGameJoinCard and source == UniverseSource.Coplay then
		isLoading2 = universeId == "" or isLoading == true or state == Enum.AssetFetchStatus.Loading
	end

	local preferredInput = usePreferredInput()
	local deviceType = if FFlagDesktopGameJoinCardGamepadSupport then useDeviceType() else nil

	local flag = preferredInput == Responsive.Input.Directional
		and not (FFlagDesktopGameJoinCardGamepadSupport and deviceType == RobloxAppEnums.DeviceType.Desktop)
	local isConsole = if props.isConsole ~= nil then props.isConsole else flag

	local platformProfileId = props.platformProfileId
	local callback = React.useCallback(function()
		if getPlatformFriendsService == nil or platformProfileId == nil or platformProfileId == "" then
			return
		end
		getPlatformFriendsService:ShowProfile(platformProfileId)
	end, { platformProfileId })

	local appFocusRoot = useAppFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = false,
		isFocusable = props.isFocused == true and v,
	})

	local ref2 = React.useRef(nil)
	local flag2 = not (FFlagDesktopGameJoinCardGamepadSupport and not isConsole)
		and not (FFlagConsoleOpenGameJoinCard and isConsole)

	local focusRootRef = React.useCallback(function(current)
		ref2.current = current
		if appFocusRoot and flag2 then
			appFocusRoot(current)
		end
		if props.onCardGuiObjectChanged then
			props.onCardGuiObjectChanged(current)
		end
	end, { appFocusRoot, props.onCardGuiObjectChanged, flag2 })

	local eventIngest = useRoactService(AppEventIngestService)
	local roactService = useRoactService(AppSessionService)
	local guiService = useRoactService(AppGuiService)

	local appPolicy = useAppPolicy(function(p)
		return p.getCanUsePlatformChat()
	end)

	local v5
	local isNotReady = false
	if FFlagJoinabilityCTARefactor then
		isNotReady = v3 == DataStatus.NotReady
		local joinCardActions = {}
		if v3 == DataStatus.Ready and localized ~= nil then
			local joinCardActions2 = Actions.resolveJoinCardActions(joinUserActions, {
				localized = localized,
				userId = props.userId,
				telemetry = {
					universeId = if universeId ~= "" then universeId else nil,
					absolutePosition = props.homepageCarouselAbsolutePosition,
					joinGameCardId = joinGameCardId,
				},
				presence = {
					placeId = if presence.placeId ~= nil then tostring(presence.placeId) else nil,
					rootPlaceId = if presence.rootPlaceId ~= nil then tostring(presence.rootPlaceId) else nil,
				},
				experience = {
					isLoading = isLoading2,
					isInExperience = v2.isInExperience,
					joinExperience = v2.joinExperience,
					playExperience = v2.playExperience,
				},
				eventIngest = eventIngest,
				dispatch = dispatch,
				guiService = guiService,
				navigation = navigation,
				joinAgeCheckUpsellFlow = v2.joinAgeCheckUpsellFlow,
			})
			for _, joinCardAction in joinCardActions2 do
				if joinCardAction.id ~= userCtaAction.Chat or appPolicy then
					table.insert(joinCardActions, joinCardAction)
				end
			end
		end
		v5 = joinCardActions
	end

	local callback2 = React.useCallback(function()
		local userId = props.userId
		if userId == "" then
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
			friendId = userId,
			joinAttemptId = HttpService:GenerateGUID(false),
		})
	end, dependencyArray(props.userId, presence))

	local callback3 = React.useCallback(
		function()
			if universeId == "" then
				return
			end
			local rootPlaceId2 = if FFlagCoplayHistoryGameJoinCard then rootPlaceId else presence.rootPlaceId
			local pid
			if rootPlaceId2 ~= nil and tostring(rootPlaceId2) ~= "" then
				pid = tostring(rootPlaceId2)
			else
				pid = universeId
			end

			local homepageCarouselAbsolutePosition = props.homepageCarouselAbsolutePosition or 0
			if roactService then
				SetGamePlaySession(roactService, SessionType.StructuralIdentifier.GameDetailSource, false)
			end
			gameDetailReferral(eventIngest, "home", {
				ad = "no",
				friendId = props.userId,
				pg = "home",
				pid = pid,
				pos = homepageCarouselAbsolutePosition,
				rowOnPage = 1,
				sortPos = props.layoutOrder,
				tis = 1,
				universeId = universeId,
			})
			dispatch(OpenGameDetails(universeId, navigation))
		end,
		dependencyArray(
			dispatch,
			navigation,
			universeId,
			presence,
			props.homepageCarouselAbsolutePosition,
			props.layoutOrder,
			props.userId,
			if FFlagCoplayHistoryGameJoinCard then rootPlaceId else nil
		)
	)

	local onViewExperienceDetails = React.useCallback(
		function(p)
			if universeId == "" then
				return
			end
			if props.userId ~= "" then
				local v = {
					friendId = props.userId,
					universeId = if universeId ~= "" then universeId else nil,
					absolutePosition = props.homepageCarouselAbsolutePosition,
					joinGameCardId = joinGameCardId,
				}
				if p == viewEDPsourceValues.Thumbnail then
					useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
						GameJoinCardButtonAction.ViewExperienceDetailsFromThumbnail,
						v
					)
				elseif p == viewEDPsourceValues.Title then
					useGameJoinCardAnalytics.logGameJoinCardButtonEvent(
						GameJoinCardButtonAction.ViewExperienceDetailsFromTitle,
						v
					)
				end
			end
			callback3()
		end,
		dependencyArray(
			callback3,
			universeId,
			props.userId,
			props.homepageCarouselAbsolutePosition,
			joinGameCardId
		)
	)

	local callback4 = React.useCallback(
		function()
			if props.userId ~= "" then
				useGameJoinCardAnalytics.logGameJoinCardButtonEvent(GameJoinCardButtonAction.JoinGame, {
					friendId = props.userId,
					universeId = if universeId ~= "" then universeId else nil,
					absolutePosition = props.homepageCarouselAbsolutePosition,
					joinGameCardId = joinGameCardId,
				})
			end
			callback2()
			v2.joinExperience()
			props.onClose()
		end,
		dependencyArray(
			callback2,
			v2.joinExperience,
			props.userId,
			universeId,
			props.homepageCarouselAbsolutePosition,
			props.onClose,
			joinGameCardId
		)
	)

	local callback5 = React.useCallback(
		function(p)
			if props.userId ~= "" then
				local v = {
					friendId = props.userId,
					universeId = if universeId ~= "" then universeId else nil,
					absolutePosition = props.homepageCarouselAbsolutePosition,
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
			local fn = if FFlagEnableSplitPane then navigation.push else navigation.navigate
			fn(AppPage.ProfilePlatform, { detail = props.userId })
			props.onClose()
		end,
		dependencyArray(
			navigation,
			props.userId,
			universeId,
			props.homepageCarouselAbsolutePosition,
			props.onClose,
			joinGameCardId
		)
	)

	local callback6 = React.useCallback(
		function()
			if props.userId == "" then
				return
			end
			useGameJoinCardAnalytics.logGameJoinCardButtonEvent(GameJoinCardButtonAction.Chat, {
				friendId = props.userId,
				universeId = if universeId ~= "" then universeId else nil,
				absolutePosition = props.homepageCarouselAbsolutePosition,
				joinGameCardId = joinGameCardId,
			})
			if FFlagGameJoinCardChatEntryPoint then
				dispatch(EnteredChatFromEntryPoint(ChatEntryPointNames.GameJoinCard))
			end
			guiService:BroadcastNotification(props.userId, NotificationType.LAUNCH_CONVERSATION)
			props.onClose()
		end,
		dependencyArray(
			props.userId,
			universeId,
			props.homepageCarouselAbsolutePosition,
			guiService,
			props.onClose,
			joinGameCardId,
			dispatch
		)
	)

	local card = React.createElement(DesktopGameJoinCard, {
		layoutOrder = layoutOrder,
		playerName = playerName,
		experienceName = experienceName,
		universeId = if FFlagSocialPlayIarcRatingLogo then universeId else nil,
		gameIconUrl = rbxThumb,
		isLoading = isLoading2,
		onJoin = callback4,
		onViewExperienceDetails = onViewExperienceDetails,
		anchorRef = props.anchorRef,
		isOpen = props.isOpen and v,
		onClose = props.onClose,
		isConsole = isConsole,
		consolePlatformLabel = platformName,
		focusRootRef = focusRootRef,
		ageCheckRequired = v2.ageCheckRequired,
		onAgeCheckPressed = onAgeCheckPressed,
		onPlatformProfilePressed = if isConsole then callback else nil,
		onChat = if not isConsole and appPolicy then callback6 else nil,
		onViewProfile = if not isConsole then callback5 else nil,
		actions = if FFlagJoinabilityCTARefactor then v5 else {},
		areActionsLoading = if FFlagJoinabilityCTARefactor then isNotReady else nil,
		isCoplayInviteCard = if FFlagCoplayHistoryGameJoinCard then source == UniverseSource.Coplay else nil,
	})

	if props.showGamepadJoinFocus then
		return React.createElement(React.Fragment, nil, {
			GamepadJoinFocus = React.createElement(GamepadJoinFocusBehavior, {
				tileRef = props.anchorRef,
				cardRef = ref2,
				joinExperience = callback4,
			}),
			Card = card,
		})
	end

	return card
end

return DesktopGameJoinCardContainer