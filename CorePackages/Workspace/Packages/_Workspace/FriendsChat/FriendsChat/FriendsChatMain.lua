local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Foundation = require(parent.Foundation)
local EnumScreens = require(parent.AppChat.EnumScreens)
local GetChatModerationStatusDataHydration = require(parent.AppChat.GetChatModerationStatusDataHydration)
local InExperienceAppChatModal = require(parent.AppChat.InExperienceAppChatModal)
local IXPNavigationUtils = require(parent.AppChat.IXPNavigationUtils)

local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Localization = require(parent.RobloxAppLocales).Localization

local useChatWindowSettings = require(parent.ExpChatIntegration.useChatWindowSettings)

local AppTelemetryLayer = require(parent.AppChat.AppTelemetryLayer)
local ChatPlacementContext = require(parent.AppChat.ChatPlacementContext)
local ChatSessionRefCount = require(parent.AppChat.ChatSessionRefCount)
local useAppChatUpdateSession = require(parent.AppChat.useAppChatUpdateSession)
local useGetAndSetRef = require(parent.AppChat.useGetAndSetRef)
local usePartyChatReactiveFeatureRestriction = require(parent.AppChat.usePartyChatReactiveFeatureRestriction)
local SocialCommon = require(parent.SocialCommon)

local FriendsChatTabName = require(script.Parent.FriendsChatTabName)
local ConversationList = require(script.Parent.ConversationList)
local FriendsChatConversationWindow = require(script.Parent.ConversationWindow.FriendsChatConversationWindow)
local GetFriendsChatNavigationStore = require(script.Parent.Stores.GetFriendsChatNavigationStore)
local GetFriendsChatRealtimeStore = require(script.Parent.Stores.GetFriendsChatRealtimeStore)
local useFriendsChatVisibilityTelemetry = require(script.Parent.Telemetry.App.useFriendsChatVisibilityTelemetry)

local FriendsChatLandingTelemetryProviders = require(script.Parent.Telemetry.ChatLanding.FriendsChatLandingTelemetryProviders)

local FriendsChatConversationTelemetryProviders = require(script.Parent.Telemetry.ChatConversation.FriendsChatConversationTelemetryProviders)

local expChatPerfTracker = require(parent.ChatUIPrimitives).Telemetry.ExpChatPerfTracker

local SharedFlags = require(parent.SharedFlags)
local FFlagAppChatReactiveFeatureRestrictions = SharedFlags.FFlagAppChatReactiveFeatureRestrictions
local FFlagFriendsChatConversationListFocusNav = SharedFlags.FFlagFriendsChatConversationListFocusNav

local FFlagFriendsChatFocusInputOnConversationActivated = require(script.Parent.Flags.FFlagFriendsChatFocusInputOnConversationActivated)
local FFlagFriendsChatIxpScreenExposure = require(script.Parent.Flags.FFlagFriendsChatIxpScreenExposure)
local FStringFriendsChatLandingPageIxpLayer = require(script.Parent.Flags.FStringFriendsChatLandingPageIxpLayer)

local FStringFriendsChatConversationPageIxpLayer = require(script.Parent.Flags.FStringFriendsChatConversationPageIxpLayer)
local FFlagFriendsChatIxpParallelScreenLayers = require(script.Parent.Flags.FFlagFriendsChatIxpParallelScreenLayers)

local FStringFriendsChatLandingConversationRowsIxpLayer = require(script.Parent.Flags.FStringFriendsChatLandingConversationRowsIxpLayer)

local FStringFriendsChatLandingConversationListIxpLayer = require(script.Parent.Flags.FStringFriendsChatLandingConversationListIxpLayer)

local FStringFriendsChatLandingPerformanceIxpLayer = require(script.Parent.Flags.FStringFriendsChatLandingPerformanceIxpLayer)

local FStringFriendsChatConversationComposerIxpLayer = require(script.Parent.Flags.FStringFriendsChatConversationComposerIxpLayer)

local FStringFriendsChatConversationMessagesIxpLayer = require(script.Parent.Flags.FStringFriendsChatConversationMessagesIxpLayer)

local FStringFriendsChatConversationPerformanceIxpLayer = require(script.Parent.Flags.FStringFriendsChatConversationPerformanceIxpLayer)

local exposureHandler = IXPNavigationUtils.createExposureHandler(FStringFriendsChatLandingPageIxpLayer)
local exposureHandler2 = IXPNavigationUtils.createExposureHandler(FStringFriendsChatConversationPageIxpLayer)

local v = if FFlagFriendsChatIxpParallelScreenLayers
	then {
		IXPNavigationUtils.createExposureHandler(FStringFriendsChatLandingConversationRowsIxpLayer),
		IXPNavigationUtils.createExposureHandler(FStringFriendsChatLandingConversationListIxpLayer),
		IXPNavigationUtils.createExposureHandler(FStringFriendsChatLandingPerformanceIxpLayer),
	}
	else {}

local v2 = if FFlagFriendsChatIxpParallelScreenLayers
	then {
		IXPNavigationUtils.createExposureHandler(FStringFriendsChatConversationComposerIxpLayer),
		IXPNavigationUtils.createExposureHandler(FStringFriendsChatConversationMessagesIxpLayer),
		IXPNavigationUtils.createExposureHandler(FStringFriendsChatConversationPerformanceIxpLayer),
	}
	else {}

local function FriendsChatMainContent(props)
	useFriendsChatVisibilityTelemetry()

	local chatWindowSettings = useChatWindowSettings()
	local result = React.useMemo(function()
		return {
			BackgroundColor3 = chatWindowSettings.ChatWindowBackgroundColor3,
			BackgroundTransparency = chatWindowSettings.ChatWindowBackgroundTransparency,
		}
	end, { chatWindowSettings })

	local chatModerationStatusDataHydration = GetChatModerationStatusDataHydration(false)
	local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
	local friendsChatRealtimeStore = GetFriendsChatRealtimeStore(false)

	local focusNavigation
	if FFlagFriendsChatConversationListFocusNav then
		focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
	end
	if FFlagAppChatReactiveFeatureRestrictions then
		usePartyChatReactiveFeatureRestriction(true)
	end
	React.useEffect(function()
		friendsChatRealtimeStore.markFriendsTabEntered()
	end, { friendsChatRealtimeStore })
	React.useEffect(function()
		if not FFlagAppChatReactiveFeatureRestrictions then
			chatModerationStatusDataHydration.getUserStatus()
		end
	end, { chatModerationStatusDataHydration })

	React.useEffect(function()
		expChatPerfTracker.finish(expChatPerfTracker.Events.ChatWindowMountTTI, {}, { tabName = FriendsChatTabName })
		return function()
			expChatPerfTracker.cancelAll()
		end
	end, {})
	React.useEffect(function()
		expChatPerfTracker.finish(expChatPerfTracker.Events.ChatWindowTabSwitchTTI, {
			tabId = FriendsChatTabName,
		}, { tabName = FriendsChatTabName })
	end, {})

	local signalState = SignalsReact.useSignalState(friendsChatNavigationStore.getEffectiveConversationId)
	if FFlagFriendsChatIxpScreenExposure then
		local current = signalState ~= nil

		local ref = React.useRef(nil)

		if ref.current ~= current then
			ref.current = current

			pcall(if current then exposureHandler2 else exposureHandler)
			if FFlagFriendsChatIxpParallelScreenLayers then
				local v3 = if current then v2 else v
				for _, callback in v3 do
					pcall(callback)
				end
			end
		end
	end

	local propsChatWindowSettings = props.chatWindowSettings or result
	local parentLayoutOrder = props.parentLayoutOrder or 1
	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then tostring(localPlayer.UserId) else nil
	local localization = React.useMemo(function()
		return Localization.new(LocalizationService.RobloxLocaleId)
	end, {})

	React.useEffect(function()
		friendsChatRealtimeStore.setActiveConversationId(signalState)
		return function()
			friendsChatRealtimeStore.setActiveConversationId(nil)
		end
	end, { friendsChatRealtimeStore, signalState })

	local callback
	if FFlagFriendsChatConversationListFocusNav then
		callback = React.useCallback(function()
			return focusNavigation ~= nil and focusNavigation.focusedGuiObject:getValue() ~= nil
		end, { focusNavigation })
	end

	local onConversationActivated = React.useCallback(function(selectedConversationId: string)
		if
			FFlagFriendsChatConversationListFocusNav and callback()
			or FFlagFriendsChatFocusInputOnConversationActivated
		then
			friendsChatNavigationStore.requestFocusInputBar()
		end

		friendsChatNavigationStore.setSelectedConversationId(selectedConversationId)
	end, { friendsChatNavigationStore, callback })

	local onBack = React.useCallback(function()
		if FFlagFriendsChatConversationListFocusNav and callback() then
			friendsChatNavigationStore.requestFocusConversationList()
		end
		friendsChatNavigationStore.setSelectedConversationId(nil)
	end, { friendsChatNavigationStore, callback })

	local onOpenDetails = React.useCallback(function(conversationId: string)
		ChatSessionRefCount.reserve()
		InExperienceAppChatModal.default:openToScreen({
			screen = EnumScreens.ChatDetails,
			params = {
				conversationId = conversationId,
				rooted = true,
				entryPoint = SocialCommon.Enums.ChatEntryPointNames.ExperienceChatTabBar,
			},
		})
	end, {})

	local onFriendPlaceholderConversationCreated = React.useCallback(function(selectedConversationId: string)
		friendsChatNavigationStore.setSelectedConversationId(selectedConversationId)
	end, { friendsChatNavigationStore })

	local content
	if signalState == nil then
		content = React.createElement(FriendsChatLandingTelemetryProviders, nil, {
			ConversationList = React.createElement(ConversationList, {
				LayoutOrder = parentLayoutOrder,
				chatWindowSettings = propsChatWindowSettings,
				transparencyValue = props.transparencyValue,
				textTransparency = props.textTransparency,
				isSpatialUIEnabled = props.isSpatialUIEnabled,
				onHovered = props.onHovered,
				onUnhovered = props.onUnhovered,
				onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
				onAbsolutePositionChanged = props.onAbsolutePositionChanged,
				onConversationActivated = onConversationActivated,
				localUserId = userId,
			}),
		})
	else
		content = React.createElement(FriendsChatConversationTelemetryProviders, {
			conversationId = signalState,
		}, {
			ConversationWindow = React.createElement(FriendsChatConversationWindow, {
				conversationId = signalState,
				parentLayoutOrder = parentLayoutOrder,
				chatWindowSettings = propsChatWindowSettings,
				transparencyValue = props.transparencyValue,
				textTransparency = props.textTransparency,
				isSpatialUIEnabled = props.isSpatialUIEnabled,
				isChannelBarVisible = props.isChannelBarVisible,
				onHovered = props.onHovered,
				onUnhovered = props.onUnhovered,
				onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
				onAbsolutePositionChanged = props.onAbsolutePositionChanged,
				onBack = onBack,
				onOpenDetails = onOpenDetails,
				onFriendPlaceholderConversationCreated = onFriendPlaceholderConversationCreated,
			}),
		})
	end

	return React.createElement(LocalizationProvider, { localization = localization }, {
		Content = React.createElement(Foundation.FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
		}, {
			Content = content,
		}),
	})
end

local function FriendsChatMain(props)
	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then tostring(localPlayer.UserId) else "unknown"
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local playSessionId = RbxAnalyticsService:GetPlaySessionId()

	useAppChatUpdateSession()

	local result = React.useMemo(function()
		return {
			context = "platformChat",
			locale = robloxLocaleId,
			entryPoint = SocialCommon.Enums.ChatEntryPointNames.ExperienceChatTabBar,
			userId = userId,
			placement = ChatPlacementContext.Enum.InExperienceFriendsTab,
			playSessionId = playSessionId,
			currentSquadId = nil,
		}
	end, { robloxLocaleId, userId, playSessionId })

	local getAndSetRef, fn = useGetAndSetRef(result)
	React.useEffect(function()
		fn(result)
	end, { result, fn })

	return React.createElement(AppTelemetryLayer.Provider, { value = getAndSetRef }, {
		Content = React.createElement(FriendsChatMainContent, props),
	})
end

return FriendsChatMain