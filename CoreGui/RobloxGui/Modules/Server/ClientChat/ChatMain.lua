local ChatMain = {}
ChatMain.Visible = nil
ChatMain.IsCoreGuiEnabled = nil
ChatMain.TopbarEnabled = nil
ChatMain.VisibilityStateChanged = nil

local v = false

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserHandleFriendJoinNotifierOnClient")
end)
if success then
	v = result
end

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)
local v2 = success2 and result2

local success3, result3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserAddBetterConsoleCheckForLegacyChat")
end)
local v3 = success3 and result3

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Chat = game:GetService("Chat")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")

local DefaultChatSystemChatEvents = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")
local defaultChatSystemChatEvents = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
local MessageCreatorModules = ClientChatModules:WaitForChild("MessageCreatorModules")
local Util = require(MessageCreatorModules:WaitForChild("Util"))

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)
if ChatLocalization == nil then
	ChatLocalization = {}
	function ChatLocalization:Get(_, p)
		return p
	end
end

local v4
if v2 then
	v4 = script:FindFirstChild("ChatTranslationEnabled")
	if v4 == nil then
		local childAddedConnection
		childAddedConnection = script.ChildAdded:Connect(function(child)
			if child.Name == "ChatTranslationEnabled" then
				v4 = child

				childAddedConnection:Disconnect()
			end
		end)
	end
end

local count = 10
local byName = {
	OnNewMessage = "RemoteEvent",
	OnMessageDoneFiltering = "RemoteEvent",
	OnNewSystemMessage = "RemoteEvent",
	OnChannelJoined = "RemoteEvent",
	OnChannelLeft = "RemoteEvent",
	OnMuted = "RemoteEvent",
	OnUnmuted = "RemoteEvent",
	OnMainChannelSet = "RemoteEvent",
	SayMessageRequest = "RemoteEvent",
	GetInitDataRequest = "RemoteFunction",
}

local childrenByName = {}

local bindableEvent = Instance.new("BindableEvent")

function TryRemoveChildWithVerifyingIsCorrectType(child)
	if byName[child.Name] and child:IsA(byName[child.Name]) then
		byName[child.Name] = nil
		childrenByName[child.Name] = child
		count -= 1
	end
end

for _, child in pairs(defaultChatSystemChatEvents:GetChildren()) do
	TryRemoveChildWithVerifyingIsCorrectType(child)
end

if count > 0 then
	local childAddedConnection = defaultChatSystemChatEvents.ChildAdded:connect(function(child)
		TryRemoveChildWithVerifyingIsCorrectType(child)
		if count < 1 then
			bindableEvent:Fire()
		end
	end)

	bindableEvent.Event:wait()
	childAddedConnection:disconnect()

	bindableEvent:Destroy()
end

local UserInputService = game:GetService("UserInputService")
local RunService2 = game:GetService("RunService")

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

while not localPlayer do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local isStudio = true

local screenGuiDisplayOrder = 6
if ChatSettings.ScreenGuiDisplayOrder ~= nil then
	screenGuiDisplayOrder = ChatSettings.ScreenGuiDisplayOrder
end

local playerGui = localPlayer:WaitForChild("PlayerGui")
local chat = Instance.new("ScreenGui")
chat.Name = "Chat"
chat.ResetOnSpawn = false
chat.DisplayOrder = screenGuiDisplayOrder
chat.Parent = playerGui

if v3 and game:GetService("GuiService"):IsTenFootInterface() then
	chat.Enabled = false
end

local done = false

local script = script

local ChatWindow = require(script:WaitForChild("ChatWindow"))
local ChatBar = require(script:WaitForChild("ChatBar"))
local ChannelsBar = require(script:WaitForChild("ChannelsBar"))
require(script:WaitForChild("MessageLabelCreator"))
local MessageLogDisplay = require(script:WaitForChild("MessageLogDisplay"))
require(script:WaitForChild("ChatChannel"))
local CommandProcessor = require(script:WaitForChild("CommandProcessor"))

local chatWindow = ChatWindow.new()
local channelsBar = ChannelsBar.new()
local messageLogDisplay = MessageLogDisplay.new()
local commandProcessor = CommandProcessor.new()
local chatBar = ChatBar.new(commandProcessor, chatWindow)

chatWindow:CreateGuiObjects(chat)

chatWindow:RegisterChatBar(chatBar)
chatWindow:RegisterChannelsBar(channelsBar)
chatWindow:RegisterMessageLogDisplay(messageLogDisplay)

Util:RegisterChatWindow(chatWindow)

local MessageSender = require(script:WaitForChild("MessageSender"))
MessageSender:RegisterSayMessageFunction(childrenByName.SayMessageRequest)

if UserInputService.TouchEnabled then
	chatBar:SetTextLabelText(ChatLocalization:Get("GameChat_ChatMain_ChatBarTextTouch", "Tap here to chat"))
else
	chatBar:SetTextLabelText(ChatLocalization:Get(
		"GameChat_ChatMain_ChatBarText",
		'To chat click here or press "/" key'
	))
end

spawn(function()
	local CurveUtil = require(script:WaitForChild("CurveUtil"))
	local chatAnimationFPS = ChatSettings.ChatAnimationFPS or 20

	local interval = 1 / chatAnimationFPS
	local lastTime = tick()
	while true do
		local now = tick()
		local elapsed = now - lastTime
		local deltaTimeToTimescale = CurveUtil:DeltaTimeToTimescale(elapsed)

		if deltaTimeToTimescale ~= 0 then
			chatWindow:Update(deltaTimeToTimescale)
		end

		lastTime = now
		wait(interval)
	end
end)

function CheckIfPointIsInSquare(vector, absolutePosition, position): boolean
	return absolutePosition.X <= vector.X
		and vector.X <= position.X
		and absolutePosition.Y <= vector.Y
		and vector.Y <= position.Y
end

local flag = false
local flag2 = false
local lastTime = 0
local lastTime2 = 0

local bindableEvent2 = Instance.new("BindableEvent")
local bindableEvent3 = Instance.new("BindableEvent")
local bindableEvent4 = Instance.new("BindableEvent")

function DoBackgroundFadeIn(p)
	lastTime2 = tick()
	flag = false
	bindableEvent2:Fire()
	chatWindow:FadeInBackground(p or ChatSettings.ChatDefaultFadeDuration)

	local currentChannel = chatWindow:GetCurrentChannel()
	if currentChannel then
		local scroller = messageLogDisplay.Scroller
		scroller.ScrollingEnabled = true
		scroller.ScrollBarThickness = MessageLogDisplay.ScrollBarThickness
	end
end

function DoBackgroundFadeOut(p)
	lastTime2 = tick()
	flag = true
	bindableEvent2:Fire()
	chatWindow:FadeOutBackground(p or ChatSettings.ChatDefaultFadeDuration)

	local currentChannel = chatWindow:GetCurrentChannel()
	if currentChannel then
		local scroller = messageLogDisplay.Scroller
		scroller.ScrollingEnabled = false
		scroller.ScrollBarThickness = 0
	end
end

function DoTextFadeIn(p)
	lastTime = tick()
	flag2 = false
	bindableEvent2:Fire()
	chatWindow:FadeInText((p or ChatSettings.ChatDefaultFadeDuration) * 0)
end

function DoTextFadeOut(p)
	lastTime = tick()
	flag2 = true
	bindableEvent2:Fire()
	chatWindow:FadeOutText(p or ChatSettings.ChatDefaultFadeDuration)
end

function DoFadeInFromNewInformation()
	DoTextFadeIn()
	if ChatSettings.ChatShouldFadeInFromNewInformation then
		DoBackgroundFadeIn()
	end
end

function InstantFadeIn()
	DoBackgroundFadeIn(0)
	DoTextFadeIn(0)
end

function InstantFadeOut()
	DoBackgroundFadeOut(0)
	DoTextFadeOut(0)
end

local v5
function UpdateFadingForMouseState(p)
	v5 = p

	bindableEvent3:Fire()

	if chatBar:IsFocused() then return end

	if p then
		DoBackgroundFadeIn()
		DoTextFadeIn()
	else
		DoBackgroundFadeIn()
	end
end

spawn(function()
	while true do
		RunService2.RenderStepped:wait()

		while v5 or chatBar:IsFocused() do
			if v5 then
				bindableEvent3.Event:wait()
			end
			if chatBar:IsFocused() then
				bindableEvent4.Event:wait()
			end
		end

		if not flag then
			local elapsed = tick() - lastTime2
			if elapsed > ChatSettings.ChatWindowBackgroundFadeOutTime then
				DoBackgroundFadeOut()
			end
		elseif flag2 then
			bindableEvent2.Event:wait()
		else
			local elapsed = tick() - lastTime
			if elapsed > ChatSettings.ChatWindowTextFadeOutTime then
				DoTextFadeOut()
			end
		end
	end
end)

function getClassicChatEnabled()
	if ChatSettings.ClassicChatEnabled ~= nil then
		return ChatSettings.ClassicChatEnabled
	end
	return Players.ClassicChat
end

function getBubbleChatEnabled()
	if ChatSettings.BubbleChatEnabled ~= nil then
		return ChatSettings.BubbleChatEnabled
	end
	return Players.BubbleChat
end

function bubbleChatOnly()
	return not getClassicChatEnabled() and getBubbleChatEnabled()
end

function UpdateMousePosition(vector)
	if
		not (
			ChatMain.Visible
			and ChatMain.IsCoreGuiEnabled
			and (ChatMain.TopbarEnabled or ChatSettings.ChatOnWithTopBarOff)
		)
	then
		return
	end

	if bubbleChatOnly() then
		return
	end

	local absolutePosition = chatWindow.GuiObject.AbsolutePosition
	local absoluteSize = chatWindow.GuiObject.AbsoluteSize

	local result = CheckIfPointIsInSquare(vector, absolutePosition, absolutePosition + absoluteSize)

	if result ~= v5 then
		UpdateFadingForMouseState(result)
	end
end

UserInputService.InputChanged:connect(function(input, _)
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		local vector2 = Vector2.new(input.Position.X, input.Position.Y)
		UpdateMousePosition(vector2)
	end
end)

UserInputService.TouchTap:connect(function(touchPositions, _)
	UpdateMousePosition(touchPositions[1])
end)

UserInputService.TouchMoved:connect(function(p, _)
	local vector2 = Vector2.new(p.Position.X, p.Position.Y)
	UpdateMousePosition(vector2)
end)

UserInputService.Changed:connect(function(kind)
	if kind == "MouseBehavior" and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		local absolutePosition = chatWindow.GuiObject.AbsolutePosition
		local absoluteSize = chatWindow.GuiObject.AbsoluteSize
		local chatAbsoluteSize = chat.AbsoluteSize

		local result = CheckIfPointIsInSquare(chatAbsoluteSize / 2, absolutePosition, absolutePosition + absoluteSize)
		if result then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end
end)

UpdateFadingForMouseState(true)
UpdateFadingForMouseState(false)

local functions = {}

function functions.Signal()
	local functions = {}

	local bindableEvent = Instance.new("BindableEvent")

	local args
	local last

	function functions:fire(...)
		args = { ... }
		last = select("#", ...)
		bindableEvent:Fire()
	end

	function functions:connect(callback)
		if not callback then error("connect(nil)", 2) end
		return bindableEvent.Event:connect(function()
			callback(unpack(args, 1, last))
		end)
	end

	function functions:wait()
		bindableEvent.Event:wait()
		assert(args, "Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")
		return unpack(args, 1, last)
	end

	return functions
end

function SetVisibility(visible)
	chatWindow:SetVisible(visible)
	ChatMain.VisibilityStateChanged:fire(visible)
	ChatMain.Visible = visible

	if ChatMain.IsCoreGuiEnabled then
		if visible then
			InstantFadeIn()
		else
			InstantFadeOut()
		end
	end
end

local DoChatBarFocus

ChatMain.TopbarEnabled = true
ChatMain.MessageCount = 0
ChatMain.Visible = true
ChatMain.IsCoreGuiEnabled = true

function ChatMain:ToggleVisibility()
	SetVisibility(not chatWindow:GetVisible())
end

function ChatMain:SetVisible(visible)
	if chatWindow:GetVisible() ~= visible then
		SetVisibility(visible)
	end
end

function ChatMain:FocusChatBar()
	chatBar:CaptureFocus()
end

function ChatMain:EnterWhisperState(p)
	chatBar:EnterWhisperState(p)
end

function ChatMain:GetVisibility()
	return chatWindow:GetVisible()
end

function ChatMain:GetMessageCount()
	return self.MessageCount
end

function ChatMain:TopbarEnabledChanged(topbarEnabled)
	self.TopbarEnabled = topbarEnabled
	self.CoreGuiEnabled:fire(game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Chat))
end

function ChatMain:IsFocused(_)
	return chatBar:IsFocused()
end

ChatMain.ChatBarFocusChanged = functions.Signal()
ChatMain.VisibilityStateChanged = functions.Signal()
ChatMain.MessagesChanged = functions.Signal()

ChatMain.MessagePosted = functions.Signal()
ChatMain.CoreGuiEnabled = functions.Signal()

ChatMain.ChatMakeSystemMessageEvent = functions.Signal()
ChatMain.ChatWindowPositionEvent = functions.Signal()
ChatMain.ChatWindowSizeEvent = functions.Signal()
ChatMain.ChatBarDisabledEvent = functions.Signal()

function ChatMain:fChatWindowPosition()
	return chatWindow.GuiObject.Position
end

function ChatMain:fChatWindowSize()
	return chatWindow.GuiObject.Size
end

function ChatMain:fChatBarDisabled(): boolean
	return not chatBar:GetEnabled()
end

function ChatMain:SpecialKeyPressed(specialKey, _)
	if specialKey == Enum.SpecialKey.ChatHotkey and isStudio then
		DoChatBarFocus()
	end
end

ChatMain.CoreGuiEnabled:connect(function(p)
	ChatMain.IsCoreGuiEnabled = p

	p = p and (ChatMain.TopbarEnabled or ChatSettings.ChatOnWithTopBarOff)

	chatWindow:SetCoreGuiEnabled(p)

	if p then
		InstantFadeIn()
	else
		chatBar:ReleaseFocus()
		InstantFadeOut()
	end
end)

function trimTrailingSpaces(text)
	local count = #text
	while count > 0 and text:find("^%s", count) do
		count -= 1
	end

	return text:sub(1, count)
end

ChatMain.ChatMakeSystemMessageEvent:connect(function(extraData)
	if extraData.Text and type(extraData.Text) == "string" then
		while not done do
			wait()
		end
		local generalChannelName = ChatSettings.GeneralChannelName
		local channel = chatWindow:GetChannel(generalChannelName)

		if channel then
			local v = {
				ID = -1,
				FromSpeaker = nil,
				SpeakerUserId = 0,
				OriginalChannel = generalChannelName,
				IsFiltered = true,
				MessageLength = string.len(extraData.Text),
				MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(extraData.Text)),
				Message = trimTrailingSpaces(extraData.Text),
				MessageType = ChatConstants.MessageTypeSetCore,
				Time = os.time(),
				ExtraData = extraData,
			}
			channel:AddMessageToChannel(v)
			channelsBar:UpdateMessagePostedInChannel(generalChannelName)

			ChatMain.MessageCount += 1
			ChatMain.MessagesChanged:fire(ChatMain.MessageCount)
		end
	end
end)

ChatMain.ChatBarDisabledEvent:connect(function(flag)
	if isStudio then
		chatBar:SetEnabled(not flag)
		if flag then
			chatBar:ReleaseFocus()
		end
	end
end)

ChatMain.ChatWindowSizeEvent:connect(function(size)
	chatWindow.GuiObject.Size = size
end)

ChatMain.ChatWindowPositionEvent:connect(function(position)
	chatWindow.GuiObject.Position = position
end)

function DoChatBarFocus()
	if not chatWindow:GetCoreGuiEnabled() then return end
	if not chatBar:GetEnabled() then return end

	if not chatBar:IsFocused() and chatBar:GetVisible() then
		ChatMain:SetVisible(true)
		InstantFadeIn()
		chatBar:CaptureFocus()
		ChatMain.ChatBarFocusChanged:fire(true)
	end
end

bindableEvent4.Event:connect(function(p)
	ChatMain.ChatBarFocusChanged:fire(p)
end)

function DoSwitchCurrentChannel(p)
	if chatWindow:GetChannel(p) then
		chatWindow:SwitchCurrentChannel(p)
	end
end

function SendMessageToSelfInTargetChannel(text, originalChannel, extraData)
	local channel = chatWindow:GetChannel(originalChannel)
	if channel then
		local v = {
			ID = -1,
			FromSpeaker = nil,
			SpeakerUserId = 0,
			OriginalChannel = originalChannel,
			IsFiltered = true,
			MessageLength = string.len(text),
			MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(text)),
			Message = trimTrailingSpaces(text),
			MessageType = ChatConstants.MessageTypeSystem,
			Time = os.time(),
			ExtraData = extraData,
		}

		channel:AddMessageToChannel(v)
	end
end

function chatBarFocused()
	if not v5 then
		DoBackgroundFadeIn()
		if flag2 then
			DoTextFadeIn()
		end
	end

	bindableEvent4:Fire(true)
end

function chatBarFocusLost(enterPressed, _)
	DoBackgroundFadeIn()
	bindableEvent4:Fire(false)

	if enterPressed then
		local text = chatBar:GetTextBox().Text

		if chatBar:IsInCustomState() then
			local customMessage = chatBar:GetCustomMessage()
			if customMessage then
				text = customMessage
			end
			local customStateProcessCompletedMessage = chatBar:CustomStateProcessCompletedMessage(text)
			chatBar:ResetCustomState()
			if customStateProcessCompletedMessage then
				return
			end
		end

		chatBar:GetTextBox().Text = ""

		if text ~= "" then
			ChatMain.MessagePosted:fire(text)

			if not commandProcessor:ProcessCompletedChatMessage(text, chatWindow) then
				if ChatSettings.DisallowedWhiteSpace then
					for i = 1, #ChatSettings.DisallowedWhiteSpace do
						if ChatSettings.DisallowedWhiteSpace[i] == "\t" then
							text = string.gsub(text, ChatSettings.DisallowedWhiteSpace[i], " ")
						else
							text = string.gsub(text, ChatSettings.DisallowedWhiteSpace[i], "")
						end
					end
				end
				text = string.gsub(text, "\n", "")
				text = string.gsub(text, "[ ]+", " ")

				local targetMessageChannel = chatWindow:GetTargetMessageChannel()
				if targetMessageChannel then
					MessageSender:SendMessage(text, targetMessageChannel)
				else
					MessageSender:SendMessage(text, nil)
				end
			end
		end
	end
end

local connections = {}
function setupChatBarConnections()
	for i = 1, #connections do
		connections[i]:Disconnect()
	end
	connections = {}

	local focusLostConnection = chatBar:GetTextBox().FocusLost:connect(chatBarFocusLost)
	table.insert(connections, focusLostConnection)

	local focusedConnection = chatBar:GetTextBox().Focused:connect(chatBarFocused)
	table.insert(connections, focusedConnection)
end

setupChatBarConnections()
chatBar.GuiObjectsChanged:connect(setupChatBarConnections)

function getEchoMessagesInGeneral()
	if ChatSettings.EchoMessagesInGeneralChannel == nil then
		return true
	end
	return ChatSettings.EchoMessagesInGeneralChannel
end

childrenByName.OnMessageDoneFiltering.OnClientEvent:connect(function(p)
	if not ChatSettings.ShowUserOwnFilteredMessage and p.FromSpeaker == localPlayer.Name then
		return
	end

	local originalChannel = p.OriginalChannel
	local channel = chatWindow:GetChannel(originalChannel)
	if channel then
		channel:UpdateMessageFiltered(p)
	end

	if
		getEchoMessagesInGeneral()
		and ChatSettings.GeneralChannelName
		and originalChannel ~= ChatSettings.GeneralChannelName
	then
		local chatWindowChannel = chatWindow:GetChannel(ChatSettings.GeneralChannelName)
		if chatWindowChannel then
			chatWindowChannel:UpdateMessageFiltered(p)
		end
	end
end)

childrenByName.OnNewMessage.OnClientEvent:connect(function(p, p2)
	local channel = chatWindow:GetChannel(p2)
	if channel then
		channel:AddMessageToChannel(p)

		if p.FromSpeaker ~= localPlayer.Name then
			channelsBar:UpdateMessagePostedInChannel(p2)
		end

		if getEchoMessagesInGeneral() and ChatSettings.GeneralChannelName and p2 ~= ChatSettings.GeneralChannelName then
			local chatWindowChannel = chatWindow:GetChannel(ChatSettings.GeneralChannelName)
			if chatWindowChannel then
				chatWindowChannel:AddMessageToChannel(p)
			end
		end

		ChatMain.MessageCount += 1
		ChatMain.MessagesChanged:fire(ChatMain.MessageCount)

		DoFadeInFromNewInformation()
	end
end)

childrenByName.OnNewSystemMessage.OnClientEvent:connect(function(p, value)
	value = value or "System"

	local channel = chatWindow:GetChannel(value)
	if channel then
		channel:AddMessageToChannel(p)

		channelsBar:UpdateMessagePostedInChannel(value)

		ChatMain.MessageCount += 1
		ChatMain.MessagesChanged:fire(ChatMain.MessageCount)

		DoFadeInFromNewInformation()

		if
			getEchoMessagesInGeneral()
			and ChatSettings.GeneralChannelName
			and value ~= ChatSettings.GeneralChannelName
		then
			local chatWindowChannel = chatWindow:GetChannel(ChatSettings.GeneralChannelName)
			if chatWindowChannel then
				chatWindowChannel:AddMessageToChannel(p)
			end
		end
	else
		warn(string.format("Just received system message for channel I'm not in [%s]", value))
	end
end)

function HandleChannelJoined(originalChannel, text, list, p, flag, flag3)
	if chatWindow:GetChannel(originalChannel) then
		chatWindow:RemoveChannel(originalChannel)
	end

	if originalChannel == ChatSettings.GeneralChannelName then
		done = true
	end

	if p then
		chatBar:SetChannelNameColor(originalChannel, p)
	end

	local channel = chatWindow:AddChannel(originalChannel)

	if channel then
		if originalChannel == ChatSettings.GeneralChannelName then
			DoSwitchCurrentChannel(originalChannel)
		end

		if list then
			local start = 1
			if #list > ChatSettings.MessageHistoryLengthPerChannel then
				start = #list - ChatSettings.MessageHistoryLengthPerChannel
			end

			for i = start, #list do
				channel:AddMessageToChannel(list[i])
			end

			if
				getEchoMessagesInGeneral()
				and flag
				and ChatSettings.GeneralChannelName
				and originalChannel ~= ChatSettings.GeneralChannelName
			then
				local chatWindowChannel = chatWindow:GetChannel(ChatSettings.GeneralChannelName)
				if chatWindowChannel then
					chatWindowChannel:AddMessagesToChannelByTimeStamp(list, start)
				end
			end
		end

		if text ~= "" then
			local v = {
				ID = -1,
				FromSpeaker = nil,
				SpeakerUserId = 0,
				OriginalChannel = originalChannel,
				IsFiltered = true,
				MessageLength = string.len(text),
				MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(text)),
				Message = trimTrailingSpaces(text),
				MessageType = ChatConstants.MessageTypeWelcome,
				Time = os.time(),
				ExtraData = nil,
			}
			channel:AddMessageToChannel(v)

			if
				getEchoMessagesInGeneral()
				and flag3
				and not ChatSettings.ShowChannelsBar
				and originalChannel ~= ChatSettings.GeneralChannelName
			then
				local chatWindowChannel = chatWindow:GetChannel(ChatSettings.GeneralChannelName)
				if chatWindowChannel then
					chatWindowChannel:AddMessageToChannel(v)
				end
			end
		end

		local chatLocalizationText = ChatLocalization:Get(
			"GameChat_ChatMain_ChatTranslationOnboarding",
			"Text chat will be translated into your language. Tap the symbol in front of the message to see the original. You can turn off translations in the Settings menu."
		)

		if
			v2
			and chatLocalizationText ~= ""
			and originalChannel == ChatSettings.GeneralChannelName
			and v4 ~= nil
			and v4.Value
		then
			local v = {
				ID = -2,
				FromSpeaker = nil,
				SpeakerUserId = 0,
				OriginalChannel = originalChannel,
				IsFiltered = true,
				MessageLength = string.len(chatLocalizationText),
				MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(chatLocalizationText)),
				Message = trimTrailingSpaces(chatLocalizationText),
				MessageType = ChatConstants.MessageTypeWelcome,
				Time = os.time(),
				ExtraData = nil,
			}
			channel:AddMessageToChannel(v)
		end

		DoFadeInFromNewInformation()
	end
end

childrenByName.OnChannelJoined.OnClientEvent:connect(function(originalChannel, text, list, p)
	HandleChannelJoined(originalChannel, text, list, p, false, true)
end)

childrenByName.OnChannelLeft.OnClientEvent:connect(function(p)
	chatWindow:RemoveChannel(p)

	DoFadeInFromNewInformation()
end)

childrenByName.OnMuted.OnClientEvent:connect(function(_) end)

childrenByName.OnUnmuted.OnClientEvent:connect(function(_) end)

childrenByName.OnMainChannelSet.OnClientEvent:connect(function(p)
	DoSwitchCurrentChannel(p)
end)

coroutine.wrap(function()
	local channelNameColorUpdated = DefaultChatSystemChatEvents:WaitForChild("ChannelNameColorUpdated", 5)
	if channelNameColorUpdated then
		channelNameColorUpdated.OnClientEvent:connect(function(a, b)
			chatBar:SetChannelNameColor(a, b)
		end)
	end
end)()

local playerBlockedEvent
local playerMutedEvent
local playerUnblockedEvent
local playerUnmutedEvent

pcall(function()
	playerBlockedEvent = StarterGui:GetCore("PlayerBlockedEvent")
	playerMutedEvent = StarterGui:GetCore("PlayerMutedEvent")
	playerUnblockedEvent = StarterGui:GetCore("PlayerUnblockedEvent")
	playerUnmutedEvent = StarterGui:GetCore("PlayerUnmutedEvent")
end)

function SendSystemMessageToSelf(text)
	local currentChannel = chatWindow:GetCurrentChannel()

	if currentChannel then
		local v = {
			ID = -1,
			FromSpeaker = nil,
			SpeakerUserId = 0,
			OriginalChannel = currentChannel.Name,
			IsFiltered = true,
			MessageLength = string.len(text),
			MessageLengthUtf8 = utf8.len(utf8.nfcnormalize(text)),
			Message = trimTrailingSpaces(text),
			MessageType = ChatConstants.MessageTypeSystem,
			Time = os.time(),
			ExtraData = nil,
		}

		currentChannel:AddMessageToChannel(v)
	end
end

function MutePlayer(player)
	local mutePlayerRequest = DefaultChatSystemChatEvents:FindFirstChild("MutePlayerRequest")
	if mutePlayerRequest then
		return mutePlayerRequest:InvokeServer(player.Name)
	end
	return false
end

if playerBlockedEvent then
	playerBlockedEvent.Event:connect(function(player)
		if MutePlayer(player) then
			local name
			if ChatSettings.PlayerDisplayNamesEnabled then
				name = player.DisplayName
			else
				name = player.Name
			end

			SendSystemMessageToSelf(
				ChatLocalization:Get(
					"GameChat_ChatMain_SpeakerHasBeenBlocked",
					string.format("Speaker '%s' has been blocked.", name),
					{ RBX_NAME = name }
				)
			)
		end
	end)
end

if v then
	local function ShowFriendJoinNotification() -- 1 equivalent call inferred from this helper
		if ChatSettings.ShowFriendJoinNotification ~= nil then
			return ChatSettings.ShowFriendJoinNotification
		end
		return false
	end

	if ShowFriendJoinNotification() then -- inferred equivalent call
		Players.PlayerAdded:Connect(function(player)
			local success, result = pcall(function()
				return player:IsFriendsWith(localPlayer.UserId)
			end)

			if success and result then
				local name = player.Name
				if ChatSettings.PlayerDisplayNamesEnabled then
					name = player.DisplayName
				end

				local formattedMessage = ChatLocalization:FormatMessageToSend(
					"GameChat_FriendChatNotifier_JoinMessage",
					string.format("Your friend %s has joined the game.", name),
					"RBX_NAME",
					name
				)

				SendSystemMessageToSelf(formattedMessage)
			end
		end)
	end
end

if playerMutedEvent then
	playerMutedEvent.Event:connect(function(player)
		if MutePlayer(player) then
			local name
			if ChatSettings.PlayerDisplayNamesEnabled then
				name = player.DisplayName
			else
				name = player.Name
			end

			SendSystemMessageToSelf(
				ChatLocalization:Get(
					"GameChat_ChatMain_SpeakerHasBeenMuted",
					string.format("Speaker '%s' has been muted.", name),
					{ RBX_NAME = name }
				)
			)
		end
	end)
end

function UnmutePlayer(player)
	local unMutePlayerRequest = DefaultChatSystemChatEvents:FindFirstChild("UnMutePlayerRequest")
	if unMutePlayerRequest then
		return unMutePlayerRequest:InvokeServer(player.Name)
	end
	return false
end

if playerUnblockedEvent then
	playerUnblockedEvent.Event:connect(function(player)
		if UnmutePlayer(player) then
			local name
			if ChatSettings.PlayerDisplayNamesEnabled then
				name = player.DisplayName
			else
				name = player.Name
			end

			SendSystemMessageToSelf(
				ChatLocalization:Get(
					"GameChat_ChatMain_SpeakerHasBeenUnBlocked",
					string.format("Speaker '%s' has been unblocked.", name),
					{ RBX_NAME = name }
				)
			)
		end
	end)
end

if playerUnmutedEvent then
	playerUnmutedEvent.Event:connect(function(player)
		if UnmutePlayer(player) then
			local name
			if ChatSettings.PlayerDisplayNamesEnabled then
				name = player.DisplayName
			else
				name = player.Name
			end

			SendSystemMessageToSelf(
				ChatLocalization:Get(
					"GameChat_ChatMain_SpeakerHasBeenUnMuted",
					string.format("Speaker '%s' has been unmuted.", name),
					{ RBX_NAME = name }
				)
			)
		end
	end)
end

spawn(function()
	if localPlayer.UserId > 0 then
		pcall(function()
			local getBlockedUserIds = StarterGui:GetCore("GetBlockedUserIds")
			if #getBlockedUserIds > 0 then
				local setBlockedUserIdsRequest = DefaultChatSystemChatEvents:FindFirstChild("SetBlockedUserIdsRequest")
				if setBlockedUserIdsRequest then
					setBlockedUserIdsRequest:FireServer(getBlockedUserIds)
				end
			end
		end)
	end
end)

spawn(function()
	local success, result = pcall(function()
		return Chat:CanUserChatAsync(localPlayer.UserId)
	end)
	if success then
		isStudio = RunService2:IsStudio() or result
	end
end)

local response = childrenByName.GetInitDataRequest:InvokeServer()

for _, channel in pairs(response.Channels) do
	if channel[1] == ChatSettings.GeneralChannelName then
		HandleChannelJoined(channel[1], channel[2], channel[3], channel[4], true, false)
	end
end

for _, channel in pairs(response.Channels) do
	if channel[1] ~= ChatSettings.GeneralChannelName then
		HandleChannelJoined(channel[1], channel[2], channel[3], channel[4], true, false)
	end
end

return ChatMain