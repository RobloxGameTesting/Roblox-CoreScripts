local HttpService = game:GetService("HttpService")
local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)
local Url = require(parent.Http).Url
local RoactUtils = require(parent.RoactUtils)
local RoactRodux = RoactUtils.Hooks.RoactRodux
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ToastRodux = require(parent.ToastRodux)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Navigation = require(parent.Navigation)
local getCurrentRouteState = Navigation.getCurrentRouteState
local ExperienceService = require(parent.ExperienceService)
local experienceService = ExperienceService.ExperienceService
local AppSessionService = require(parent.RoactServiceTags).AppSessionService
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local Dash = require(parent.Dash)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType

local Logger = require(parent.Loggers).Logger
local result = Logger:new(script.Name)

local SharedFlags = require(parent.SharedFlags)
local getFFlagAppChatPCMFixBlocking = SharedFlags.getFFlagAppChatPCMFixBlocking
local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local config = require(parent.FriendsRodux).config({ keyPath = "PlayerContextualMenu.Friends" })

local recommendationContextType = config.Enums.RecommendationContextType

local SocialCommon = require(parent.SocialCommon)
local useRecommendationContextualInfoDisplay = SocialCommon.Hooks.useRecommendationContextualInfoDisplay

local useGetFullRatingIcon = if FFlagSocialPlayIarcRatingLogo and FFlagExperienceGuidelinesRatingDisplayStore
	then SocialCommon.Hooks.useGetFullRatingIcon
	else nil

local Types = require(script.Parent.Types)
local getPresenceIcon = require(script.Parent.getPresenceIcon)
local getPresenceText = require(script.Parent.getPresenceText)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens

local Analytics = require(PlayerContextualMenu.Analytics)
local setupFireEvent = Analytics.setupFireEvent
local EventNames = Analytics.EventNames
local AnalyticsService = Analytics.AnalyticsService

local Blocking = require(PlayerContextualMenu.Http.Blocking)
local PlayerContextualMenuComponent = require(PlayerContextualMenu.Components.PlayerContextualMenuComponent)
local useHttpRequest = require(script.Parent.HttpRequest.useHttpRequest)
local Enums = require(parent.FriendsNetworking).Enums

local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

local FFlagUserProfileConsoleUseNewReportFlow = require(PlayerContextualMenu.Flags.FFlagUserProfileConsoleUseNewReportFlow)
local closeCentralOverlay
local AbuseVector
local OpenDynamicAbuseReport
if FFlagUserProfileConsoleUseNewReportFlow then
	closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
	AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
	OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)
end

local defineFastString = game:DefineFastString(
	"PlayerContextualMenuVendorImagePath",
	"rbxasset://textures/ui/Shell/Icons/PlatformLogo.png"
)

local FFlagUserBlockingApiPlayerContextMenuEnabled = require(PlayerContextualMenu.Flags.FFlagUserBlockingApiPlayerContextMenuEnabled)
local FFlagSkipBlockModal = require(parent.SharedFlags).FFlagSkipBlockModal

local PlatformFriendsService = if game:GetEngineFeature("PlatformFriendsService") and game:GetEngineFeature("PlatformFriendsProfile")
	then game:GetService("PlatformFriendsService")
	else nil

local function NO_OPT_CALLBACK() end

local function launchGameWithAnalytics(callback, pageName: string, subjectUserId: string, subjectPresence, roactService)
	SetGamePlaySession(roactService, SessionType.StructuralIdentifier.GamePlayFromFriendsList, true)

	callback(EventNames.JoinExperience, { profileUserId = subjectUserId })

	local joinAttemptId = HttpService:GenerateGUID(false)

	DiscoveryAnalytics.Events.gamePlayIntent(
		AnalyticsService.EventStream,
		DiscoveryAnalytics.Constants.Context.PlayerContextualMenu,
		{
			friendId = subjectUserId,
			pageName = pageName,
			placeId = if subjectPresence then subjectPresence.locationPlaceId else nil,
			rootPlaceId = if subjectPresence then subjectPresence.locationRootPlaceId else nil,
			joinAttemptId = joinAttemptId,
		}
	)

	experienceService:LaunchExperience({
		userId = subjectUserId,
		joinAttemptId = joinAttemptId,
	}, "PlayerContextualMenu")
end

local v = {
	enableExperienceCTAs = true,
	width = UDim.new(0, 400),
}

local options = {
	AcceptConnection = "Feature.Friends.Action.AcceptFriend",
	AddConnection = "Feature.Profile.Label.AddFriend",
	IgnoreConnectionRequest = "Feature.AddFriends.Action.IgnoreFriendRequest",
	RemoveConnection = "Feature.Friends.Action.Unfriend",
	Block = "Feature.Friends.Action.Block",
	Unblock = "Feature.Friends.Action.Unblock",
	Chat = "CommonUI.Features.Label.Chat",
	Join = "Feature.Chat.Drawer.Join",
	PendingRequest = "Feature.Friends.Action.PendingRequest",
	Report = "Feature.Catalog.Action.Report",
	ViewDetails = "Feature.Profile.Label.ViewDetails",
	ViewPlatformProfile = "Feature.Friends.Action.ViewPlatformProfile",
	ConnectionAdded = "Feature.Friends.Action.FriendAdded",
	ConnectionRequestSent = "Feature.Friends.Action.FriendRequestSent",
	ConnectionRemoved = "Feature.Friends.Action.FriendRemoved",
	FriendRequestIgnored = "Feature.AddFriends.Action.RequestIgnored",
	SomethingIsWrong = "Feature.Toast.NetworkingError.SomethingIsWrong",
	UserBlocked = "Feature.Profile.Action.UserBlocked",
}

local function PlayerContextualMenuContainer(player)
	local union = Cryo.Dictionary.union(v, player)
	local dispatch = RoactRodux.useDispatch()
	local localUserId = RobloxAppHooks.useLocalUserId()
	local navigation = Navigation.useNavigation()
	local roactService = RobloxAppHooks.useRoactService(AppSessionService)
	local deviceType = if FFlagSocialPlayIarcRatingLogo then RobloxAppHooks.useDeviceType() else nil

	local localization = useLocalization(options)

	local currentToastMessage = {
		toastMessage = localization.SomethingIsWrong,
		isLocalized = true,
		toastType = ToastRodux.Enums.ToastType.NetworkingError,
	}

	local fn = React.useMemo(function()
		return setupFireEvent({
			analytics = AnalyticsService,
			infoForAllEvents = { uid = localUserId },
		})
	end, { localUserId })

	local httpRequest = useHttpRequest()
	local state, setState = React.useState({
		status = "NotStarted",
		isPlayable = false,
	})

	React.useEffect(function()
		if union.subjectPresence and union.subjectPresence.locationUniverseId then
			setState({
				status = "Fetching",
				isPlayable = false,
			})
			httpRequest(
				Url.GAME_URL .. "v1/games/multiget-playability-status?universeIds="
					.. union.subjectPresence.locationUniverseId,
				"GET"
			)
				:andThen(function(p)
					if p.responseBody and p.responseBody[1] then
						setState({
							status = "Finished",
							isPlayable = p.responseBody[1].isPlayable,
						})
					end
				end)
				:catch(function(_)
					setState({ status = "Failed", isPlayable = false })
				end)
		end
	end, { tostring(union.subjectPresence) })

	local disabled

	if getFFlagAppChatPCMFixBlocking() then
		disabled = RoactRodux.useSelector(function(p): boolean
			local isBlockedByMe
			if FFlagUserBlockingApiPlayerContextMenuEnabled then
				isBlockedByMe = p.PlayerContextualMenu.UserBlocking.isBlockedByMe
			else
				isBlockedByMe = p.PlayerContextualMenu.IsBlockedByMe
			end

			return isBlockedByMe[union.subjectUserId] == nil
		end)

		React.useEffect(function()
			if disabled then
				dispatch(Blocking.IsBlockedById.API({ userId = union.subjectUserId }))
					:andThen(function() end)
					:catch(function()
						result:warning("Failed to check if subject user is blocked")
					end)
			end
		end, { disabled, dispatch, union.subjectUserId })
	end

	local designTokens = useDesignTokens(function(p)
		return {
			iconEmphasis = p.Color.Content.Emphasis,
			onlinePresence = p.Color.System.Success,
			joinEventButtonHeight = p.Size.Size_1200,
		}
	end)

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { union.subjectUserId },
		query = UserProfiles.Queries.userProfilesDisplayUserPlatformNamesByUserIds,
	})

	local username = ""
	local name = ""
	local platformName = ""
	local platformProfileId = ""

	if userProfilesFetch.data then
		username = UserProfiles.Selectors.getUsernameFromId(userProfilesFetch.data, union.subjectUserId)
		name = UserProfiles.Selectors.getDisplayNameFromId(userProfilesFetch.data, union.subjectUserId)
		platformName = UserProfiles.Selectors.getPlatformNameFromId(userProfilesFetch.data, union.subjectUserId)
		if PlatformFriendsService then
			platformProfileId = UserProfiles.Selectors.getPlatformProfileIdFromId(
				userProfilesFetch.data,
				union.subjectUserId
			)
		end
	end
	local v2 = if platformName then platformName ~= "" else false

	if union.recommendationContext == recommendationContextType.Contacts then
		name = union.contactName or ""
	end

	local icon, v3 = getPresenceIcon(union.subjectPresence, designTokens)
	if union.robloxFriendshipStatus ~= Enum.FriendStatus.Friend then
		icon = nil
		v3 = nil
	end

	local text
	if union.robloxFriendshipStatus == Enum.FriendStatus.Friend then
		text = getPresenceText(union.subjectPresence)
	end

	if union.recommendationContext then
		local recommendationContextualInfoDisplay = useRecommendationContextualInfoDisplay({
			contextType = union.recommendationContext,
			mutualFriendsCount = union.mutualFriendsCount,
		})
		text = recommendationContextualInfoDisplay.text
		icon = recommendationContextualInfoDisplay.icon
	end

	local iarcRatingIcon
	local iarcRatingIconAspectRatio
	if FFlagSocialPlayIarcRatingLogo then
		local isConsole = deviceType == RobloxAppEnums.DeviceType.Console
		local isInGame = union.subjectPresence ~= nil and union.subjectPresence.status == "InGame"

		if useGetFullRatingIcon ~= nil then
			local locationUniverseId
			if isConsole and isInGame and union.subjectPresence then
				locationUniverseId = union.subjectPresence.locationUniverseId
			end

			iarcRatingIcon, iarcRatingIconAspectRatio = useGetFullRatingIcon(locationUniverseId)
		end
		if not isConsole or not isInGame then
			iarcRatingIcon = nil
			iarcRatingIconAspectRatio = nil
		end
	end

	local onActivated = React.useCallback(
		function()
			fn(EventNames.ViewExperienceDetails, { profileUserId = union.subjectUserId })

			dispatch(union.closeCentralOverlayThunk())

			if union.subjectPresence and union.subjectPresence.locationUniverseId then
				local locationUniverseId = tostring(union.subjectPresence.locationUniverseId)

				if roactService then
					SetGamePlaySession(roactService, SessionType.StructuralIdentifier.GameDetailSource, false)
				end
				DiscoveryAnalytics.Events.gameDetailReferral(
					AnalyticsService.EventStream,
					DiscoveryAnalytics.Constants.Context.PlayerContextualMenu,
					{
						pg = getCurrentRouteState(navigation).routeName,
						universeId = locationUniverseId,
						pid = union.subjectPresence.locationPlaceId,
						friendId = union.subjectUserId,
					}
				)

				navigation.navigate(AppPage.ExperienceDetail, { detail = locationUniverseId })
			end
		end,
		{
			fn,
			union.subjectUserId,
			union.closeCentralOverlayThunk,
			union.subjectPresence,
			navigation,
			roactService,
		}
	)

	local renderJoinEventButton = React.useMemo(
		function()
			if union.enableExperienceCTAs then
				local isInGame = if union.subjectPresence then union.subjectPresence.status == "InGame" else false

				if isInGame and not state.isPlayable then
					return function()
						return React.createElement(Button, {
							buttonType = ButtonType.PrimarySystem,
							onActivated = onActivated,
							isLoading = false,
							size = UDim2.new(1, 0, 0, designTokens.joinEventButtonHeight),
							text = localization.ViewDetails,
							layoutOrder = 100,
						})
					end
				end

				return nil
			end

			return function()
				return React.createElement("Folder")
			end
		end,
		{
			state,
			tostring(union.subjectPresence),
			union.enableExperienceCTAs,
		}
	)

	local join = if union.robloxFriendshipStatus == Enum.FriendStatus.Friend and union.subjectPresence and union.subjectPresence.status == "InGame"
		then localization.Join
		else nil

	local joinEventOnActivated = React.useCallback(function()
		launchGameWithAnalytics(
			fn,
			getCurrentRouteState(navigation).routeName,
			union.subjectUserId,
			union.subjectPresence,
			roactService
		)
	end, { fn, navigation, union.subjectUserId, union.subjectPresence, roactService })

	local onActivated2 = React.useCallback(function()
		fn(EventNames.ReportPlayer, { profileUserId = union.subjectUserId })

		if union.onReportActivated then
			union.onReportActivated()
		else
			dispatch(union.closeCentralOverlayThunk())
			if FFlagUserProfileConsoleUseNewReportFlow then
				dispatch(OpenDynamicAbuseReport({
					abuseVector = AbuseVector.UserProfile,
					targetId = union.subjectUserId,
					onClose = function()
						dispatch(closeCentralOverlay())
					end,
				}))
			else
				navigation.navigate(AppPage.ReportScreen, {
					reportData = {
						assetId = union.subjectUserId,
						reportAbuseVector = "user",
						context = "profile",
						platform = "console",
					},
				})
			end
		end
	end, {
		dispatch,
		navigation,
		union.subjectUserId,
		union.closeCentralOverlayThunk,
		union.onReportActivated,
	})

	local onActivated3 = if PlatformFriendsService
		then React.useCallback(
			function()
				fn(EventNames.ViewPlatformProfile, { profileUserId = union.subjectUserId })
				PlatformFriendsService:ShowProfile(platformProfileId)
			end,
			{ platformProfileId, dispatch, navigation, union.subjectUserId, union.closeCentralOverlayThunk }
		)
		else nil

	local onActivated4 = React.useCallback(function()
		fn(EventNames.BlockPlayer, { profileUserId = union.subjectUserId })

		if FFlagSkipBlockModal and union.skipBlockModal then
			dispatch(Blocking.BlockUserById.API({
				userId = union.subjectUserId,
				currentUserId = localUserId,
			}))
				:andThen(function()
					dispatch(ToastRodux.Actions.SetCurrentToastMessage({
						toastMessage = localization.UserBlocked,
						isLocalized = true,
						toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
					}))
					dispatch(union.closeCentralOverlayThunk())
				end)
				:catch(function(_)
					dispatch(ToastRodux.Actions.SetCurrentToastMessage(currentToastMessage))
				end)
		elseif union.onBlockActivated then
			union.onBlockActivated()
		else
			dispatch(union.closeCentralOverlayThunk())
			navigation.push(AppPage.BlockingModal, {
				navProps = {
					userId = union.subjectUserId,
					onBlockSuccess = function()
						dispatch(ToastRodux.Actions.SetCurrentToastMessage({
							toastMessage = localization.UserBlocked,
							isLocalized = true,
							toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
						}))
					end,
				},
			})
		end
	end, {
		localization,
		localUserId,
		dispatch,
		union.closeCentralOverlayThunk,
		union.subjectUserId,
		union.onBlockActivated,
		if FFlagSkipBlockModal then union.skipBlockModal else nil,
	})

	local onActivated5 = React.useCallback(function()
		dispatch(Blocking.UnblockUserById.API({
			userId = union.subjectUserId,
			currentUserId = localUserId,
		}))
			:andThen(function()
				dispatch(union.closeCentralOverlayThunk())
			end)
			:catch(function(_)
				dispatch(ToastRodux.Actions.SetCurrentToastMessage(currentToastMessage))
			end)
	end, { localUserId, dispatch, union.closeCentralOverlayThunk, union.subjectUserId })

	local onActivated6 = React.useCallback(function()
		fn(EventNames.Unfriend, { profileUserId = union.subjectUserId })

		local unfriend = friendsStore.Unfriend(union.subjectUserId)

		unfriend:andThen(function()
			dispatch(ToastRodux.Actions.SetCurrentToastMessage({
				toastMessage = localization.ConnectionRemoved,
				isLocalized = true,
				toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
			}))
			dispatch(union.closeCentralOverlayThunk())
		end)
			:catch(function()
				dispatch(ToastRodux.Actions.SetCurrentToastMessage(currentToastMessage))
			end)
	end, { localization, localUserId, dispatch, union.subjectUserId, union.closeCentralOverlayThunk })

	local onActivated7 = React.useCallback(
		function()
			fn(EventNames.RequestFriendship, { profileUserId = union.subjectUserId })
			local contactId = union.contactId
			local friendship
			if union.recommendationContext == recommendationContextType.Contacts and contactId then
				friendship = friendsStore.RequestFriendship(contactId, union.friendshipOriginSourceType, {
					isContact = true,
				})
			else
				friendship = friendsStore.RequestFriendship(union.subjectUserId, union.friendshipOriginSourceType)
			end

			friendship:andThen(function()
				dispatch(ToastRodux.Actions.SetCurrentToastMessage({
					toastMessage = localization.ConnectionRequestSent,
					isLocalized = true,
					toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
				}))
				dispatch(union.closeCentralOverlayThunk())
			end)
				:catch(function()
					dispatch(ToastRodux.Actions.SetCurrentToastMessage(currentToastMessage))
				end)
		end,
		{
			localization,
			localUserId,
			dispatch,
			union.closeCentralOverlayThunk,
			union.subjectUserId,
			union.recommendationContext,
			union.contactId,
			union.friendshipOriginSourceType,
		}
	)

	local onActivated8 = React.useCallback(function()
		fn(EventNames.AcceptFriendRequest, { profileUserId = union.subjectUserId })

		local acceptFriendRequest = friendsStore.AcceptFriendRequest(union.subjectUserId)

		acceptFriendRequest:andThen(function()
			dispatch(ToastRodux.Actions.SetCurrentToastMessage({
				toastMessage = localization.ConnectionAdded,
				isLocalized = true,
				toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
			}))
			dispatch(union.closeCentralOverlayThunk())
		end)
			:catch(function()
				dispatch(ToastRodux.Actions.SetCurrentToastMessage(currentToastMessage))
			end)
	end, { localization, localUserId, dispatch, union.closeCentralOverlayThunk, union.subjectUserId })

	local onActivated9 = React.useCallback(function()
		fn(EventNames.IgnoreFriendRequest, { profileUserId = union.subjectUserId })

		local declineFriendRequest = friendsStore.DeclineFriendRequest(union.subjectUserId)

		declineFriendRequest:andThen(function()
			dispatch(ToastRodux.Actions.SetCurrentToastMessage({
				toastMessage = localization.FriendRequestIgnored,
				isLocalized = true,
				toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
			}))
			dispatch(union.closeCentralOverlayThunk())
		end)
			:catch(function()
				dispatch(ToastRodux.Actions.SetCurrentToastMessage(currentToastMessage))
			end)
	end, { localization, localUserId, dispatch, union.closeCentralOverlayThunk, union.subjectUserId })

	local result2 = RoactRodux.useSelector(function(p)
		local isBlockedByMe
		if FFlagUserBlockingApiPlayerContextMenuEnabled then
			isBlockedByMe = p.PlayerContextualMenu.UserBlocking.isBlockedByMe
		else
			isBlockedByMe = p.PlayerContextualMenu.IsBlockedByMe
		end

		return isBlockedByMe[union.subjectUserId] or false
	end)

	local buttonProps = React.useMemo(
		function()
			local v = {
				icon = Images["icons/actions/feedback"],
				text = localization.Report,
				onActivated = onActivated2,
			}

			local v4 = {
				icon = defineFastString,
				text = localization.ViewPlatformProfile,
				onActivated = onActivated3,
			}

			local v5 = {
				icon = Images["icons/actions/block"],
				text = localization.Block,
				onActivated = onActivated4,
				disabled = disabled,
			}

			local v6 = {
				icon = Images["icons/actions/block"],
				text = localization.Unblock,
				onActivated = onActivated5,
			}

			local v7 = {
				icon = Images["icons/actions/friends/friendRemove"],
				text = localization.RemoveConnection,
				onActivated = onActivated6,
			}

			local v8 = {
				icon = Images["icons/actions/friends/friendAdd"],
				text = localization.AddConnection,
				onActivated = onActivated7,
			}

			local v9 = {
				icon = Images["icons/actions/friends/friendpending"],
				text = localization.PendingRequest,
				onActivated = NO_OPT_CALLBACK,
			}

			local v10 = {
				icon = Images["icons/actions/friends/friendpending"],
				text = localization.AcceptConnection,
				onActivated = onActivated8,
			}

			local v11 = {
				icon = Images["icons/actions/reject"],
				text = localization.IgnoreConnectionRequest,
				onActivated = onActivated9,
			}

			local function makeCtas()
				local v12 = if result2 then v6 else v5
				local ctas
				if union.robloxFriendshipStatus == Enum.FriendStatus.Friend then
					ctas = {
						v,
						if getFFlagAppChatPCMFixBlocking() then v12 else v5,
						v7,
					}
				elseif union.robloxFriendshipStatus == Enum.FriendStatus.NotFriend then
					ctas = if union.contactId
						then { v8 }
						else {
							v8,
							v,
							v12,
						}
				elseif union.robloxFriendshipStatus == Enum.FriendStatus.FriendRequestSent then
					ctas = {
						v9,
						v,
						v12,
					}
				elseif union.robloxFriendshipStatus == Enum.FriendStatus.FriendRequestReceived then
					ctas = {
						v10,
						v11,
						v,
						v12,
					}
				else
					ctas = {
						v,
						v12,
					}
				end

				if union.additionalButtons then
					ctas = Cryo.List.join(ctas, union.additionalButtons)
				end

				return ctas
			end

			if
				PlatformFriendsService
				and PlatformFriendsService:IsProfileEnabled()
				and platformProfileId
				and platformProfileId ~= ""
			then
				return Dash.append({ v4 }, makeCtas())
			end

			return makeCtas()
		end,
		Cryo.Dictionary.union(
			if PlatformFriendsService then {
				union.robloxFriendshipStatus,
				result2,
				platformProfileId,
				union.contactId,
				union.additionalButtons,
			} else {
				union.robloxFriendshipStatus,
				result2,
				union.contactId,
				union.additionalButtons,
			},
			if getFFlagAppChatPCMFixBlocking() then { disabled } else {}
		)
	)

	local headerProps = React.useMemo(function()
		local displayNameItem = {
			labelText = name,
			icon = nil,
			isLoading = userProfilesFetch.loading,
		}
		local userNameItem
		if union.recommendationContext ~= recommendationContextType.Contacts then
			userNameItem = {
				labelText = "@" .. username,
				icon = nil,
				isLoading = userProfilesFetch.loading,
			}
		end
		local vendorNameItem

		if platformName == "" then
			vendorNameItem = nil
		else
			vendorNameItem = {
				labelText = platformName or "",
				icon = v2 and {
					Image = defineFastString,
					ImageRectOffset = Vector2.zero,
					ImageRectSize = Vector2.zero,
				} or nil,
				isLoading = userProfilesFetch.loading,
			}
		end

		local v = {
			displayNameItem = displayNameItem,
			userNameItem = userNameItem,
			vendorNameItem = vendorNameItem,
			contextText = text,
			contextIcon = icon,
			contextIconColor = if v3 then v3.Color3 else nil,
			contextIconTransparency = if v3 then v3.Transparency else nil,
			joinEventText = join,
			joinEventOnActivated = joinEventOnActivated,
			renderJoinEventButton = renderJoinEventButton,
			iarcRatingIcon = iarcRatingIcon,
			iarcRatingIconAspectRatio = iarcRatingIconAspectRatio,
		}

		return v
	end, {
		userProfilesFetch,
		name,
		username,
		platformName,
		v2,
		icon,
		text,
		v3,
		renderJoinEventButton,
		join,
		joinEventOnActivated,
		union.recommendationContext,
		iarcRatingIcon,
		iarcRatingIconAspectRatio,
	})

	return React.createElement(PlayerContextualMenuComponent, {
		headerProps = headerProps,
		buttonProps = buttonProps,
		width = union.width,
	})
end

return PlayerContextualMenuContainer