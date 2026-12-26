local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Dictionary = require(parent.llama).Dictionary
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)

local Config = require(ExpChat.Config)
local useInterpolatedClientSettings = require(ExpChat.ClientSettings.useInterpolatedClientSettings)

local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetGlobalChatTooltipStore = require(ExpChat.Stores.GetGlobalChatTooltipStore)
local GetChatTooltipStore = require(ExpChat.Stores.GetChatTooltipStore)

local ui = script:FindFirstAncestor("UI")
local ScrollingView = require(ui.ScrollingView)
local TopBanner = require(ui.TopBanner)
local GlobalChatTooltip = require(ui.GlobalChatTooltip)
local isChatRegionLocked = require(ExpChat.isChatRegionLocked)
local showChatEnabledUI = require(ExpChat.showChatEnabledUI)

local RoactAppExperiment = require(parent.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment
local FStringReportingIXPLayer = require(parent.SharedFlags).FStringReportingIXPLayer
local GetFFlagEnableChatLineReporting = require(parent.SharedFlags).GetFFlagEnableChatLineReporting
local GetFFlagMemoizeChatReportingMenu = require(parent.SharedFlags).GetFFlagMemoizeChatReportingMenu

local getFFlagChatWindowUseCallbackOptimizations = require(ExpChat.Flags.getFFlagChatWindowUseCallbackOptimizations)
local FFlagExpChatEnableV2ChatWindow = require(ExpChat.Flags.FFlagExpChatEnableV2ChatWindow)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatTopBannerForPresetChatAccess = require(ExpChat.Flags.FFlagExpChatTopBannerForPresetChatAccess)
local useIsARButtonVisible = require(ExpChat.useIsARButtonVisible)
local expChatPerfTracker = require(parent.ChatUIPrimitives).Telemetry.ExpChatPerfTracker
local fFlagExpChatPerfTrackerTabName = require(parent.ChatUIPrimitives).Flags.FFlagExpChatPerfTrackerTabName
local FFlagExpChatRewriteInline = require(ExpChat.Flags.FFlagExpChatRewriteInline)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore
local FFlagExpChatRenderHistoricalMessages = require(ExpChat.Flags.FFlagExpChatRenderHistoricalMessages)

local v = {
	LayoutOrder = 1,
	size = UDim2.fromScale(1, 1),
	messages = if FFlagExpChatEnableV2ChatWindow then nil else {},
	transparencyValue = if GetFFlagMemoizeChatReportingMenu()
		then React.createBinding(Config.ChatWindowBackgroundTransparency)
		else Config.ChatWindowBackgroundTransparency,
	textTransparency = React.createBinding(0),
	mutedUserIds = {},
	verifiedUserIds = {},
	showTranslationButton = false,
}

local function fn(p)
	local joined = Dictionary.join(v, p)
	local chatWindowSettings = joined.chatWindowSettings
	local backgroundTransparency = useInterpolatedClientSettings(chatWindowSettings).BackgroundTransparency
	local backgroundColor3 = useInterpolatedClientSettings(chatWindowSettings).BackgroundColor3
	local chatStatus

	local v2

	if FFlagExpChatPresetChatEnabled and FFlagExpChatTopBannerForPresetChatAccess then
		v2 = useIsARButtonVisible()
	else
		local chatStatusStore = GetChatStatusStore(false)
		chatStatus = SignalsReact.useSignalState(chatStatusStore.getChatStatus)
		v2 = showChatEnabledUI(chatStatus)
	end

	local signalState

	if FFlagExpChatUseUnifiedTooltipStore then
		local chatTooltipStore = GetChatTooltipStore(false)
		signalState = SignalsReact.useSignalState(chatTooltipStore.getIsEligible("GlobalChatTooltip"))
	else
		local globalChatTooltipStore = GetGlobalChatTooltipStore(false)
		signalState = SignalsReact.useSignalState(globalChatTooltipStore.getIsGlobalChatTooltipEligible)
	end

	if FFlagExpChatUseUnifiedTooltipStore then
		local setIsChatWindowOpen = GetChatTooltipStore(false).setIsChatWindowOpen
		React.useEffect(function()
			setIsChatWindowOpen(joined.visible)
			return function()
				setIsChatWindowOpen(false)
			end
		end, { joined.visible, setIsChatWindowOpen })
	end

	local result

	if GetFFlagMemoizeChatReportingMenu() and not FFlagExpChatEnableV2ChatWindow then
		local ref = React.useRef(if FFlagExpChatEnableV2ChatWindow then nil else joined.messages)
		React.useEffect(function()
			ref.current = if FFlagExpChatEnableV2ChatWindow then nil else joined.messages
		end, { if FFlagExpChatEnableV2ChatWindow then nil else joined.messages })

		result = React.useCallback(function()
			return ref.current
		end, {})
	end

	if FFlagExpChatEnableV2ChatWindow then
		result = React.useCallback(function()
			local messagesStore = GetMessagesStore(false)
			local v = {
				windowMessagesInOrderByTabId = messagesStore.getWindowMessagesInOrderByTabId(false),
				byMessageId = messagesStore.getByMessageId(false),
				windowMessagesInOrder = messagesStore.getWindowMessagesInOrder(false),
			}

			if not joined.isChannelBarVisible then
				return List.map(v.windowMessagesInOrder, function(key)
					return v.byMessageId[key]
				end)
			end
			if GetFFlagTextChatEnableUniverseChatTabs() then
				local name = joined.selectedChannelName

				if joined.targetTextChannel and v.windowMessagesInOrderByTabId[joined.targetTextChannel.Name] then
					name = joined.targetTextChannel.Name
				end
				if name then
					return List.map(
						v.windowMessagesInOrderByTabId[name] or {},
						function(key)
							return v.byMessageId[key]
						end
					)
				end
			else
				if joined.targetTextChannel then
					return List.map(
						v.windowMessagesInOrderByTabId[joined.targetTextChannel.Name] or {},
						function(key)
							return v.byMessageId[key]
						end
					)
				end
				return {}
			end

			return {}
		end, {
			joined.isChannelBarVisible,
			joined.targetTextChannel,
			if GetFFlagTextChatEnableUniverseChatTabs() then joined.selectedChannelName else nil,
		})
	end

	local userExperiment = if GetFFlagEnableChatLineReporting()
		then useUserExperiment({ FStringReportingIXPLayer }, function(fStringReportingIXPLayers)
			local fStringReportingIXPLayer = fStringReportingIXPLayers[FStringReportingIXPLayer] or {}
			return fStringReportingIXPLayer.EnableChatLineReporting
		end)
		else false

	local callback = React.useCallback(function(p, value)
		if type(value) == "number" then
			return joined.transparencyValue
		end

		return value:map(function(value: number)
			return p + value * (1 - p)
		end)
	end, if getFFlagChatWindowUseCallbackOptimizations() then { joined.transparencyValue } else nil)

	local onTextMessageLabelButtonActivated = React.useCallback(
		function(p)
			joined.resetTargetChannel()

			local userId = tonumber(p.userId)
			if userId then
				joined.activateWhisperMode(userId)
			end
		end,
		if getFFlagChatWindowUseCallbackOptimizations() then { joined.resetTargetChannel, joined.activateWhisperMode } else nil
	)

	local selectedChannelName = joined.selectedChannelName or "UNKNOWN_TAB"
	local v3 = if fFlagExpChatPerfTrackerTabName then { tabName = selectedChannelName } else nil
	React.useEffect(function()
		expChatPerfTracker.finish(expChatPerfTracker.Events.ChatWindowMountTTI, {}, v3)
		return function()
			expChatPerfTracker.cancelAll()
		end
	end, {})
	React.useEffect(function()
		expChatPerfTracker.finish(expChatPerfTracker.Events.ChatWindowTabSwitchTTI, {
			tabId = selectedChannelName,
		}, v3)
	end, { selectedChannelName })

	local v4 = {}
	if FFlagExpChatEnableV2ChatWindow then
		v4 = {
			showTranslationButton = joined.showTranslationButton,
			chatWindowSettings = joined.chatWindowSettings,
			textTransparency = joined.textTransparency,
			onTextMessageLabelButtonActivated = onTextMessageLabelButtonActivated,
			isSpatialUIEnabled = joined.isSpatialUIEnabled,
			chatWindowTransparencyBindable = if FFlagExpChatRewriteInline then joined.transparencyValue else nil,
			visible = joined.visible,
			selectedChannelName = if GetFFlagTextChatEnableUniverseChatTabs() then joined.selectedChannelName else nil,
			historicalMessageCountSignal = if FFlagExpChatRenderHistoricalMessages
				then GetMessagesStore(false).getHistoricalWindowMessageCount
				else nil,
		}
	end

	v4.messageComponentsSignal = joined.messageComponentsSignal

	local visible = joined.textTransparency:map(function(value: number)
		return value < Config.ChatWindowMessageHideRootFadeThreshold
	end)

	local disableLineReporting = joined.disableLineReporting

	local topBanner
	if not disableLineReporting and not isChatRegionLocked() and v2 and userExperiment then
		topBanner = React.createElement(TopBanner, {
			backgroundColor3 = backgroundColor3,
			backgroundTransparency = backgroundTransparency,
			iconTransparency = if GetFFlagMemoizeChatReportingMenu()
				then joined.transparencyValue
				else callback(backgroundTransparency, joined.transparencyValue),
			onFocus = joined.onFocus,
			onUnfocus = joined.onUnfocus,
			getMessages = if GetFFlagMemoizeChatReportingMenu() then result else nil,
			messages = if not GetFFlagMemoizeChatReportingMenu() then joined.messages else nil,
		})
	end

	local scrollingView = React.createElement(
		ScrollingView,
		Dictionary.join({
			size = joined.size,
			isChannelBarVisible = joined.isChannelBarVisible,
			scrollResetKey = joined.scrollResetKey,
			scrollToTopOnReset = joined.scrollToTopOnReset,
			onCanvasPositionChanged = joined.onCanvasPositionChanged,
			contentTopPadding = joined.contentTopPadding,
		}, v4)
	)

	return React.createElement("Frame", {
		BackgroundColor3 = backgroundColor3,
		BorderSizePixel = 0,
		LayoutOrder = joined.LayoutOrder,
		Size = joined.size,
		Visible = joined.visible,
		BackgroundTransparency =
			if joined.suppressBackground then 1 else callback(backgroundTransparency, joined.transparencyValue),
		[React.Change.AbsoluteSize] = if getFFlagChatWindowUseCallbackOptimizations()
			then React.useCallback(function(p)
				local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
				if chatWindowConfiguration and joined.onAbsoluteSizeChanged then
					joined.onAbsoluteSizeChanged(p, chatWindowConfiguration)
				end
			end, { TextChatService, joined.onAbsoluteSizeChanged })
			else function(p)
				local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
				if chatWindowConfiguration and joined.onAbsoluteSizeChanged then
					joined.onAbsoluteSizeChanged(p, chatWindowConfiguration)
				end
			end,
		[React.Change.AbsolutePosition] = if getFFlagChatWindowUseCallbackOptimizations()
			then React.useCallback(function(p)
				local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
				if chatWindowConfiguration and joined.onAbsoluteSizeChanged then
					joined.onAbsolutePositionChanged(p, chatWindowConfiguration)
				end
			end, { TextChatService, joined.onAbsolutePositionChanged })
			else function(p)
				local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
				if chatWindowConfiguration and joined.onAbsoluteSizeChanged then
					joined.onAbsolutePositionChanged(p, chatWindowConfiguration)
				end
			end,
	}, {
		hoverLayer = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			[React.Event.MouseEnter] = joined.onHovered,
			[React.Event.MouseLeave] = joined.onUnhovered,
		}),
		uiSizeConstraint = React.createElement("UISizeConstraint", {
			MaxSize = if joined.isSpatialUIEnabled
				then Vector2.new(math.huge, 400)
				else Vector2.new(Config.ChatWindowMaxWidth, Config.ChatWindowMaxHeight),
		}),
		contentFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = visible,
		}, {
			TopBanner = topBanner,
			scrollingView = scrollingView,
		}),
		GlobalChatTooltip = if signalState
			then React.createElement(GlobalChatTooltip, {
				visible = joined.visible,
				targetTextChannel = joined.targetTextChannel,
				chatStatus = chatStatus,
			})
			else nil,
	})
end

return (React.memo(fn))