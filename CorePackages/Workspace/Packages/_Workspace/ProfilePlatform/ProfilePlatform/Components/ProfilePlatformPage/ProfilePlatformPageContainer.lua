local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local SocialStopwatch = require(parent.SocialStopwatch)
local Cryo = require(parent.Cryo)
local checkQrSession = require(ProfilePlatform.Networking.checkQrSession)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffectOnMount = RoactUtils.Hooks.useEffectOnMount
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local ProfileRefreshSignal = ProfilePlatformCommon.Signals.ProfileRefreshSignal
local parseComponentsFromJson = require(ProfilePlatform.Components.ProfilePlatformPage.parseComponentsFromJson)
local useAvailableComponents = require(ProfilePlatform.Hooks.useAvailableComponents)
local useProfileJson = require(ProfilePlatform.Hooks.useProfileJson)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useIsMeTab = require(ProfilePlatform.Hooks.useIsMeTab)
local ProfilePlatformEventReceiver = require(script.Parent.ProfilePlatformEventReceiver)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local Enums = require(ProfilePlatform.Common.Enums)
local getFriendStatusFromProfileResponse = require(script.Parent.getFriendStatusFromProfileResponse)

local getIsTrustedConnectionsStatusFromProfileResponse = require(script.Parent.getIsTrustedConnectionsStatusFromProfileResponse)
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local useActionsComponentRequest = require(ProfilePlatform.Hooks.useActionsComponentRequest)
local LoadingStages = SocialLuaAnalytics.Analytics.Enums.LoadingStages
local LoadingStagesExtension = require(ProfilePlatform.Analytics.LoadingStagesExtension)
local FFlagProfilePlatformEnableVR = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableVR)

local FFlagProfilePlatformEnableLazyLoadingComponents = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableLazyLoadingComponents)

local FFlagProfilePlatformRefreshActionsRespectPolicies = require(ProfilePlatform.Flags.FFlagProfilePlatformRefreshActionsRespectPolicies)
local FFlagProfilePlatformEnableMoments = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableMoments)
local FFlagProfilePlatformTrustedConnectionsMVP = SharedFlags.FFlagProfilePlatformTrustedConnectionsMVP
local FFlagAXEnableProfileTab = SharedFlags.FFlagAXEnableProfileTab
local FFlagJoinUserCTAsIxpEnabled = SharedFlags.FFlagJoinUserCTAsIxpEnabled
local FStringJoinUserCTAsIxpLayer = SharedFlags.FStringJoinUserCTAsIxpLayer

local ixpServiceWrapper =
	if FFlagJoinUserCTAsIxpEnabled then require(parent.IXPServiceWrapper).IXPServiceWrapper else nil

local defineFastString = game:DefineFastString("SocialProfilePeekViewLayer", "Social.ProfilePeekView")

local defineFastString2 = game:DefineFastString(
	"SocialProfilePeekViewSecondaryLayer",
	"Social.ProfilePeekView.Secondary"
)
local defineFastString3 = game:DefineFastString("SocialSelfProfileViewLayer", "Social.SelfProfileView")
local IXPService = game:GetService("IXPService")

local defineFastFlag = game:DefineFastFlag("EnableSocialProfilePeekViewExposureEvents", false)
local defineFastFlag2 = game:DefineFastFlag("ProfilePlatformEnableRefreshSignal", false)

local defineFastFlag3 = game:DefineFastFlag("ProfilePlatformEnableSessionization", false)

local SessionService = if defineFastFlag3 then game:GetService("SessionService") else nil

local sessionType = if defineFastFlag3 then require(parent.RobloxAppSessionization).SessionType else nil

local AvatarModelPrefetch = require(parent.EditProfileBackground).AvatarModelPrefetch

local ProfilePlatformPage = require(script.Parent.ProfilePlatformPage)
local getProfilePlatform = require(ProfilePlatform.Networking.getProfilePlatform)

local function ProfilePlatformPageContainer()
	local state, setState = React.useState(true)

	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()

	local profileId = profileWrapperContext.profileId
	local profileType = profileWrapperContext.profileType
	local isMeTab = if FFlagAXEnableProfileTab then useIsMeTab() else nil

	local localUserId = useLocalUserId()
	local flag = tostring(profileId) == tostring(localUserId)

	local dispatch = useDispatch()
	local navigation = if FFlagProfilePlatformTrustedConnectionsMVP then Navigation.useNavigation() else nil

	local profileJson = useProfileJson()

	local components = useAvailableComponents()

	local actionsComponentRequest =
		if FFlagProfilePlatformRefreshActionsRespectPolicies then useActionsComponentRequest() else nil

	local ref = React.useRef(0)

	local function fn(reloadCount: number?)
		local result = SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.ProfileOpened)

		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileLoadingStage, {
			statValue = if result then result.timeElapsed else nil,
			status = LoadingStages.Fetching,
			isProfilePlatform = true,
		})

		dispatch(getProfilePlatform.API({
			profileId = profileId,
			profileType = profileType,
			components = components,
			includeComponentOrdering = true,
			onlyEssentialComponents = if FFlagProfilePlatformEnableLazyLoadingComponents then true else nil,
		}))
			:andThen(function(p)
				if FFlagProfilePlatformEnableLazyLoadingComponents then
					setState(false)
				end

				if FFlagProfilePlatformEnableVR and reloadCount > 1 then
					profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfilePlatformPageReloaded, {
						reloadCount = reloadCount,
					})

					return
				end

				local deepValue = getDeepValue(p, `responseBody.components.{Enums.Components.Actions}.buttons`)
				local primaryAction = if deepValue and deepValue[1] then deepValue[1].type else nil

				if
					FFlagProfilePlatformTrustedConnectionsMVP
					and getFriendStatusFromProfileResponse(p) == Enums.FriendStatus.Friends
					and not getIsTrustedConnectionsStatusFromProfileResponse(p)
					and profileWrapperContext.sourceInfo.source == Enums.Sources.QrCode
				then
					dispatch(checkQrSession.API(profileId)):andThen(function(p)
						if p.responseBody == true then
							navigation.push(RobloxAppEnums.AppPage.TrustedContactsModal, {
								props = {
									userId = profileId,
									sentFromQrCode = true,
									onRequestSent = function()
										return dispatch(
											refreshProfilePlatformActionInfo(profileId, actionsComponentRequest)
										)
									end,
								},
							})
						end
					end)
				end

				profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfilePageLoadedWithData, {
					friendStatus = getFriendStatusFromProfileResponse(p),
					absolutePosition = profileWrapperContext.sourceInfo.homepageCarouselAbsolutePosition,
					isHomePageCarousel = profileWrapperContext.sourceInfo.source == Enums.Sources.HomepageFriendsCarousel,
					source = profileWrapperContext.sourceInfo.source,
					isRecommendation = profileWrapperContext.sourceInfo.isRecommendation, profileWrapperContext.sourceInfo.recommendationContextType,
					recommendationRank = profileWrapperContext.sourceInfo.recommendationRank,
					recommendationSessionId = profileWrapperContext.sourceInfo.recommendationSessionId,
					shareLinkId = profileWrapperContext.sourceInfo.shareLinkId,
					primaryAction = primaryAction,
				})
			end)
			:catch(function(_)
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileLoadingStage, {
					statValue = if result then result.timeElapsed else nil,
					status = LoadingStages.Failed,
					isProfilePlatform = true,
				})
			end)

		if FFlagProfilePlatformEnableLazyLoadingComponents then
			dispatch(getProfilePlatform.API({
				profileId = profileId,
				profileType = profileType,
				components = components,
				includeComponentOrdering = true,
				onlyEssentialComponents = false,
			}))
				:andThen(function(_)
					profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileLoadingStage, {
						statValue = if result then result.timeElapsed else nil,
						status = LoadingStagesExtension.LazyLoaded,
						isProfilePlatform = true,
					})
				end)
				:catch(function(_)
					profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileLoadingStage, {
						statValue = if result then result.timeElapsed else nil,
						status = LoadingStages.Failed,
						isProfilePlatform = true,
					})
				end)
		end
	end
	useEffectOnMount(function()
		if profileType ~= Enums.ProfileTypes.User then
			return
		end
		local number = tonumber(profileId)
		if number then
			AvatarModelPrefetch.prefetch(number)
		end
	end)

	if defineFastFlag2 then
		local current = useSignalState(ProfileRefreshSignal.getProfileRefreshSignal)
		local ref2 = React.useRef(0)

		React.useEffect(function()
			if flag and current > ref2.current then
				ref2.current = current
				fn()
			end
		end, { current, flag, profileId, fn })
	end

	if FFlagProfilePlatformEnableVR then
		React.useEffect(function()
			local current = ref.current + 1
			ref.current = current
			fn(current)
		end, { components })
	else
		useEffectOnMount(function()
			fn()
		end)
	end

	React.useEffect(function()
		return function()
			SocialStopwatch.Stopwatch.stop(SocialStopwatch.Events.ProfileOpened)

			profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileClosed)
		end
	end, {})

	if defineFastFlag then
		useEffectOnMount(function()
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString2)
			if flag then
				IXPService:LogFlagLinkedUserLayerExposure(defineFastString3)
			end
		end)
	end

	if FFlagJoinUserCTAsIxpEnabled then
		useEffectOnMount(function()
			if profileType == Enums.ProfileTypes.User and not flag then
				ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringJoinUserCTAsIxpLayer)
			end
		end)
	end

	if defineFastFlag3 then
		React.useEffect(function()
			local metadata
			if SessionService:SessionExists(sessionType.StructuralIdentifier.ProfilePlatformPage) then
				metadata = SessionService:GetMetadata(
					sessionType.StructuralIdentifier.ProfilePlatformPage,
					sessionType.Metadata.ProfilePlatformPage.ProfileSessionId
				)
			else
				SessionService:SetSession(
					sessionType.StructuralIdentifier.Level2a,
					sessionType.StructuralIdentifier.ProfilePlatformPage,
					sessionType.StructuralIdentifier.ProfilePlatformPage
				)
			end
			SessionService:SetMetadata(
				sessionType.StructuralIdentifier.ProfilePlatformPage,
				sessionType.Metadata.ProfilePlatformPage.ProfileSessionId,
				profileWrapperContext.profileSessionId
			)

			return function()
				if metadata ~= nil then
					SessionService:SetMetadata(
						sessionType.StructuralIdentifier.ProfilePlatformPage,
						sessionType.Metadata.ProfilePlatformPage.ProfileSessionId,
						metadata
					)
				else
					SessionService:RemoveSession(sessionType.StructuralIdentifier.ProfilePlatformPage)
				end
			end
		end, {})
	end

	local source = if FFlagProfilePlatformEnableMoments then profileWrapperContext.sourceInfo.source else nil
	local union = React.useMemo(function()
		return Cryo.Dictionary.union(
			parseComponentsFromJson(
				profileJson.components,
				profileJson.componentOrdering,
				profileType,
				source,
				if FFlagAXEnableProfileTab then isMeTab else nil
			),
			{
				ProfilePlatformEventReceiver = React.createElement(ProfilePlatformEventReceiver),
			}
		)
	end, {
		profileJson.components,
		profileJson.componentOrdering,
		source,
		if FFlagAXEnableProfileTab then isMeTab else nil,
		profileType,
	})

	return React.createElement(ProfilePlatformPage, {
		children = if FFlagProfilePlatformEnableLazyLoadingComponents and state then {} else union,
	})
end

return ProfilePlatformPageContainer