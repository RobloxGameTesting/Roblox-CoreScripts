local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local Chat = game:GetService("Chat")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local function DoEverything()
	local ChatMain = require(script:WaitForChild("ChatMain"))

	local coreGuiChatConnections = {
		ChatWindow = {},
		SetCore = {},
		GetCore = {},
	}
	coreGuiChatConnections.ChatWindow.ChatTypes = {}
	coreGuiChatConnections.ChatWindow.ChatTypes.BubbleChatEnabled = ChatSettings.BubbleChatEnabled
	coreGuiChatConnections.ChatWindow.ChatTypes.ClassicChatEnabled = ChatSettings.ClassicChatEnabled

	local function ConnectEvent(name) -- 6 equivalent calls inferred from this helper
		local bindableEvent = Instance.new("BindableEvent")
		bindableEvent.Name = name
		coreGuiChatConnections.ChatWindow[name] = bindableEvent

		bindableEvent.Event:connect(function(...) ChatMain[name](ChatMain, ...) end)
	end

	local function ConnectFunction(name) -- 3 equivalent calls inferred from this helper
		local bindableFunction = Instance.new("BindableFunction")
		bindableFunction.Name = name
		coreGuiChatConnections.ChatWindow[name] = bindableFunction

		function bindableFunction.OnInvoke(...)
			return ChatMain[name](ChatMain, ...)
		end
	end

	local function ReverseConnectEvent(name) -- 4 equivalent calls inferred from this helper
		local bindableEvent = Instance.new("BindableEvent")
		bindableEvent.Name = name
		coreGuiChatConnections.ChatWindow[name] = bindableEvent

		ChatMain[name]:connect(function(...) bindableEvent:Fire(...) end)
	end

	local function ConnectSignal(name) -- 1 equivalent call inferred from this helper
		local bindableEvent = Instance.new("BindableEvent")
		bindableEvent.Name = name
		coreGuiChatConnections.ChatWindow[name] = bindableEvent

		bindableEvent.Event:connect(function(...) ChatMain[name]:fire(...) end)
	end

	local function ConnectSetCore(name) -- 4 equivalent calls inferred from this helper
		local bindableEvent = Instance.new("BindableEvent")
		bindableEvent.Name = name
		coreGuiChatConnections.SetCore[name] = bindableEvent

		bindableEvent.Event:connect(function(...) ChatMain[name .. "Event"]:fire(...) end)
	end

	local function ConnectGetCore(name) -- 3 equivalent calls inferred from this helper
		local bindableFunction = Instance.new("BindableFunction")
		bindableFunction.Name = name
		coreGuiChatConnections.GetCore[name] = bindableFunction

		function bindableFunction.OnInvoke(...)
			return ChatMain["f" .. name](...)
		end
	end

	ConnectEvent("ToggleVisibility") -- inferred equivalent call
	ConnectEvent("SetVisible") -- inferred equivalent call
	ConnectEvent("FocusChatBar") -- inferred equivalent call
	ConnectEvent("EnterWhisperState") -- inferred equivalent call
	ConnectFunction("GetVisibility") -- inferred equivalent call
	ConnectFunction("GetMessageCount") -- inferred equivalent call
	ConnectEvent("TopbarEnabledChanged") -- inferred equivalent call
	ConnectFunction("IsFocused") -- inferred equivalent call
	ReverseConnectEvent("ChatBarFocusChanged") -- inferred equivalent call
	ReverseConnectEvent("VisibilityStateChanged") -- inferred equivalent call
	ReverseConnectEvent("MessagesChanged") -- inferred equivalent call
	ReverseConnectEvent("MessagePosted") -- inferred equivalent call
	ConnectSignal("CoreGuiEnabled") -- inferred equivalent call
	ConnectSetCore("ChatMakeSystemMessage") -- inferred equivalent call
	ConnectSetCore("ChatWindowPosition") -- inferred equivalent call
	ConnectSetCore("ChatWindowSize") -- inferred equivalent call
	ConnectGetCore("ChatWindowPosition") -- inferred equivalent call
	ConnectGetCore("ChatWindowSize") -- inferred equivalent call
	ConnectSetCore("ChatBarDisabled") -- inferred equivalent call
	ConnectGetCore("ChatBarDisabled") -- inferred equivalent call
	ConnectEvent("SpecialKeyPressed") -- inferred equivalent call

	SetCoreGuiChatConnections(coreGuiChatConnections)
end

function SetCoreGuiChatConnections(coreGuiChatConnections)
	local count = 0
	while count < 10 do
		count += 1
		local success, result = pcall(function()
			StarterGui:SetCore("CoreGuiChatConnections", coreGuiChatConnections)
		end)
		if success then
			break
		end
		if not success and count == 10 then
			error("Error calling SetCore CoreGuiChatConnections: " .. result)
		end
		wait()
	end
end

function checkBothChatTypesDisabled(): boolean
	if ChatSettings.BubbleChatEnabled ~= nil and ChatSettings.ClassicChatEnabled ~= nil then
		return not (ChatSettings.BubbleChatEnabled or ChatSettings.ClassicChatEnabled)
	end

	return false
end

if GuiService:IsTenFootInterface() then
	local defaultChatSystemChatEvents = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")
	defaultChatSystemChatEvents.GetInitDataRequest:InvokeServer()
elseif checkBothChatTypesDisabled() then
	local coreGuiChatConnections = { ChatWindow = {} }
	coreGuiChatConnections.ChatWindow.ChatTypes = {}
	coreGuiChatConnections.ChatWindow.ChatTypes.BubbleChatEnabled = false
	coreGuiChatConnections.ChatWindow.ChatTypes.ClassicChatEnabled = false
	SetCoreGuiChatConnections(coreGuiChatConnections)
else
	DoEverything()
end