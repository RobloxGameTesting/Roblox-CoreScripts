local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpService = game:GetService("HttpService")
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)

local AppPage = require(parent.RobloxAppEnums).AppPage
local RobloxAppEvents = require(parent.RobloxAppEvents)

local GetDeepLinkStore = require(Moments.Stores.GetDeepLinkStore)
local createDeepLinkStore = require(Moments.Stores.GetDeepLinkStore.createDeepLinkStore)
local createMomentsStore = require(Moments.Stores.GetMomentsStore.createMomentsStore)
local GetImmersiveChromeStore = require(Moments.Stores.GetImmersiveChromeStore)
local FFlagMomentsEmojiSetsApi = require(Moments.Flags.FFlagMomentsEmojiSetsApi)

local FFlagMomentsFixDeepLinkRefocusStaleNavigation = require(Moments.Flags.FFlagMomentsFixDeepLinkRefocusStaleNavigation)
local useMomentsTabIsVisible = require(Moments.Hooks.useMomentsTabIsVisible)
local consumeEntrySource = require(Moments.Utils.consumeEntrySource)
local logMomentsLayerExposure = MomentsCommon.Utils.logMomentsLayerExposure
local InnerNavigator = require(Moments.Navigation.InnerNavigator)
local MomentSearchProvider = require(Moments.Components.MomentSearch.MomentSearchProvider)
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)
local MomentsHostShell = require(Moments.Components.MomentsHostShell)
local MomentsHostContext = require(Moments.MomentsHostContext)

local useResetTeleportingOnGameLeave = require(Moments.Hooks.useResetTeleportingOnGameLeave)
local getExperienceDetailsSheetStore = require(Moments.ExperienceDetailsSheet.Sheet.getExperienceDetailsSheetStore)
local MomentsGetMomentsReactionsStore = require(parent.DataHydration.MomentsGetMomentsReactionsStore)

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local FunnelEventNames = Analytics.FunnelEventNames
local SessionManager = Analytics.SessionManager
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local fireFunnelAnalyticsEvent = Analytics.fireFunnelAnalyticsEvent

local MomentsSurfaceLoadManager = MomentsCommon.Performance.MomentsSurfaceLoadManager

local useMomentsGating = MomentsCommon.Hooks.useMomentsGating
local canRenderNativeMoments = MomentsCommon.canRenderNativeMoments

local momentsSessionHeartbeatsByMomentsSessionId = {}
local FFlagMomentsCreateAvatarPosts = SharedFlags.FFlagMomentsCreateAvatarPosts
local FFlagMomentsAvatarLookTryOn = SharedFlags.FFlagMomentsAvatarLookTryOn
local FFlagMomentsCommentDeepLinks = SharedFlags.FFlagMomentsCommentDeepLinks
local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType
local getActiveRoutes = Navigation.getActiveRoutes

local function normalizeDeepLinkedMomentId(postId) -- 7 equivalent calls inferred from this helper
	if type(postId) == "string" and postId ~= "" then
		return postId
	elseif type(postId) == "number" then
		return tostring(postId)
	end
	return nil
end

local function getMomentIdFromLaunchData(json)
	if type(json) ~= "string" or json == "" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if success and type(result) == "table" then
		return normalizeDeepLinkedMomentId(result.postId) -- inferred equivalent call
	end

	return nil
end

local function normalizeTargetIdType(targetIdType) -- 3 equivalent calls inferred from this helper
	return if targetIdType == ShareLinkTargetIdType.FeedItemId then ShareLinkTargetIdType.FeedItemId else nil
end

local function getTargetIdTypeFromLaunchData(json)
	if type(json) ~= "string" or json == "" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if success and type(result) == "table" then
		return normalizeTargetIdType(result.targetIdType) -- inferred equivalent call
	end

	return nil
end

local function getDeepLinkedMomentIdFromParams(params)
	if type(params) ~= "table" then
		return nil
	end

	local extraProps = params.extraProps
	if type(extraProps) == "table" then
		local deepLinkedMomentId = normalizeDeepLinkedMomentId(extraProps.postId) -- inferred equivalent call
		if deepLinkedMomentId ~= nil then
			return deepLinkedMomentId
		end

		local momentId = getMomentIdFromLaunchData(extraProps.launchData)
		if momentId ~= nil then
			return momentId
		end
	end
	local deepLinkedMomentId = normalizeDeepLinkedMomentId(params.postId) -- inferred equivalent call
	if deepLinkedMomentId ~= nil then
		return deepLinkedMomentId
	end

	return getMomentIdFromLaunchData(params.launchData)
end

local function getDeepLinkedMomentTargetIdTypeFromParams(params)
	if type(params) ~= "table" then
		return nil
	end

	local extraProps = params.extraProps
	if type(extraProps) == "table" then
		if normalizeDeepLinkedMomentId(extraProps.postId) ~= nil then -- inferred equivalent call
			return normalizeTargetIdType(extraProps.targetIdType) -- inferred equivalent call
		end

		if getMomentIdFromLaunchData(extraProps.launchData) ~= nil then
			return getTargetIdTypeFromLaunchData(extraProps.launchData)
		end
	end

	if normalizeDeepLinkedMomentId(params.postId) ~= nil then -- inferred equivalent call
		return normalizeTargetIdType(params.targetIdType) -- inferred equivalent call
	end

	return getTargetIdTypeFromLaunchData(params.launchData)
end

local function getCommentsTargetFromTable(p)
	if type(p) ~= "table" then
		return nil
	end
	local commentId = if type(p.commentId) == "string" and p.commentId ~= "" then p.commentId else nil
	if commentId ~= nil or p.openComments == true then
		return { commentId = commentId }
	end
	return nil
end

local function getCommentsTargetFromLaunchData(json) -- 2 equivalent calls inferred from this helper
	if type(json) ~= "string" or json == "" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	return if success then getCommentsTargetFromTable(result) else nil
end

local function getDeepLinkedCommentsTargetFromParams(params)
	if type(params) ~= "table" then
		return nil
	end

	local extraProps = params.extraProps
	if type(extraProps) == "table" then
		if normalizeDeepLinkedMomentId(extraProps.postId) ~= nil then -- inferred equivalent call
			return getCommentsTargetFromTable(extraProps)
		end

		if getMomentIdFromLaunchData(extraProps.launchData) ~= nil then
			return getCommentsTargetFromLaunchData(extraProps.launchData) -- inferred equivalent call
		end
	end

	if normalizeDeepLinkedMomentId(params.postId) ~= nil then -- inferred equivalent call
		return getCommentsTargetFromTable(params)
	end

	return getCommentsTargetFromLaunchData(params.launchData) -- inferred equivalent call
end

local function getCommentsTargetKey(deepLinkedCommentsTarget): string -- 2 equivalent calls inferred from this helper
	if deepLinkedCommentsTarget == nil then
		return ""
	end
	return `:comments:{deepLinkedCommentsTarget.commentId or ""}`
end

local function getDeepLinkRequestFromNavigationParams(p, text: string)
	if not p or not p.getParam then
		return nil
	end

	local params = {
		extraProps = p.getParam("extraProps"),
		postId = p.getParam("postId"),
		targetIdType = p.getParam("targetIdType"),
		launchData = p.getParam("launchData"),
		commentId = if FFlagMomentsCommentDeepLinks then p.getParam("commentId") else nil,
		openComments = if FFlagMomentsCommentDeepLinks then p.getParam("openComments") else nil,
	}
	local deepLinkedMomentId = getDeepLinkedMomentIdFromParams(params)
	if deepLinkedMomentId == nil then
		return nil
	end

	local deepLinkedMomentTargetIdType = getDeepLinkedMomentTargetIdTypeFromParams(params)
	local deepLinkedCommentsTarget
	if FFlagMomentsCommentDeepLinks then
		deepLinkedCommentsTarget = getDeepLinkedCommentsTargetFromParams(params)
	end
	return {
		momentId = deepLinkedMomentId,
		targetIdType = deepLinkedMomentTargetIdType,
		commentsTarget = deepLinkedCommentsTarget,
		key = `{text}:params:{tostring(params.extraProps)}:{tostring(params.postId)}:{tostring(params.launchData)}:{deepLinkedMomentId}:{tostring(deepLinkedMomentTargetIdType)}{getCommentsTargetKey(deepLinkedCommentsTarget)}`, -- inferred equivalent call
	}
end

local function getDeepLinkRequestFromNavigationState(state, text: string)
	local activeRoutes = getActiveRoutes(state)
	for i = #activeRoutes, 1, -1 do
		local activeRoute = activeRoutes[i]
		local deepLinkedMomentId = getDeepLinkedMomentIdFromParams(activeRoute.params)
		if deepLinkedMomentId ~= nil then
			local deepLinkedMomentTargetIdType = getDeepLinkedMomentTargetIdTypeFromParams(activeRoute.params)

			local deepLinkedCommentsTarget
			if FFlagMomentsCommentDeepLinks then
				deepLinkedCommentsTarget = getDeepLinkedCommentsTargetFromParams(activeRoute.params)
			end

			return {
				momentId = deepLinkedMomentId,
				targetIdType = deepLinkedMomentTargetIdType,
				commentsTarget = deepLinkedCommentsTarget,
				key = `{text}:state:{tostring(activeRoute.key)}:{tostring(activeRoute.params)}:{deepLinkedMomentId}:{tostring(deepLinkedMomentTargetIdType)}{getCommentsTargetKey(deepLinkedCommentsTarget)}`, -- inferred equivalent call
			}
		end
	end

	return nil
end

local function getDeepLinkRequest(navigation)
	local currentNavigation = navigation
	local count = 0
	while currentNavigation ~= nil do
		local text = tostring(count)
		local deepLinkRequest = getDeepLinkRequestFromNavigationParams(currentNavigation, text)
			or getDeepLinkRequestFromNavigationState(currentNavigation.state, text)
		if deepLinkRequest ~= nil then
			return deepLinkRequest
		end

		if not currentNavigation._dangerouslyGetParent then
			break
		end
		currentNavigation = currentNavigation._dangerouslyGetParent()
		count += 1
	end

	return nil
end

local function seedDeepLinkedMoment(deepLinkStore, momentId: string, targetIdType: string?, commentsTarget) -- 2 equivalent calls inferred from this helper
	deepLinkStore.setDeepLinkedMoment(momentId, targetIdType, commentsTarget)
end

local function SearchProviderLifecycle(props)
	local createMomentSearchProvider = require(Moments.Components.MomentSearch.createMomentSearchProvider)
	local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
	local momentsSession = useMomentsSession()
	local ref = React.useRef(nil)
	if props.provider == nil and ref.current == nil then
		ref.current = createMomentSearchProvider({
			getSessionId = function()
				return momentsSession.getMomentsSessionId(false)
			end,
		})
	end
	React.useEffect(function()
		return function()
			if ref.current ~= nil then
				ref.current.dispose()
				ref.current = nil
			end
		end
	end, {})
	return React.createElement(MomentSearchProvider.Provider, {
		value = props.provider or ref.current,
	}, props.children)
end

local function MomentsTabEntry(props)
	local ref = React.useRef(props)
	ref.current = props

	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)

	local ref4 = React.useRef(nil)
	if ref4.current == nil then
		ref4.current = createMomentsStore()
	end

	useResetTeleportingOnGameLeave()
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef({})
	local deepLinkRequest = getDeepLinkRequest(props.navigation)
	local momentId = if deepLinkRequest ~= nil then deepLinkRequest.momentId else nil
	local current = if deepLinkRequest ~= nil then deepLinkRequest.key else nil
	if momentId ~= nil and ref5.current ~= current then
		seedDeepLinkedMoment( -- inferred equivalent call
			GetDeepLinkStore(),
			momentId,
			if deepLinkRequest ~= nil then deepLinkRequest.targetIdType else nil,
			if FFlagMomentsCommentDeepLinks and deepLinkRequest ~= nil then deepLinkRequest.commentsTarget else nil
		)

		ref5.current = current
	end

	React.useEffect(function()
		if momentId ~= nil and ref3.current then
			RobloxAppEvents.ReloadPage:fire(AppPage.Moments)
		end
		ref3.current = true
	end, { current, momentId, props.navigation })

	local callback = React.useCallback(function()
		if ref2.current then
			return
		end
		ref2.current = true

		local current = ref4.current

		local result = consumeEntrySource(ref.current.navigation, ref6.current)

		current.resetSession()
		current.setSessionSource(result)

		if require(Moments.Flags.FFlagMomentsCTAIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsCTAIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsCreatorAttributionIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsCreatorAttributionIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsFeedIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsFeedIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsReactionsIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsReactionsIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsSearchIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsSearchIxpLayer))
		end

		if FFlagMomentsEmojiSetsApi then
			local getAndFetchEmojiSets = MomentsGetMomentsReactionsStore(false).getAndFetchEmojiSets
			assert(getAndFetchEmojiSets ~= nil, "expected getAndFetchEmojiSets when FFlagMomentsEmojiSetsApi is on")
			getAndFetchEmojiSets()
		end

		fireAnalyticsEvent(EventNames.TapMomentsTab, {
			moments_session_id = current.getMomentsSessionId(false),
			source = result,
		})

		Analytics.reportMomentsSessionStarted(result)

		local momentsSessionHeartbeat = Analytics.createMomentsSessionHeartbeat()
		momentsSessionHeartbeatsByMomentsSessionId[current.getMomentsSessionId(false)] = momentsSessionHeartbeat
		momentsSessionHeartbeat.start(result)

		local result2 = SessionManager.startSession(FunnelEventNames.FunnelTypes.AppNavigation)
		fireFunnelAnalyticsEvent(
			FunnelEventNames.FunnelTypes.AppNavigation,
			FunnelEventNames.AppNavigationSteps.AppLaunched,
			result2
		)
	end, {})

	local callback2 = React.useCallback(function()
		if not ref2.current then
			return
		end
		ref2.current = false
		MomentsSurfaceLoadManager.abort("blur")

		getExperienceDetailsSheetStore(false).close()

		local current = ref4.current
		local elapsed = os.clock() - current.getSessionStartTime(false)

		fireAnalyticsEvent(EventNames.MomentsSessionEnded, {
			moments_session_id = current.getMomentsSessionId(false),
			source = current.getSessionSource(false),
			duration_seconds = tostring(math.floor(elapsed)),
		})
		local momentsSessionId = current.getMomentsSessionId(false)
		local momentsSessionHeartbeat = momentsSessionHeartbeatsByMomentsSessionId[momentsSessionId]
		if momentsSessionHeartbeat then
			momentsSessionHeartbeat.stop()
			momentsSessionHeartbeatsByMomentsSessionId[momentsSessionId] = nil
		end
		Analytics.reportMomentsSessionEnded(current.getSessionSource(false))

		SessionManager.endSession(FunnelEventNames.FunnelTypes.AppNavigation)
	end, {})

	local callback3 = React.useCallback(function()
		GetImmersiveChromeStore(false).setOverlayCovering(false)
		local onTabFocused = ref.current.onTabFocused
		if onTabFocused then
			onTabFocused()
		end
	end, {})

	React.useEffect(function()
		local navigation = props.navigation
		if not navigation or not navigation.addListener then
			callback()
			callback3()
			return function()
				callback2()
			end
		end

		callback()
		callback3()

		local listener = navigation.addListener(RoactNavigation.Events.DidFocus, function()
			local navigation2
			if FFlagMomentsFixDeepLinkRefocusStaleNavigation then
				navigation2 = ref.current.navigation
			else
				navigation2 = navigation
			end

			local deepLinkRequest = getDeepLinkRequest(navigation2)

			local flag = deepLinkRequest ~= nil and ref5.current == deepLinkRequest.key
			if deepLinkRequest ~= nil and not flag then
				seedDeepLinkedMoment( -- inferred equivalent call
					GetDeepLinkStore(),
					deepLinkRequest.momentId,
					deepLinkRequest.targetIdType,
					if FFlagMomentsCommentDeepLinks then deepLinkRequest.commentsTarget else nil
				)

				ref5.current = deepLinkRequest.key
				RobloxAppEvents.ReloadPage:fire(AppPage.Moments)
			end
			callback()
			callback3()
		end)
		local listener2 = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			callback2()
		end)

		return function()
			callback2()
			listener.remove()
			listener2.remove()
		end
	end, { callback, callback2, callback3 })

	local momentsTabIsVisible = useMomentsTabIsVisible()
	React.useEffect(function()
		if momentsTabIsVisible then
			callback3()
		end
	end, { momentsTabIsVisible, callback3 })

	local result = React.useMemo(
		function()
			local openProfile = props.openProfile
			local openOwnMoments = props.openOwnMoments
			return {
				openProfile = if openProfile
					then function(p: number)
						GetImmersiveChromeStore(false).setOverlayCovering(true)
						openProfile(p)
					end
					else nil,

				openOwnMoments = if openOwnMoments
					then function()
						GetImmersiveChromeStore(false).setOverlayCovering(true)
						openOwnMoments()
					end
					else nil,

				openAvatarMomentsCreation =
					if FFlagMomentsCreateAvatarPosts then props.openAvatarMomentsCreation else nil,

				openMomentsFeedReport = props.openMomentsFeedReport,
				openAvatarLookTryOn = if FFlagMomentsAvatarLookTryOn then props.openAvatarLookTryOn else nil,
				openMomentCommentReport = props.openMomentCommentReport,
				openBlockUser = props.openBlockUser,
			}
		end,
		{
			props.openProfile,
			props.openOwnMoments,
			if FFlagMomentsCreateAvatarPosts then props.openAvatarMomentsCreation else nil,
			props.openMomentsFeedReport,
			props.openMomentCommentReport,
			props.openBlockUser,
			if FFlagMomentsAvatarLookTryOn then props.openAvatarLookTryOn else nil,
		}
	)

	local momentsGating = useMomentsGating()
	local canRenderNativeMoments2 = canRenderNativeMoments(momentsGating)
	if not canRenderNativeMoments2 then
		return nil
	end

	return React.createElement(
		MomentsHostShell,
		{
			sessionStore = ref4.current,
			openProfile = result.openProfile,
			openOwnMoments = result.openOwnMoments,
			openAvatarMomentsCreation = if FFlagMomentsCreateAvatarPosts then result.openAvatarMomentsCreation else nil,

			openMomentsFeedReport = result.openMomentsFeedReport,
			openAvatarLookTryOn = if FFlagMomentsAvatarLookTryOn then result.openAvatarLookTryOn else nil,
			openMomentCommentReport = result.openMomentCommentReport,
			openBlockUser = result.openBlockUser,
		},
		if FFlagMomentsSearchInterface then React.createElement(
			SearchProviderLifecycle,
			{ provider = props.searchProvider },
			{
				Navigator = React.createElement(InnerNavigator, { navigation = props.navigation }),
			}
		) else React.createElement(InnerNavigator, { navigation = props.navigation })
	)
end

local MomentsTabEntryScreen = React.Component:extend("MomentsTabEntryScreen")

function MomentsTabEntryScreen:render()
	return React.createElement(MomentsTabEntry, self.props)
end

MomentsTabEntryScreen.router = InnerNavigator.router

return MomentsTabEntryScreen