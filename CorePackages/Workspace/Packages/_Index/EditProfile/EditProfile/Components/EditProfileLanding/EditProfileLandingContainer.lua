local EditProfile = script:FindFirstAncestor("EditProfile")
local IXPService = game:GetService("IXPService")
local parent = EditProfile.Parent
local EditProfileLanding = require(EditProfile.Components.EditProfileLanding.EditProfileLanding)
local EditProfileLandingV2 = require(EditProfile.Components.EditProfileLanding.EditProfileLandingV2)
local FFlagEditProfileLandingV2Enabled = require(EditProfile.Flags.FFlagEditProfileLandingV2Enabled)
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local useEffect = React.useEffect
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local UserProfiles = require(parent.UserProfiles)
local userProfileStore = UserProfiles.Stores.UserProfileStore.get()
local EditProfileStore = require(EditProfile.Stores.EditProfileStore)
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local ProfileRefreshSignal = ProfilePlatformCommon.Signals.ProfileRefreshSignal
local Enums = require(EditProfile.Common.Enums)
local Constants = require(EditProfile.Common.Constants)
local useLocalRobuxBalance = require(parent.RobloxAppHooks).useLocalRobuxBalance
local useRealNamesInDisplayNamesEnabled = require(EditProfile.Hooks.useRealNamesInDisplayNamesEnabled)
local FocusNavigatorWrapper = require(EditProfile.Utils.FocusNavigatorWrapper)
local FFlagEditProfilePPEStartOnEmotesPage = require(EditProfile.Flags.FFlagEditProfilePPEStartOnEmotesPage)
local FFlagEditProfileUsernameServerPrice = require(EditProfile.Flags.FFlagEditProfileUsernameServerPrice)

local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local Signals = require(parent.Signals)

local DataHydration = require(parent.DataHydration)
local DataHydrationTypes = DataHydration.DataHydrationTypes

local signal = Signals.createSignal("")
local AnalyticsServiceV2 = require(EditProfile.Analytics.AnalyticsServiceV2)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagSplitPaneFullBleedEditProfile = require(parent.SharedFlags).FFlagSplitPaneFullBleedEditProfile
local FFlagAXPPEReturnToEntrySurface = require(parent.SharedFlags).FFlagAXPPEReturnToEntrySurface
local FFlagEditProfileImageV2Enabled = require(parent.SharedFlags).FFlagEditProfileImageV2Enabled
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local RoactNavigation = require(parent.RoactNavigation)
local NavigationEvents = RoactNavigation.NavigationEvents
local defineFastString = game:DefineFastString("EditProfileIXPLayer", "Social.EditProfilePage")

local function getHostRoute(navigation) -- 1 equivalent call inferred from this helper
	local dangerouslyGetParent = navigation._dangerouslyGetParent()
	local state = dangerouslyGetParent and dangerouslyGetParent.state
	return if state and state.routeName then state else nil
end

local function getCoveredPage(navigation, hostRoute)
	local currentNavigation = navigation
	local dangerouslyGetParent = currentNavigation._dangerouslyGetParent()
	while dangerouslyGetParent do
		currentNavigation = dangerouslyGetParent
		if currentNavigation._dangerouslyGetParent then
			dangerouslyGetParent = currentNavigation._dangerouslyGetParent()
		else
			dangerouslyGetParent = nil
		end
	end

	local routes = currentNavigation.state.routes
	if not routes then
		return nil, nil
	end

	for i, route in routes do
		if route.routeName == hostRoute.routeName and i > 1 then
			local route2 = routes[i - 1]
			local route3 = if route2.routes and route2.index then route2.routes[route2.index] else route2
			return route3.routeName, route3.params
		end
	end

	return nil, nil
end

local function openEditProfileImageFromProfilePlatform(navigation, p)
	local v = {}
	if p and p.mode then
		v.mode = p.mode
	end

	if FFlagAXEnableProfileTab and navigation.getParam and navigation.getParam("fullBleed") == true then
		v.fullBleed = true
	end

	if next(v) == nil then
		navigation.navigate(Enums.Screens.EditProfileImageProfilePlatform)
	else
		navigation.navigate(Enums.Screens.EditProfileImageProfilePlatform, v)
	end
end

local function EditProfileLandingContainer(props)
	local userId = useLocalUserId()
	local isPolicyEnabled = useRealNamesInDisplayNamesEnabled()
	local function onClose()
		ProfileRefreshSignal.notifyProfileRefresh()
		props.navigation.pop()
	end

	local ref = React.useRef(nil)
	local currents = {}
	local autoFocus = FocusNavigationUtils.useAutoFocus(currents, 0.1)
	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)

	useEffect(function()
		currents[1] = ref.current
		local result
		if focusNavigation and focusNavigation.focusedGuiObject:getValue() ~= nil and autoFocus then
			result = autoFocus()
		end
		return function()
			if result then
				result.cancel()
			end
		end
	end, { autoFocus })

	local fullBleed = FFlagAXEnableProfileTab and props.navigation.getParam("fullBleed") == true

	local fullBleed2 = fullBleed
	if FFlagSplitPaneFullBleedEditProfile then
		local paneHost = React.useContext(require(parent.SplitPane).PaneHostContext)
		fullBleed2 = if paneHost == nil then fullBleed else not paneHost.isFullScreen
	end

	local function displayName()
		AnalyticsServiceV2.sendDisplayNameModalOpened()
		props.navigation.navigate(Enums.Screens.EditProfileSubScreen, {
			screen = Enums.Screens.EditDisplayName,
			fullBleed = fullBleed,
		})
	end

	local function showToast(text: string)
		props.navigation.goBack()
		props.navigation.navigate(Enums.Screens.EditProfileToast, { text = text })
	end
	local param = props.navigation.getParam(Constants.EditUserNameWebView)
	local function navigateDownToPurchaseRobux()
		props.navigation.navigate(Enums.Screens.UsernameInsufficientFundsModal)
	end
	local localRobuxBalance = useLocalRobuxBalance()

	local signalState
	if FFlagEditProfileUsernameServerPrice then
		local usernameChangePrice = EditProfileStore.getUsernameChangePrice(tostring(userId))
		signalState = useSignalState(usernameChangePrice.data)
	end

	local function username()
		local v
		if FFlagEditProfileUsernameServerPrice then
			v = signalState and signalState.priceInRobux
		else
			v = Constants.ChangeUsernamePrice
		end

		if
			FFlagEditProfileUsernameServerPrice and signalState ~= nil and signalState.isFreeUsernameChange
			or v == nil
			or v <= localRobuxBalance
		then
			param(showToast)
		else
			props.navigation.navigate(Enums.Screens.UsernameInsufficientFundsModal, {
				robux = v - localRobuxBalance,
				navigateDownToPurchaseRobux = navigateDownToPurchaseRobux,
			})
		end
		AnalyticsServiceV2.sendEditUsernameOpened()
	end

	local function bio()
		props.navigation.navigate(Enums.Screens.EditProfileSubScreen, {
			screen = Enums.Screens.EditBio,
			fullBleed = fullBleed,
		})
	end

	local function avatar()
		AnalyticsServiceV2.sendOpenAvatarMarketplace()
		if FFlagEditProfileImageV2Enabled then
			openEditProfileImageFromProfilePlatform(props.navigation)
		else
			if FFlagAXPPEReturnToEntrySurface then
				local v
				if FFlagEditProfilePPEStartOnEmotesPage then
					v = Enums.Screens.ProfilePictureEditorEmotes
				else
					v = Enums.Screens.ProfilePictureEditorCamera
				end
				local hostRoute = getHostRoute(props.navigation) -- inferred equivalent call
				if hostRoute then
					local coveredPage, coveredScreenParams = getCoveredPage(props.navigation, hostRoute)
					local entryOrigin = {
						screenName = hostRoute.routeName,
						screenParams = hostRoute.params,
						reopenAction = RoactNavigation.Actions.navigate({
							routeName = props.navigation.state.routeName,
							params = props.navigation.state.params,
						}),
						coveredScreenName = coveredPage,
						coveredScreenParams = coveredScreenParams,
					}
					props.navigation.navigate(v, { entryOrigin = entryOrigin })
					return
				end
			end

			if FFlagEditProfilePPEStartOnEmotesPage then
				props.navigation.navigate(Enums.Screens.ProfilePictureEditorEmotes)
			else
				props.navigation.navigate(Enums.Screens.ProfilePictureEditorCamera)
			end
		end
	end

	local namesByUserIds = React.useMemo(function()
		return userProfileStore.fetchNamesByUserIds({ tostring(userId) })
	end, { userId })
	useEffect(function()
		AnalyticsServiceV2.sendEditProfileOpened()
	end, {})

	local signalState2 = useSignalState(namesByUserIds)
	local areNamesLoading = not signalState2 or signalState2.status ~= "success"
	local v = signalState2 and signalState2.data and signalState2.data[1]

	local v2 = if v then v.names.getUsername else signal
	local v3 = if v then v.names.getDisplayName else signal

	local username2 = useSignalState(v2) or ""
	local displayName2 = useSignalState(v3) or ""

	local description = EditProfileStore.getDescription(userId)
	local isNotReady = useSignalState(description.status) == DataHydrationTypes.DataStatus.NotReady

	local function onProfileFramesActivated()
		openEditProfileImageFromProfilePlatform(props.navigation, {
			mode = Enums.EditProfileImageMode.FramesOnly,
		})
	end

	local props2 = {
		userId = userId,
		fullBleed = fullBleed2,
		onClose = onClose,
		username = username2,
		displayName = displayName2,
		areNamesLoading = areNamesLoading,
		bioText = useSignalState(description.data) or "",

		isBioLoading = isNotReady,
		isPolicyEnabled = isPolicyEnabled,
		settingButtonOnActivated = {
			displayName = displayName,
			username = username,
			bio = bio,
			avatar = avatar,
		},
		firstItemRef = ref,
	}

	return FocusNavigatorWrapper({ onClose = onClose }, {
		EditProfileLandingExposureLogger = React.createElement(NavigationEvents, {
			onDidFocus = function()
				IXPService:LogUserLayerExposure(defineFastString)
			end,
		}),
		EditProfileLanding = if FFlagEditProfileLandingV2Enabled
			then React.createElement(
				EditProfileLandingV2,
				Cryo.Dictionary.join(props2, { onProfileFramesActivated = onProfileFramesActivated })
			)
			else React.createElement(EditProfileLanding, props2),
	})
end

return EditProfileLandingContainer