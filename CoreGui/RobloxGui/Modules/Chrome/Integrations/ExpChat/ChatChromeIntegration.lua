local Chrome = script:FindFirstAncestor("Chrome")

local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local TextChatService = game:GetService("TextChatService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Chat = game:GetService("Chat")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local ChromeIntegrationUtils = require(Chrome.Integrations.ChromeIntegrationUtils)
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local FocusSelectExpChat = require(Chrome.ChromeShared.Utility.FocusSelectExpChat)
local ViewportUtil = require(Chrome.ChromeShared.Service.ViewportUtil)
local MappedSignal = ChromeUtils.MappedSignal
local gameSettings = UserSettings().GameSettings
local GuiService = game:GetService("GuiService")
local gamepadUtils = require(CorePackages.Workspace.Packages.InputUi).Gamepad.GamepadUtils
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local default = require(script.Parent.ChatIconVisibleSignals).default
local SignalsUtils = require(CorePackages.Workspace.Packages.SignalsUtils)
local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local UnibarStyle = Chrome2.UnibarStyle

local FFlagTokenizeUnibarConstantsWithStyleProvider = require(Chrome.ChromeShared.Flags).FFlagTokenizeUnibarConstantsWithStyleProvider
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local FFlagDebugDisableExperienceChatMain = require(RobloxGui.Modules.Flags.FFlagDebugDisableExperienceChatMain)
if FFlagDebugDisableExperienceChatMain then
	return nil
end

local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)
local focusNavigationStore = ExpChat.Stores.GetFocusNavigationStore(false)
local GetMessagesStore = ExpChat.Stores.GetMessagesStore
local shouldSkipHistoricalMessage = ExpChat.shouldSkipHistoricalMessage
local isHistoricalMessage = ExpChat.isHistoricalMessage
local shouldSuppressUnreadForTabMetadata = ExpChat.shouldSuppressUnreadForTabMetadata

local GetFriendsChatIconUnreadStore = require(CorePackages.Workspace.Packages.FriendsChat.GetFriendsChatIconUnreadStore)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagExpChatWindowSyncUnibar = SharedFlags.FFlagExpChatWindowSyncUnibar
local FFlagExpChatInitializeWindowFromGameSettings = SharedFlags.FFlagExpChatInitializeWindowFromGameSettings
local FFlagRemoveFriendsChatUnibarEntrypoints = SharedFlags.FFlagRemoveFriendsChatUnibarEntrypoints
local FFlagExpChatCanShowFriendsTab = SharedFlags.FFlagExpChatCanShowFriendsTab
local FFlagSideSheetHeaderChatIcon = SharedFlags.FFlagSideSheetHeaderChatIcon
local FFlagExpChatHistoricalMessagesUnibarUnread = SharedFlags.FFlagExpChatHistoricalMessagesUnibarUnread
local FFlagExpChatHistoricalUnreadExcludeLocalUser = SharedFlags.FFlagExpChatHistoricalUnreadExcludeLocalUser
local FFlagExpChatContinuousListeningChatIconDot = SharedFlags.FFlagExpChatContinuousListeningChatIconDot
local RedDot = if FFlagExpChatContinuousListeningChatIconDot then require(Chrome.Integrations.RedDot) else nil

local getDictationStateStore =
	if FFlagExpChatContinuousListeningChatIconDot then ExpChat.Stores.GetDictationStateStore else nil

local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)

local ChatSelector = require(RobloxGui.Modules.ChatSelector)
local getExperienceChatVisualConfig = require(CorePackages.Workspace.Packages.ExpChat).getExperienceChatVisualConfig
local ExpChatShared = require(CorePackages.Workspace.Packages.ExpChatShared)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local shouldRenderTextChannelInDefaultWindow = ExpChatShared.shouldRenderTextChannelInDefaultWindow
local getTextChannelDisplayMode = ExpChatShared.getTextChannelDisplayMode

local defineFastFlag = game:DefineFastFlag("ExpChatSuppressWelcomeMessageUnibarUnread", false)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local InExperienceUIVRIXP = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).InExperienceUIVRIXP
local ExpChatPerfTracker = ExpChat.ExpChatPerfTracker
local ExpChatJoinIntent = require(CorePackages.Workspace.Packages.ExpChatJoinIntent)
local FStringOpenChatOnJoinNotificationTypes = ExpChatJoinIntent.FStringOpenChatOnJoinNotificationTypes

local sum = 0

local visible

if FFlagExpChatInitializeWindowFromGameSettings then
	visible = gameSettings.ChatVisible
	ChatSelector:SetVisible(visible)
else
	visible = ChatSelector:GetVisibility()
end
local result

local VisibilityStateChanged = ChatSelector.VisibilityStateChanged

local historicalWindowMessageCount = 0
local flag = false

local function readHistoricalWindowMessageCount(p) -- 3 equivalent calls inferred from this helper
	local messagesStore = GetMessagesStore(p)

	local count
	if FFlagExpChatHistoricalUnreadExcludeLocalUser then
		count = messagesStore.getHistoricalWindowUnreadCount
	else
		count = messagesStore.getHistoricalWindowMessageCount
	end
	return if count then count(p) else 0
end

local function getHistoricalUnreadCount() -- 1 equivalent call inferred from this helper
	local historicalWindowMessageCount2 = readHistoricalWindowMessageCount(false) -- inferred equivalent call
	historicalWindowMessageCount = math.min(historicalWindowMessageCount, historicalWindowMessageCount2)
	return historicalWindowMessageCount2 - historicalWindowMessageCount
end

local function acknowledgeHistoricalMessages() -- 2 equivalent calls inferred from this helper
	historicalWindowMessageCount = readHistoricalWindowMessageCount(false) -- inferred equivalent call
end

local function updateUnreadNotification()
	if not result.notification then
		return
	end

	local historicalUnreadCount
	if FFlagExpChatHistoricalMessagesUnibarUnread then
		historicalUnreadCount = getHistoricalUnreadCount() -- inferred equivalent call
	else
		historicalUnreadCount = 0
	end

	local unreadCountToDisplay = GetFriendsChatIconUnreadStore(false).getUnreadCountToDisplay(false)
	local sum2 = sum + unreadCountToDisplay + historicalUnreadCount
	if visible or sum2 == 0 then
		result.notification:clear()
	else
		result.notification:fireCount(sum2)
	end
end

local function localUserCanChat() -- 1 equivalent call inferred from this helper
	if not RunService:IsStudio() then
		local success, result = pcall(function()
			return Chat:CanUserChatAsync(Players.LocalPlayer and Players.LocalPlayer.UserId or 0)
		end)
		return success and result
	end
	return true
end

if not FFlagExpChatWindowSyncUnibar then
	VisibilityStateChanged:connect(function(visibleViaChatSelector)
		default.setVisibleViaChatSelector(visibleViaChatSelector)
	end)

	local chatWindowToggled = ChatSelector.ChatWindowToggled
	chatWindowToggled:connect(function(visibleViaChatSelector)
		default.setVisibleViaChatSelector(visibleViaChatSelector)
	end)
end

if FFlagExpChatWindowSyncUnibar then
	gameSettings:GetPropertyChangedSignal("ChatVisible"):Connect(function()
		default.setGameSettingsChatVisible(gameSettings.ChatVisible)
	end)
	default.setGameSettingsChatVisible(gameSettings.ChatVisible)
end

local mappedSignal = MappedSignal.new(VisibilityStateChanged, function()
	return visible
end, function()
	local visibility = ChatSelector.GetVisibility()

	if not GuiService.MenuIsOpen then
		gameSettings.ChatVisible = visibility
	end

	visible = visibility
	flag = true
	if visibility then
		sum = 0
		if FFlagExpChatHistoricalMessagesUnibarUnread then
			acknowledgeHistoricalMessages() -- inferred equivalent call
		end

		GetFriendsChatIconUnreadStore(false).clearDisplayCount()
	end
	updateUnreadNotification()
end)

local function hideAppChat() -- 2 equivalent calls inferred from this helper
	if not InExperienceAppChatModal:getVisible() then
		return
	end

	InExperienceAppChatModal.default:setVisible(false)
end

local function revealChat() -- 3 equivalent calls inferred from this helper
	hideAppChat() -- inferred equivalent call

	ChatSelector:SetVisible(true)

	if FFlagEnableConsoleExpControls then
		FocusSelectExpChat(result.id)
	end
end

local function isChatOpenAvailable(): boolean -- 2 equivalent calls inferred from this helper
	return result.availability:get() ~= Service.AvailabilitySignal.Unavailable
end

local function isSpatialDirectOpen() -- 2 equivalent calls inferred from this helper
	return isInExperienceUIVREnabled and isSpatial() and not InExperienceUIVRIXP:isMovePanelToCenter()
end

local function ensureOpenChat(callback)
	if visible then
		hideAppChat() -- inferred equivalent call
	elseif isSpatialDirectOpen() then -- inferred equivalent call
		revealChat() -- inferred equivalent call
	else
		ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
			if callback() and isChatOpenAvailable() then -- inferred equivalent call
				revealChat() -- inferred equivalent call
			end
		end)
	end
end

result = Service:register({
	id = "chat",
	label = "CoreScripts.TopBar.Chat",

	sideSheetPlacement = if FFlagSideSheetHeaderChatIcon or FFlagRemoveFriendsChatUnibarEntrypoints and FFlagExpChatCanShowFriendsTab
		then SideSheetPlacement.Unibar
		else SideSheetPlacement.None,
	activated = function(_)
		if visible then
			ChatSelector:SetVisible(false)
		else
			ExpChatPerfTracker.start(ExpChatPerfTracker.Events.ChatWindowMountTTI, {})
			if isSpatialDirectOpen() then -- inferred equivalent call
				ChatSelector:SetVisible(true)
			else
				ChromeIntegrationUtils.dismissRobloxMenuAndRun(function()
					revealChat() -- inferred equivalent call
				end)
			end
		end
	end,
	isActivated = mappedSignal,
	selected = if FFlagEnableConsoleExpControls
		then function(p)
			local connection
			local inputChangedConnection
			local inputBeganConnection

			connection = Service:selectedItem():connect(function(id)
				assert(id ~= p.id, "Expected selectedId to not be self.id on selection")

				connection:disconnect()

				inputChangedConnection:Disconnect()
				inputBeganConnection:Disconnect()
			end)

			inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
				if
					input.KeyCode == Enum.KeyCode.Thumbstick1
					and gamepadUtils.mapPositionToDirection(Vector2.new(input.Position.X, input.Position.Y)) == Enum.KeyCode.Down
				then
					FocusSelectExpChat(result.id)
				end
			end)

			inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
				local keyCode = input.KeyCode
				if keyCode == Enum.KeyCode.DPadDown or keyCode == Enum.KeyCode.Down then
					FocusSelectExpChat(result.id)
				end
			end)
		end
		else nil,

	components = {
		Icon = function(_)
			local experienceChatVisualConfig = getExperienceChatVisualConfig()
			local icon = CommonIcon(
				experienceChatVisualConfig.icon.off,
				experienceChatVisualConfig.icon.on,
				mappedSignal
			)
			if not FFlagExpChatContinuousListeningChatIconDot then
				return icon
			end

			local ICON_SIZE
			if FFlagTokenizeUnibarConstantsWithStyleProvider then
				ICON_SIZE = UnibarStyle.use().ICON_SIZE
			else
				ICON_SIZE = Constants.ICON_SIZE
			end
			local visible = SignalsReact.useSignalState(getDictationStateStore(false).getIsListening)

			return React.createElement("Frame", {
				Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE),
				BackgroundTransparency = 1,
			}, {
				Icon = icon,
				ListeningDot = React.createElement(RedDot, {
					position = UDim2.new(1, -7, 1, -7),
					visible = visible,
				}),
			})
		end,
	},
})

result.chatOpenCapability = {
	isAvailable = isChatOpenAvailable,
	ensureOpenChat = ensureOpenChat,
}

SignalsUtils.createDetachedEffect(function(p)
	local isChatIconVisible = default.getIsChatIconVisible(p)

	if isChatIconVisible then
		result.availability:available()
	else
		result.availability:unavailable()
	end

	if FFlagExpChatWindowSyncUnibar then
		local isChatWindowVisible = default.getIsChatWindowVisible(p)

		ExpChat.Events.ChatTopBarButtonActivated(isChatWindowVisible)
	end
end)

ChromeUtils.setCoreGuiAvailability(result, Enum.CoreGuiType.Chat, function(coreGuiEnabled)
	default.setCoreGuiEnabled(coreGuiEnabled)
end)

if FFlagEnableConsoleExpControls then
	SignalsUtils.createDetachedEffect(function(p)
		local chatInputBarFocused = focusNavigationStore.getChatInputBarFocused(p)
		if chatInputBarFocused then
			Service:setShortcutBar(Constants.UNIBAR_SHORTCUTBAR_ID)
		else
			Service:setShortcutBar(nil)
		end
	end)
end

SignalsUtils.createDetachedEffect(function(p)
	GetFriendsChatIconUnreadStore(p).getUnreadCountToDisplay(p)
	updateUnreadNotification()
end)

if FFlagExpChatHistoricalMessagesUnibarUnread then
	SignalsUtils.createDetachedEffect(function(p)
		readHistoricalWindowMessageCount(p) -- inferred equivalent call
		if flag and visible then
			acknowledgeHistoricalMessages() -- inferred equivalent call
		end
		updateUnreadNotification()
	end)
end

local function shouldIgnoreUnreadForMessage(p) -- 2 equivalent calls inferred from this helper
	if FFlagExpChatHistoricalMessagesUnibarUnread and isHistoricalMessage(p) then
		return true
	end
	return p ~= nil and shouldSkipHistoricalMessage(p)
		or defineFastFlag and shouldSuppressUnreadForTabMetadata(p and p.Metadata)
end

TextChatService.MessageReceived:Connect(function(p)
	local textChannelDisplayMode = getTextChannelDisplayMode()
	if not shouldRenderTextChannelInDefaultWindow(p.TextChannel, textChannelDisplayMode) then
		return
	elseif shouldIgnoreUnreadForMessage(p) then -- inferred equivalent call
		return
	end
	if not visible then
		sum += 1
		updateUnreadNotification()
	end
end)

if GetFFlagTextChatEnableUniverseChatTabs() then
	TextChatService.UniverseChatMessageReceived:Connect(function(p)
		if shouldIgnoreUnreadForMessage(p) then -- inferred equivalent call
			return
		end
		if not visible then
			sum += 1
			updateUnreadNotification()
		end
	end)
end

local lastValue = 0
ChatSelector.MessagesChanged:connect(function(p: number)
	if not visible then
		sum += p - lastValue
		updateUnreadNotification()
	end
	lastValue = p
end)

if not FFlagExpChatWindowSyncUnibar then
	ChatSelector.ChatActiveChanged:connect(function(chatActiveCalledByDeveloper: boolean)
		default.setChatActiveCalledByDeveloper(chatActiveCalledByDeveloper)
	end)
end

local function setChatVisibilityOnLoad() -- 1 equivalent call inferred from this helper
	local chatVisible = gameSettings.ChatVisible
	if ViewportUtil.isSmallTouchScreen() then
		chatVisible = false
	end
	visible = chatVisible
	ChatSelector:SetVisible(chatVisible)
end

if FStringOpenChatOnJoinNotificationTypes ~= "" then
	require(CorePackages.Workspace.Packages.NotificationsCommon).DeeplinkTapListeners.connect(
		ExpChatJoinIntent.handleDeeplinkTap
	)
end

local function openChatForJoinIntent(localUserChat: boolean)
	local result = ExpChatJoinIntent.read(game.PlaceId)
	if result.result == "none" then
		return
	end

	local result2 = result.result
	if result.result == "accepted" then
		if not game:IsLoaded() then
			game.Loaded:Wait()
		end
		local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		if not localUserChat then
			result2 = "cannotChat"
		elseif visible then
			result2 = "alreadyOpen"
		elseif not isChatOpenAvailable() then -- inferred equivalent call
			result2 = "chatUnavailable"
		elseif chatWindowConfiguration and not chatWindowConfiguration.Enabled then
			result2 = "chatWindowDisabled"
		else
			result2 = "opened"
		end
	end
	if result2 == "opened" then
		gameSettings.ChatVisible = true
		visible = true
		ChatSelector:SetVisible(true)
	end

	local intent = result.intent
	ExpChatShared.Analytics.FireClientAnalyticsWithEventName("joinIntentChatOpen", {
		result = result2,
		notificationType = if intent then intent.notificationType else "",
		notificationId = intent and intent.notificationId or "",
		chatTarget = intent and intent.chatTarget or "",
		source = if intent then intent.source else "",
	})
end

coroutine.wrap(function()
	local localPlayer = Players.LocalPlayer
	while not localPlayer do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		localPlayer = Players.LocalPlayer
	end
	local localUserChat = localUserCanChat() -- inferred equivalent call
	default.setLocalUserChat(localUserChat)
	if localUserChat then
		setChatVisibilityOnLoad() -- inferred equivalent call
	end

	if FStringOpenChatOnJoinNotificationTypes ~= "" then
		openChatForJoinIntent(localUserChat)
	end
end)()

function _simulateChat()
	while true do
		task.wait(math.random(1, 15))
		if not visible then
			sum += 1
			updateUnreadNotification()
		end
	end
end

return result