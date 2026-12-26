local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent

local GameLaunch = require(parent.GameLaunch)
local NavigationRodux = require(parent.NavigationRodux)
local Promise = require(parent.Promise)
local React = require(parent.React)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local Games = require(SocialExperienceJoin.Rodux.Games)

local EventNames = require(SocialExperienceJoin.Analytics.EventNames)
local JoinExperienceStatus = require(SocialExperienceJoin.Analytics.JoinExperienceStatus)

local initializeSocialExperienceJoinAnalytics = require(SocialExperienceJoin.Analytics.initializeSocialExperienceJoinAnalytics)
local Constants = require(SocialExperienceJoin.Common.Constants)
local NetworkingGames = require(SocialExperienceJoin.Networking.NetworkingGames)
local myRoduxNetworking = require(SocialExperienceJoin.Networking.myRoduxNetworking)

local useAgeCheckUpsellState = require(script.Parent.useAgeCheckUpsellState)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local PlayabilityStatus = Games.Enums.PlayabilityStatus

local networkStatus = myRoduxNetworking.Enum.NetworkStatus
local LaunchGame = GameLaunch.LaunchGame
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType
local AppSessionService = RoactServiceTags.AppSessionService
local useRoactService = RobloxAppHooks.useRoactService

local AppPage = RobloxAppEnums.AppPage
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppGame = RoactServiceTags.AppGame

local useLocalUserId = RobloxAppHooks.useLocalUserId

local FFlagProfilePlatformImproveGameDetailsAnalytics = require(parent.SharedFlags).FFlagProfilePlatformImproveGameDetailsAnalytics
local FFlagGameJoinCardSourceAttribution = require(parent.SharedFlags).FFlagGameJoinCardSourceAttribution
local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor

local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local CentralOverlay = require(parent.CentralOverlay)
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local CentralOverlayType = RobloxAppEnums.CentralOverlayType

local defineFastFlag = game:DefineFastFlag("SocialJoinPassPlaceIdToLaunch", false)

local v = { skipFetch = true }

return function(p: string, data)
	local dispatch = useDispatch()
	local roactService = useRoactService(AppSessionService)
	local roactService2 = useRoactService(AppGame)
	local result = React.useMemo(function()
		return initializeSocialExperienceJoinAnalytics(data.analyticProps)
	end, {})
	local uid = useLocalUserId()

	local getPresenceByUserId = useGetPresenceByUserId(p, v)

	local result2 = useSelector(function(p)
		local v = if data.presence then data.presence else getPresenceByUserId

		local universeId = if v and v.universeId then tostring(v.universeId) else ""

		local isLoading = false
		if universeId ~= "" then
			local flag = true
			if NetworkingGames.GetExperiencesPlayabilityStatus.getStatus(p, universeId) ~= networkStatus.Fetching then
				flag = NetworkingGames.GetExperiencesDetails.getStatus(p, universeId) == networkStatus.Fetching
					or NetworkingGames.GetExperiencesProductInfo.getStatus(p, universeId) == networkStatus.Fetching
			end

			isLoading = flag
		end

		return {
			universeId = universeId,
			presenceType = if v and v.userPresenceType then v.userPresenceType else "",
			lastLocation = if v and v.lastLocation then v.lastLocation else nil,
			placeId = if v and v.placeId then tostring(v.placeId) else "",
			rootPlaceId = if v and v.rootPlaceId then tostring(v.rootPlaceId) else "",
			gameId = if v and v.gameId then tostring(v.gameId) else "",
			isLoading = isLoading,
		}
	end)

	local ageCheckUpsellState = useAgeCheckUpsellState(result2.universeId, data.onAgeCheckCompletion)

	local callback = React.useCallback(
		function(flag: boolean)
			local function fn(universeId: string) -- 1 equivalent call inferred from this helper
				return dispatch(NetworkingGames.GetExperiencesDetails.API({ universeId }))
			end

			local function fn2(universeId: string)
				return dispatch(NetworkingGames.GetExperiencesProductInfo.API({ universeId }))
			end

			local function fn3(status) -- 4 equivalent calls inferred from this helper
				return function(joinAttemptId: string?)
					SetGamePlaySession(roactService, SessionType.StructuralIdentifier.GamePlayFromFriendsList, true)
					result.fireAnalyticsEvent(EventNames.JoinExperience, {
						placeId = result2.placeId,
						rootPlaceId = result2.rootPlaceId,
						gameInstanceId = result2.gameId,
						profileUserId = p,
						uid = uid,
						joinAttemptId = joinAttemptId,
						status = status,
						followUser = if FFlagJoinabilityCTARefactor then tostring(flag) else nil,

						isHomePageCarousel = data.isHomePageCarousel or false,
						absolutePosition = data.homepageCarouselAbsolutePosition,
						friendId = if FFlagProfilePlatformImproveGameDetailsAnalytics then p else nil,
					})
				end
			end

			local function fn4()
				local fn5 = fn3(JoinExperienceStatus.PurchaseRequired) -- inferred equivalent call

				fn5()
				Promise.all(fn(result2.universeId), fn2(result2.universeId)) -- inferred equivalent call
					:andThen(function()
						local lastLocation = result2.lastLocation or ""

						local experienceIconUrl = string.format(
							"rbxthumb://type=GameIcon&id=%s&w=150&h=150",
							result2.universeId
						)

						dispatch(SetCentralOverlay(CentralOverlayType.UnifiedProductPurchaseModal, {
							productPayload = {
								universeId = result2.universeId,
								kind = "Experience",
								experienceName = lastLocation,
								experienceIconUrl = experienceIconUrl,
							},
							purchaseCallbacks = {
								onFlowComplete = function()
									dispatch(CloseCentralOverlay())
								end,
								onPurchaseSuccess = function()
									if ageCheckUpsellState then
										ageCheckUpsellState.refetchPlayability()
									end
								end,
							},
							purchaseAnalyticsMetadata = { surface = "JoinUserInExperience" },
						}))
					end)
			end

			local function fn5()
				local fn6 = fn3(JoinExperienceStatus.Unable) -- inferred equivalent call

				fn6(JoinExperienceStatus.Unable)

				local v = {
					name = AppPage.SocialUnableToJoinExperience,
					detail = result2.universeId,
					extraProps = {
						userId = p,
						analyticProps = data.analyticProps,

						openGameDetailsPeekViewClosed = data.openGameDetailsPeekViewClosed,
					},
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					dispatch(NavigateDown(v))
				end
			end

			local function fn6(universeId: string)
				if ageCheckUpsellState and ageCheckUpsellState.cachedPlayabilityStatus then
					return Promise.resolve(ageCheckUpsellState.cachedPlayabilityStatus)
				end
				return dispatch(NetworkingGames.GetExperiencesPlayabilityStatus.API({ universeId })):andThen(
					function(p)
						return p.responseBody[1].playabilityStatus
					end
				)
			end

			fn6(result2.universeId)
				:andThen(function(p2)
					if p2 == PlayabilityStatus.PurchaseRequired.rawValue() then
						fn4()
					elseif p2 == PlayabilityStatus.Playable.rawValue() then
						if data.onBeforeJoin then
							data.onBeforeJoin()
						end
						local result = fn3(JoinExperienceStatus.Success) -- inferred equivalent call

						LaunchGame(
							if FFlagJoinabilityCTARefactor and not flag then result2.rootPlaceId elseif defineFastFlag and result2.placeId ~= "" then result2.placeId else nil,
							nil,
							if flag then { userId = p } else nil,
							roactService2,
							if FFlagGameJoinCardSourceAttribution then data.joinAttemptOrigin or Constants.AnalyticsContext.PeopleListInHomePage else Constants.AnalyticsContext.PeopleListInHomePage,
							result
						)
					elseif ageCheckUpsellState and ageCheckUpsellState.ageCheckRequired then
						ageCheckUpsellState.joinAgeCheckUpsellFlow()
					else
						fn5()
					end
				end)
				:catch(function()
					local fn7 = fn3(JoinExperienceStatus.Failure) -- inferred equivalent call
					fn7()
				end)
		end,
		{
			dispatch,
			result2.universeId,
			result2.placeId,
			result2.rootPlaceId,
			result2.gameId,
			result2.lastLocation,
			p,
			uid,
			result,
			roactService,
			roactService2,
			data.isHomePageCarousel,
			data.homepageCarouselAbsolutePosition,
			data.analyticProps,
			data.openGameDetailsPeekViewClosed,
			data.onBeforeJoin,
			if FFlagGameJoinCardSourceAttribution then data.joinAttemptOrigin else nil,
			ageCheckUpsellState,
		}
	)

	local joinExperience = React.useCallback(function()
		callback(true)
	end, { callback })

	local callback2
	if FFlagJoinabilityCTARefactor then
		callback2 = React.useCallback(function()
			callback(false)
		end, { callback })
	end

	local isInExperience =
		if result2.presenceType and result2.lastLocation and result2.universeId ~= "" then true else false

	local isLoading = if ageCheckUpsellState
		then result2.isLoading or not ageCheckUpsellState.playabilityChecked or ageCheckUpsellState.pendingParentalControlsResolution
		else result2.isLoading

	return React.useMemo(
		function()
			return {
				joinExperience = joinExperience,
				playExperience = if FFlagJoinabilityCTARefactor then callback2 else nil,
				joinAgeCheckUpsellFlow =
					if ageCheckUpsellState then ageCheckUpsellState.joinAgeCheckUpsellFlow else function() end,
				ageCheckRequired = if ageCheckUpsellState then ageCheckUpsellState.ageCheckRequired else false,
				cachedPlayabilityStatus =
					if ageCheckUpsellState then ageCheckUpsellState.cachedPlayabilityStatus else nil,
				playabilityFromCache = if ageCheckUpsellState then ageCheckUpsellState.playabilityFromCache else false,
				isInExperience = isInExperience,
				isLoading = isLoading,
			}
		end,
		{
			joinExperience,
			if FFlagJoinabilityCTARefactor then callback2 else nil,
			isInExperience,
			isLoading,
			ageCheckUpsellState,
			isInExperience,
		}
	)
end