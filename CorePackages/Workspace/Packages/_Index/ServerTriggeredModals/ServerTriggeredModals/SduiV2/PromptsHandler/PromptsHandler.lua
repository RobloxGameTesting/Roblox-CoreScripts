local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local AppNavBar = require(parent.AppNavBar)
local Foundation = require(parent.Foundation)
local CentralOverlay = require(parent.CentralOverlay)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local SignalsReact = require(parent.SignalsReact)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SharedFlags = require(parent.SharedFlags)

local FFlagPushNotificationsUpsellPassClientAttributesToPrompts = SharedFlags.FFlagPushNotificationsUpsellPassClientAttributesToPrompts
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore

local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local View = Foundation.View

local Logger = require(ServerTriggeredModals.Logger)
local reportPromptImpression = require(ServerTriggeredModals.reportPromptImpression)
local logPromptModalSkipped = require(ServerTriggeredModals.logPromptModalSkipped)
local sendModalImpressionEvent = require(parent.ServerTriggeredModalImpressions).sendModalImpressionEvent
local fetchPrompts = require(ServerTriggeredModals.SduiV2.fetchPrompts)
local PromptsEntryPoint = require(ServerTriggeredModals.SduiV2.PromptsEntryPoint)
local PromptStyle = require(ServerTriggeredModals.SduiV2.PromptStyle)
local usePromptEntries = require(ServerTriggeredModals.SduiV2.usePromptEntries)
local useModalSignalStore = require(ServerTriggeredModals.SignalStores.useModalSignalStore)
local FFlagPromptsActionEventLogging = require(ServerTriggeredModals.Flags.FFlagPromptsActionEventLogging)
local FFlagPlusUpsellSheetHomePrompt = require(ServerTriggeredModals.Flags.FFlagPlusUpsellSheetHomePrompt)

local PlusUpsellSheetPrompt =
	if FFlagPlusUpsellSheetHomePrompt then require(script.Parent.Parent.PlusUpsellSheetPrompt) else nil

local getEntryPointSurfaceConfig = require(script.Parent.getEntryPointSurfaceConfig)
local getHomepagePromptsClientAttributes = require(script.Parent.Parent.getHomepagePromptsClientAttributes)
local CoachmarkRenderer = require(script.Parent.CoachmarkRenderer)
local SurfaceBanner = require(script.Parent.SurfaceBanner)

local FFlagSduiAllowNoConfigsBuilt = SharedFlags.FFlagSduiAllowNoConfigsBuilt
local FFlagPromptsImpressionUsesTitle = SharedFlags.FFlagPromptsImpressionUsesTitle
local FFlagPromptsHandlerCoachmarkEnabled = SharedFlags.FFlagPromptsHandlerCoachmarkEnabled
local FFlagEdpGameLeavePromptsHandlerEnabled = SharedFlags.FFlagEdpGameLeavePromptsHandlerEnabled
local FFlagEdpOpenPromptsHandlerEnabled = SharedFlags.FFlagEdpOpenPromptsHandlerEnabled
local FFlagNotificationStreamPromptsHandlerEnabled = SharedFlags.FFlagNotificationStreamPromptsHandlerEnabled
local FFlagSduiSystemBannerComponent = SharedFlags.FFlagSduiSystemBannerComponent
local FFlagSduiSurfaceBannerScrollAwaySticky = SharedFlags.FFlagSduiSurfaceBannerScrollAwaySticky
local FFlagSduiSurfaceBannerAlwaysMounted = SharedFlags.FFlagSduiSurfaceBannerAlwaysMounted
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagSduiDismissPromptAction = SharedFlags.FFlagSduiDismissPromptAction
local FFlagHomepagePromptsPaddingFix = SharedFlags.FFlagHomepagePromptsPaddingFix
local FFlagPromptsEdpOpenReplaceOnFetch = SharedFlags.FFlagPromptsEdpOpenReplaceOnFetch
local FFlagPromptsHandlerFetchOncePerSession = SharedFlags.FFlagPromptsHandlerFetchOncePerSession
local FIntPromptsHandlerSessionTimeoutMs = SharedFlags.FIntPromptsHandlerSessionTimeoutMs
local FFlagChatPushUpsellPromptsEnabled = SharedFlags.FFlagChatPushUpsellPromptsEnabled

local byConfigKey = {}

local currentUserIdsByConfigKey = {}

local function parsePromptStyles(fStringHomePromptsHandlerPromptStyles: string)
	local result = {}
	for match in string.gmatch(fStringHomePromptsHandlerPromptStyles, "[^,%s]+") do
		table.insert(result, match)
	end
	if #result == 0 then
		return nil
	end
	return result
end

local function claimAppSessionRequest(entryPoint, configKey: string): boolean -- 2 equivalent calls inferred from this helper
	if not FFlagChatPushUpsellPromptsEnabled or entryPoint ~= PromptsEntryPoint.ChatLandingOpen then
		return true
	end
	local currentUserId = LocalUserIdStore.getCurrentUserId(false)
	if currentUserIdsByConfigKey[configKey] == currentUserId then
		return false
	end
	currentUserIdsByConfigKey[configKey] = currentUserId
	return true
end

local function forwardsClientAttributes(entryPoint) -- 1 equivalent call inferred from this helper
	if FFlagEdpGameLeavePromptsHandlerEnabled or FFlagEdpOpenPromptsHandlerEnabled then
		return true
	end
	return FFlagChatPushUpsellPromptsEnabled and entryPoint == PromptsEntryPoint.ChatLandingOpen
end

local function getHomepagePromptStyles(entryPoint) -- 1 equivalent call inferred from this helper
	if entryPoint ~= PromptsEntryPoint.HomepageLaunch then
		return nil
	end
	return parsePromptStyles(SharedFlags.FStringHomePromptsHandlerPromptStyles)
end

local function PromptsHandler(props)
	local entryPoint = props.entryPoint

	local isNotificationStreamOpen = FFlagNotificationStreamPromptsHandlerEnabled
		and entryPoint == PromptsEntryPoint.NotificationStreamOpen
	local promptStyle = props.promptStyle

	local fFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagHomePromptsHandlerRestrictPromptStyles
		and SharedFlags.FFlagLuaAppEnableSduiHomePage
	local dispatch = useDispatch()
	local store = if FFlagSduiDismissPromptAction then useStore() else nil
	local modalSignalStore = useModalSignalStore()

	local universeId = if (FFlagEdpGameLeavePromptsHandlerEnabled or FFlagEdpOpenPromptsHandlerEnabled) and props.clientAttributes ~= nil
		then props.clientAttributes.universeId
		else nil

	local replaceOnFetch = if FFlagPromptsEdpOpenReplaceOnFetch then props.replaceOnFetch else nil

	local v = if FFlagPushNotificationsUpsellPassClientAttributesToPrompts
		then getHomepagePromptsClientAttributes.use(entryPoint, props.clientAttributes)
		else nil

	local entryPointSurfaceConfig = React.useMemo(
		function()
			if FFlagEdpGameLeavePromptsHandlerEnabled or FFlagEdpOpenPromptsHandlerEnabled then
				return getEntryPointSurfaceConfig(entryPoint, universeId)
			end
			return getEntryPointSurfaceConfig(entryPoint)
		end,
		if FFlagEdpGameLeavePromptsHandlerEnabled or FFlagEdpOpenPromptsHandlerEnabled then { entryPoint, universeId } else { entryPoint }
	)

	local signalState = SignalsReact.useSignalState(modalSignalStore.getHasShownGetter(entryPoint))
	local signalState2 = SignalsReact.useSignalState(modalSignalStore.getMetadataGetter(entryPoint))

	local clientAttributes = React.useMemo(
		function()
			if isNotificationStreamOpen then
				return props.clientAttributes
			end

			if
				FFlagPushNotificationsUpsellPassClientAttributesToPrompts
				and entryPoint == PromptsEntryPoint.HomepageLaunch
				and (
					not FFlagEdpGameLeavePromptsHandlerEnabled and not FFlagEdpOpenPromptsHandlerEnabled
					or props.clientAttributes == nil
				)
			then
				return v
			end

			if forwardsClientAttributes(entryPoint) and props.clientAttributes ~= nil then -- inferred equivalent call
				return props.clientAttributes
			elseif entryPoint == PromptsEntryPoint.HomepageLaunch then
				return getHomepagePromptsClientAttributes.get()
			end
			return nil
		end,
		{
			entryPoint,
			v,
			props.clientAttributes,
			isNotificationStreamOpen,
		}
	)

	local result = React.useMemo(
		function()
			return {
				entryPoint = entryPoint,
				surfaceKey = entryPointSurfaceConfig.surfaceKey,
				configKey = entryPointSurfaceConfig.configKey,
				clearOnEmptyResponse = true,
				allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then true else nil,
				loadTimer = SduiLoadTimer.createLoadTimer(entryPointSurfaceConfig.configKey),
				clientAttributes = clientAttributes,
				replaceOnFetch = if FFlagPromptsEdpOpenReplaceOnFetch then replaceOnFetch else nil,
				promptStyles = if fFlagLuaAppEnableSduiHomePage then getHomepagePromptStyles(entryPoint) else nil, -- inferred equivalent call
			}
		end,
		{
			entryPoint,
			entryPointSurfaceConfig,
			clientAttributes,
			fFlagLuaAppEnableSduiHomePage,
			if FFlagPromptsEdpOpenReplaceOnFetch then replaceOnFetch else nil,
		}
	)

	local ref = React.useRef(os.clock() + FIntPromptsHandlerSessionTimeoutMs / 1000)

	if FFlagPushNotificationsUpsellPassClientAttributesToPrompts then
		React.useEffect(
			function()
				local flag = entryPoint == PromptsEntryPoint.HomepageLaunch
					and not (
						(FFlagEdpGameLeavePromptsHandlerEnabled or FFlagEdpOpenPromptsHandlerEnabled)
						and props.clientAttributes ~= nil
					)

				local sessionClientAttribute
				if flag then
					sessionClientAttribute = getHomepagePromptsClientAttributes.sessionClientAttribute
				end

				if
					flag
					and clientAttributes == nil
					and (not FFlagPromptsHandlerFetchOncePerSession or sessionClientAttribute == nil)
				then
					return
				end
				if FFlagPromptsHandlerFetchOncePerSession and sessionClientAttribute ~= nil then
					local configKey = result.configKey

					local clientAttribute = if clientAttributes then clientAttributes[sessionClientAttribute] else nil

					if clientAttribute == nil then
						if byConfigKey[configKey] ~= nil then
							return
						end
						local thread = task.delay(math.max(0, ref.current - os.clock()), function()
							if byConfigKey[configKey] == nil then
								byConfigKey[configKey] = false
								fetchPrompts(result, true)
							end
						end)
						return function()
							task.cancel(thread)
						end
					elseif byConfigKey[configKey] == false then
						byConfigKey[configKey] = clientAttribute
						return
					elseif byConfigKey[configKey] == clientAttribute then
						return
					end
					byConfigKey[configKey] = clientAttribute
					fetchPrompts(result, true)
					return
				end
				if not claimAppSessionRequest(entryPoint, result.configKey) then -- inferred equivalent call
					return
				end

				local v
				if FFlagEdpOpenPromptsHandlerEnabled then
					v = flag or entryPoint == PromptsEntryPoint.ExperienceDetailsPageOpen
				end

				if
					isNotificationStreamOpen
					or not FFlagEdpOpenPromptsHandlerEnabled and flag
					or FFlagEdpOpenPromptsHandlerEnabled and v
				then
					fetchPrompts(result, true)
				else
					fetchPrompts(result)
				end
			end,
			{ entryPoint, result, props.clientAttributes, clientAttributes, isNotificationStreamOpen }
		)
	else
		React.useEffect(
			function()
				if not claimAppSessionRequest(entryPoint, result.configKey) then -- inferred equivalent call
					return
				end

				local v
				if FFlagEdpOpenPromptsHandlerEnabled then
					v = entryPoint == PromptsEntryPoint.ExperienceDetailsPageOpen
				end

				if isNotificationStreamOpen or FFlagEdpOpenPromptsHandlerEnabled and v then
					fetchPrompts(result, true)
				else
					fetchPrompts(result)
				end
			end,
			{
				result,
				if FFlagEdpOpenPromptsHandlerEnabled or FFlagChatPushUpsellPromptsEnabled then entryPoint else nil,
				isNotificationStreamOpen,
			}
		)
	end

	local promptEntries = usePromptEntries(entryPointSurfaceConfig.configKey, PromptStyle.Modal)
	local promptEntry = promptEntries[1]

	local ref2 = if FFlagSduiDismissPromptAction then React.useRef(nil) else nil
	local ref3 = if FFlagSduiDismissPromptAction then React.useRef(nil) else nil

	React.useEffect(
		function()
			if signalState then
				logPromptModalSkipped.logAll(logPromptModalSkipped.Reason.AlreadyShown, entryPoint, promptEntries)
				return
			end

			if signalState2 then
				logPromptModalSkipped.logAll(logPromptModalSkipped.Reason.LegacyMetadata, entryPoint, promptEntries)
				return
			end

			if
				promptEntry == nil
				or promptEntry.config == nil
				or promptEntry.identifier == nil
				or promptEntry.robloxComponentType == nil
				or promptEntry.title == nil
			then
				if promptEntry ~= nil then
					logPromptModalSkipped.log(logPromptModalSkipped.Reason.IncompleteEntry, entryPoint, promptEntry)
				end
				return
			end

			modalSignalStore.setHasShown(entryPoint, true)
			logPromptModalSkipped.markShown(entryPoint, promptEntry)
			dispatch(SetCentralOverlay(CentralOverlayType.SduiPromptModal, {
				configKey = entryPointSurfaceConfig.configKey,
				appPage = entryPointSurfaceConfig.appPage,
				modalId = promptEntry.identifier,
				modalType =
					if FFlagPromptsImpressionUsesTitle then promptEntry.title else promptEntry.robloxComponentType,
			}))
			if FFlagSduiDismissPromptAction then
				ref2.current = promptEntry.title
				ref3.current = promptEntry.identifier
			end
		end,
		{
			signalState,
			signalState2,
			dispatch,
			modalSignalStore,
			promptEntry,
			entryPointSurfaceConfig,
			entryPoint,
			promptEntries,
		}
	)

	if FFlagSduiDismissPromptAction then
		React.useEffect(function()
			local current = ref2.current
			if current == nil then
				return
			end
			for _, promptEntry in promptEntries do
				if promptEntry.title == current then
					return
				end
			end

			local refCurrent = ref3.current
			ref2.current = nil
			ref3.current = nil
			local centralOverlay = store:getState().CentralOverlay
			if
				centralOverlay ~= nil
				and centralOverlay.OverlayType == CentralOverlayType.SduiPromptModal
				and centralOverlay.Arguments ~= nil
				and centralOverlay.Arguments.modalId == refCurrent
			then
				dispatch(SetCentralOverlay())
			end
		end, { promptEntries, dispatch, store })
	end

	if FFlagPlusUpsellSheetHomePrompt then
		PlusUpsellSheetPrompt.usePlusUpsellSheetPrompt({
			entryPoint = entryPoint,
			hasShownKey = entryPoint,
			modalSignalStore = modalSignalStore,
		})
	end

	local isSurfaceBanner = promptStyle == PromptStyle.SurfaceBanner
	local promptEntries2 = usePromptEntries(entryPointSurfaceConfig.configKey, PromptStyle.SurfaceBanner)
	local promptEntry2 = if isSurfaceBanner then promptEntries2[1] else nil
	local identifier = promptEntry2 and promptEntry2.identifier or nil

	local v2 = if promptEntry2
		then (if FFlagPromptsImpressionUsesTitle then promptEntry2.title else promptEntry2.robloxComponentType)
		else nil

	local isInlineBanner = promptStyle == PromptStyle.InlineBanner
	local promptEntries3 = usePromptEntries(entryPointSurfaceConfig.configKey, PromptStyle.InlineBanner)
	local promptEntry3 = if isInlineBanner then promptEntries3[1] else nil
	local promptEntryIdentifier = promptEntry3 and promptEntry3.identifier or nil

	local v3 = if promptEntry3
		then (if FFlagPromptsImpressionUsesTitle then promptEntry3.title else promptEntry3.robloxComponentType)
		else nil

	React.useEffect(function()
		if identifier and v2 then
			reportPromptImpression(v2, identifier):catch(function()
				Logger:warning("Failed to report prompt impression")
			end)
			sendModalImpressionEvent(identifier, v2)
		end
	end, { identifier, v2 })

	React.useEffect(function()
		if promptEntryIdentifier and v3 then
			reportPromptImpression(v3, promptEntryIdentifier):catch(function()
				Logger:warning("Failed to report prompt impression")
			end)
			sendModalImpressionEvent(promptEntryIdentifier, v3)
		end
	end, { promptEntryIdentifier, v3 })

	local found = false
	if FFlagPromptsHandlerCoachmarkEnabled then
		local promptEntries4 = usePromptEntries(entryPointSurfaceConfig.configKey, PromptStyle.Coachmark)
		for _, promptEntry4 in promptEntries4 do
			if promptEntry4.config and promptEntry4.identifier and promptEntry4.title then
				found = true
				break
			end
		end
	end

	local scrollAwayEnabled = FFlagSduiSurfaceBannerScrollAwaySticky
		and FFlagAppIaScrollAway
		and AppNavBar.getScrollAwayEnabled()

	local v4 = promptEntry2 ~= nil or FFlagSduiSurfaceBannerAlwaysMounted
	local element
	if isSurfaceBanner then
		if FFlagSduiSystemBannerComponent and v4 and scrollAwayEnabled then
			element = React.createElement(SurfaceBanner, {
				identifier = if promptEntry2 then promptEntry2.identifier else nil,
				configKey = entryPointSurfaceConfig.configKey,
				appPage = entryPointSurfaceConfig.appPage,
				surfaceBannerContent = props.surfaceBannerContent,
			})
		elseif FFlagSduiSystemBannerComponent and v4 then
			local createElement = React.createElement
			local props2 = {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}
			local layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
			local surfaceBanner

			if promptEntry2 then
				local reactCreateElement = React.createElement
				local configKey = entryPointSurfaceConfig.configKey
				local identifier2 = promptEntry2.identifier
				local appPage = entryPointSurfaceConfig.appPage
				local additionalAnalyticsData

				if FFlagPromptsActionEventLogging then
					additionalAnalyticsData = {
						promptInstanceId = if promptEntry2.identifier then promptEntry2.identifier else nil,
					}
				else
					additionalAnalyticsData = nil
				end

				local props3 = {
					configKey = configKey,
					identifier = identifier2,
					appPage = appPage,
					additionalAnalyticsData = additionalAnalyticsData, shouldDisplayLoading = false, shouldDisplayError = false, LayoutOrder = 1,
				}

				surfaceBanner = reactCreateElement(SduiFeatureEntryPoint, props3)
			else
				surfaceBanner = nil
			end

			local children = {
				Layout = layout,
				SurfaceBanner = surfaceBanner,
				ContentContainer = React.createElement(
					"Frame",
					{
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 0),
						BackgroundTransparency = 1,
					},
					{
						UIFlexItem = React.createElement("UIFlexItem", {
							FlexMode = Enum.UIFlexMode.Fill,
						}),
						Content = props.surfaceBannerContent,
					}
				),
			}
			element = createElement("Frame", props2, children)
		else
			element = props.surfaceBannerContent
		end
	elseif isInlineBanner then
		if promptEntry3 then
			local createElement = React.createElement
			local configKey = entryPointSurfaceConfig.configKey
			local identifier2 = promptEntry3.identifier
			local appPage = entryPointSurfaceConfig.appPage
			local additionalAnalyticsData

			if FFlagPromptsActionEventLogging then
				additionalAnalyticsData = {
					promptInstanceId = if promptEntry3.identifier then promptEntry3.identifier else nil,
				}
			else
				additionalAnalyticsData = nil
			end

			local props2 = {
				configKey = configKey,
				identifier = identifier2,
				appPage = appPage,
				additionalAnalyticsData = additionalAnalyticsData, shouldDisplayLoading = false, shouldDisplayError = false,
			}

			element = createElement(SduiFeatureEntryPoint, props2)
		else
			element = props.inlineBannerFallback
		end
	end

	if (FFlagHomepagePromptsPaddingFix or isNotificationStreamOpen) and isInlineBanner then
		local hasPromptEntry = promptEntries2[1] ~= nil
		if element ~= nil then
			local hasTopPadding = hasPromptEntry and props.topPadding ~= nil
			local hasBottomPadding = props.bottomPadding ~= nil
			element = React.createElement(View, {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				padding = {
					top = if hasTopPadding then UDim.new(0, props.topPadding) else nil,
					bottom = if hasBottomPadding then UDim.new(0, props.bottomPadding) else nil,
				},
			}, { InlineBanner = element })
		elseif hasPromptEntry and props.topPadding then
			element = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, props.topPadding),
				BackgroundTransparency = 1,
			})
		end
	end

	if not FFlagPromptsHandlerCoachmarkEnabled or not found then
		return element
	end

	return React.createElement(React.Fragment, nil, {
		Slot = element,
		Coachmarks = React.createElement(CoachmarkRenderer, {
			surfaceConfig = entryPointSurfaceConfig,
			hasShownKey = entryPoint,
		}),
	})
end

local memo = React.memo(PromptsHandler)
function memo.resetFetchedSessionsForTests()
	table.clear(byConfigKey)
	table.clear(currentUserIdsByConfigKey)
end
return memo