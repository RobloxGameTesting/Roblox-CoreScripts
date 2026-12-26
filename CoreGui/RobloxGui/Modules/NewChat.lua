local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local isLegacyChatService = TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService

local done = false
local classicChat = Players.ClassicChat
local bubbleChat = Players.BubbleChat

local ChatUtil = require(RobloxGui.Modules.ChatUtil)

local CorePackages = game:GetService("CorePackages")
local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local getFFlagExpChatAlwaysRunTCS = SharedFlags.getFFlagExpChatAlwaysRunTCS
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagExpChatWindowSyncUnibar = SharedFlags.FFlagExpChatWindowSyncUnibar

local transparencyStore = ExpChat.Stores.GetTransparencyStore(false)

local function shouldForceLegacyChatToBeHidden() -- 3 equivalent calls inferred from this helper
	isLegacyChatService = TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService

	if getFFlagExpChatAlwaysRunTCS() then
		return isLegacyChatService
	end

	return false
end

local NewChat = {}

local state = {
	Visible = true,
	MessageCount = 0,
	TopbarEnabled = true,
	CoreGuiEnabled = true,
}

local v = {}
v.ChatWindow = nil
v.GetCore = nil
v.SetCore = nil
local connections = {}

local dict = {}

local function FindInCollectionByKeyAndType(dict, key, className) -- 18 equivalent calls inferred from this helper
	if dict and dict[key] and dict[key]:IsA(className) then
		return dict[key]
	end
	return nil
end

local function DispatchEvent(p, ...): boolean
	local bindableEvent = FindInCollectionByKeyAndType(v.ChatWindow, p, "BindableEvent") -- inferred equivalent call
	if bindableEvent then
		bindableEvent:Fire(...)
		return true
	end
	return false
end

local function AttemptInvokeFunction(p, ...)
	local bindableFunction = FindInCollectionByKeyAndType(v.ChatWindow, p, "BindableFunction") -- inferred equivalent call
	if bindableFunction then
		return true, bindableFunction:Invoke()
	end
	return false, nil
end

local function DoConnectGetCore(p) -- 3 equivalent calls inferred from this helper
	StarterGui:RegisterGetCore(p, function(p2)
		local bindableFunction = FindInCollectionByKeyAndType(v.GetCore, p, "BindableFunction") -- inferred equivalent call
		local result
		if bindableFunction then
			result = bindableFunction:Invoke(p2)
		end
		return result
	end)
end

function NewChat:ToggleVisibility()
	state.Visible = not state.Visible
	if shouldForceLegacyChatToBeHidden() then -- inferred equivalent call
		NewChat.VisibilityStateChanged:fire(state.Visible)
	else
		local toggleVisibility = DispatchEvent("ToggleVisibility")
		if not toggleVisibility then
			NewChat.VisibilityStateChanged:fire(state.Visible)
		end
	end

	if not FFlagExpChatWindowSyncUnibar then
		ExpChat.Events.ChatTopBarButtonActivated(state.Visible)
	end
	if state.Visible then
		transparencyStore.resetAllTransparency()
	end
	NewChat.ChatWindowToggled:fire(state.Visible)
end

function NewChat:SetVisible(visible)
	state.Visible = visible

	if not FFlagExpChatWindowSyncUnibar then
		ExpChat.Events.ChatTopBarButtonActivated(state.Visible)
	end
	if state.Visible then
		transparencyStore.resetAllTransparency()
	end
	NewChat.ChatWindowToggled:fire(state.Visible)
	if shouldForceLegacyChatToBeHidden() then -- inferred equivalent call
		DispatchEvent("SetVisible", false)
		NewChat.VisibilityStateChanged:fire(false)
	else
		local setVisible = DispatchEvent("SetVisible", state.Visible)
		if not setVisible then
			NewChat.VisibilityStateChanged:fire(state.Visible)
		end
	end
end

function NewChat:FocusChatBar()
	DispatchEvent("FocusChatBar")

	ExpChat.Events.ChatTopBarFocusActivated()
end

function NewChat:FocusSelectChatBar(callback, p)
	if FFlagEnableConsoleExpControls then
		ExpChat.Events.ChatTopBarFocusSelect(callback, p)
	end
end

function NewChat:EnterWhisperState(p)
	return DispatchEvent("EnterWhisperState", p)
end

function NewChat:GetVisibility()
	local attemptInvokeFunction, v = AttemptInvokeFunction("GetVisibility")
	if attemptInvokeFunction then
		return v
	end
	return state.Visible
end

function NewChat:GetMessageCount()
	local attemptInvokeFunction, v = AttemptInvokeFunction("GetMessageCount")
	if attemptInvokeFunction then
		return v
	end
	return state.MessageCount
end

function NewChat:TopbarEnabledChanged(topbarEnabled)
	state.TopbarEnabled = topbarEnabled
	DispatchEvent("TopbarEnabledChanged", state.TopbarEnabled)
end

function NewChat:IsFocused(p)
	local attemptInvokeFunction, v = AttemptInvokeFunction("IsFocused", p)
	if attemptInvokeFunction then
		return v
	end
	return false
end

function NewChat:ClassicChatEnabled()
	return classicChat
end

function NewChat:IsBubbleChatOnly()
	return bubbleChat and not classicChat
end

function NewChat:IsDisabled(): boolean
	return not (bubbleChat or classicChat)
end

function SetInitialChatTypes(chatTypes)
	if done then
		return
	end
	done = true

	local bubbleChatEnabled = chatTypes.BubbleChatEnabled
	local classicChatEnabled = chatTypes.ClassicChatEnabled
	if type(bubbleChatEnabled) == "boolean" then
		bubbleChat = bubbleChatEnabled
	end
	if type(classicChatEnabled) == "boolean" then
		classicChat = classicChatEnabled
	end

	if not classicChat and not bubbleChat then
		NewChat.ChatDisabled:fire()
	end
	if bubbleChat and not classicChat then
		NewChat.BubbleChatOnlySet:fire()
	end
end

NewChat.ChatBarFocusChanged = ChatUtil.Signal()
NewChat.VisibilityStateChanged = ChatUtil.Signal()
NewChat.ChatWindowToggled = ChatUtil.Signal()
NewChat.MessagesChanged = ChatUtil.Signal()

NewChat.BubbleChatOnlySet = ChatUtil.Signal()
NewChat.ChatDisabled = ChatUtil.Signal()

local Chat = game:GetService("Chat")
Chat:GetPropertyChangedSignal("IsAutoMigrated"):Connect(function()
	if Chat.IsAutoMigrated and not DispatchEvent("SetVisible", false) then
		NewChat.VisibilityStateChanged:fire(false)
	end
end)

StarterGui.CoreGuiChangedSignal:connect(function(coreGuiType, coreGuiEnabled)
	if coreGuiType == Enum.CoreGuiType.All or coreGuiType == Enum.CoreGuiType.Chat then
		state.CoreGuiEnabled = coreGuiEnabled
		DispatchEvent("CoreGuiEnabled", state.CoreGuiEnabled)
	end
end)

GuiService:AddSpecialKey(Enum.SpecialKey.ChatHotkey)
GuiService.SpecialKeyPressed:connect(function(a, b)
	if GuiService.MenuIsOpen then
		return
	elseif not shouldForceLegacyChatToBeHidden() then -- inferred equivalent call
		DispatchEvent("SpecialKeyPressed", a, b)
	end
end)

function DoConnectSetCore(key)
	StarterGui:RegisterSetCore(key, function(p)
		local bindableEvent = FindInCollectionByKeyAndType(v.SetCore, key, "BindableEvent") -- inferred equivalent call
		if bindableEvent then
			bindableEvent:Fire(p)
		else
			if dict[key] == nil then
				dict[key] = {}
			end
			table.insert(dict[key], p)
		end
	end)
end

DoConnectSetCore("ChatMakeSystemMessage")
DoConnectSetCore("ChatWindowPosition")
DoConnectSetCore("ChatWindowSize")
DoConnectSetCore("ChatBarDisabled")
DoConnectGetCore("ChatWindowPosition") -- inferred equivalent call
DoConnectGetCore("ChatWindowSize") -- inferred equivalent call
DoConnectGetCore("ChatBarDisabled") -- inferred equivalent call

local function RegisterCoreGuiConnections(data)
	if type(data) == "table" then
		local chatWindow = data.ChatWindow
		local setCore = data.SetCore
		local getCore = data.GetCore

		if type(chatWindow) == "table" then
			for _, connection in pairs(connections) do
				connection:disconnect()
			end

			if type(chatWindow.ChatTypes) == "table" then
				SetInitialChatTypes(chatWindow.ChatTypes)
			end

			connections = {}
			v.ChatWindow = {}

			v.ChatWindow.ToggleVisibility = FindInCollectionByKeyAndType( -- inferred equivalent call
				chatWindow,
				"ToggleVisibility",
				"BindableEvent"
			)

			v.ChatWindow.SetVisible = FindInCollectionByKeyAndType(chatWindow, "SetVisible", "BindableEvent") -- inferred equivalent call

			v.ChatWindow.FocusChatBar = FindInCollectionByKeyAndType(chatWindow, "FocusChatBar", "BindableEvent") -- inferred equivalent call

			v.ChatWindow.EnterWhisperState = FindInCollectionByKeyAndType( -- inferred equivalent call
				chatWindow,
				"EnterWhisperState",
				"BindableEvent"
			)

			v.ChatWindow.TopbarEnabledChanged = FindInCollectionByKeyAndType( -- inferred equivalent call
				chatWindow,
				"TopbarEnabledChanged",
				"BindableEvent"
			)

			v.ChatWindow.IsFocused = FindInCollectionByKeyAndType(chatWindow, "IsFocused", "BindableFunction") -- inferred equivalent call

			v.ChatWindow.SpecialKeyPressed = FindInCollectionByKeyAndType( -- inferred equivalent call
				chatWindow,
				"SpecialKeyPressed",
				"BindableEvent"
			)

			local function DoConnect(key)
				v.ChatWindow[key] = FindInCollectionByKeyAndType(chatWindow, key, "BindableEvent") -- inferred equivalent call

				if v.ChatWindow[key] then
					local eventConnection = v.ChatWindow[key].Event:connect(function(...)
						NewChat[key]:fire(...)
					end)
					table.insert(connections, eventConnection)
				end
			end

			DoConnect("ChatBarFocusChanged")
			DoConnect("VisibilityStateChanged")
			DoConnect("ChatWindowToggled")
			DoConnect("MessagesChanged")

			v.ChatWindow.MessagePosted = FindInCollectionByKeyAndType(chatWindow, "MessagePosted", "BindableEvent") -- inferred equivalent call

			if v.ChatWindow.MessagePosted then
				local eventConnection = v.ChatWindow.MessagePosted.Event:connect(function(p)
					game:GetService("Players"):Chat(p)
				end)
				table.insert(connections, eventConnection)
			end

			NewChat:SetVisible(state.Visible)
			NewChat:TopbarEnabledChanged(state.TopbarEnabled)
			local coreGuiEnabled = FindInCollectionByKeyAndType(chatWindow, "CoreGuiEnabled", "BindableEvent") -- inferred equivalent call
			if coreGuiEnabled then
				v.ChatWindow.CoreGuiEnabled = coreGuiEnabled
				coreGuiEnabled:Fire(state.CoreGuiEnabled)
			end
		else
			error("Table 'ChatWindow' must be provided!")
		end

		if type(setCore) == "table" and type(getCore) == "table" then
			v.SetCore = {}
			v.GetCore = {}

			local function addSetCore(key)
				local bindableEvent = FindInCollectionByKeyAndType(setCore, key, "BindableEvent") -- inferred equivalent call
				if bindableEvent then
					v.SetCore[key] = bindableEvent
					if dict[key] then
						for _, v2 in pairs(dict[key]) do
							bindableEvent:Fire(v2)
						end
						dict[key] = nil
					end
				end
			end

			addSetCore("ChatMakeSystemMessage")
			addSetCore("ChatWindowPosition")
			addSetCore("ChatWindowSize")
			addSetCore("ChatBarDisabled")

			v.GetCore.ChatWindowPosition = FindInCollectionByKeyAndType( -- inferred equivalent call
				getCore,
				"ChatWindowPosition",
				"BindableFunction"
			)

			v.GetCore.ChatWindowSize = FindInCollectionByKeyAndType(getCore, "ChatWindowSize", "BindableFunction") -- inferred equivalent call

			v.GetCore.ChatBarDisabled = FindInCollectionByKeyAndType(getCore, "ChatBarDisabled", "BindableFunction") -- inferred equivalent call
		elseif type(setCore) ~= "nil" or type(getCore) ~= "nil" then
			error("Both 'SetCore' and 'GetCore' must be tables if provided!")
		end
	end
end

ExpChat.listenToDispatch(function(p)
	if p.type == "FocusChatHotKeyActivated" then
		NewChat:SetVisible(true)
	end
end)

StarterGui:RegisterSetCore("CoreGuiChatConnections", RegisterCoreGuiConnections)

return NewChat