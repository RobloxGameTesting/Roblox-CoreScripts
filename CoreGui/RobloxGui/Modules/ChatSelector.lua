local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")

local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Players = game:GetService("Players")

local ChatUtil = require(RobloxGui.Modules.ChatUtil)

local ClassicChat = Players.ClassicChat
local BubbleChat = Players.BubbleChat

local VRService = game:GetService("VRService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagChromeChatGamepadSupportFix = SharedFlags.FFlagChromeChatGamepadSupportFix

local NewChat

local visibility
local dict = {}
local props = { Visible = not VRService.VREnabled }
local ChatSelector = {}

function ChatSelector:ToggleVisibility()
	if NewChat then
		NewChat:ToggleVisibility()
	else
		props.Visible = not props.Visible
	end
end

function ChatSelector:SetVisible(visible)
	if NewChat then
		NewChat:SetVisible(visible)
	else
		props.Visible = visible
	end
end

function ChatSelector:FocusChatBar()
	if NewChat then
		NewChat:FocusChatBar()
	end
end

function ChatSelector:FocusSelectChatBar(callback, p)
	if NewChat and FFlagEnableConsoleExpControls then
		NewChat:FocusSelectChatBar(callback, p)
	end
end

function ChatSelector:EnterWhisperState(p)
	if NewChat then
		return NewChat:EnterWhisperState(p)
	end
end

function ChatSelector:GetVisibility()
	if NewChat then
		return NewChat:GetVisibility()
	end
	return props.Visible
end

function ChatSelector:GetMessageCount()
	if NewChat then
		return NewChat:GetMessageCount()
	end
	return 0
end

function ChatSelector:TopbarEnabledChanged(...)
	if NewChat then
		return NewChat:TopbarEnabledChanged(...)
	end
end

function ChatSelector:IsFocused(p)
	if NewChat then
		return NewChat:IsFocused(p)
	end
	return false
end

function ChatSelector:ClassicChatEnabled()
	if NewChat then
		return NewChat:ClassicChatEnabled()
	end
	return ClassicChat
end

function ChatSelector:IsBubbleChatOnly()
	if NewChat then
		return NewChat:IsBubbleChatOnly()
	end
	return BubbleChat and not ClassicChat
end

function ChatSelector:IsDisabled()
	if NewChat then
		return NewChat:IsDisabled()
	end
	return not (BubbleChat or ClassicChat)
end

function ChatSelector:HideTemp(key: string, flag: boolean)
	local function isHideTempKeysEmpty(): boolean -- 2 equivalent calls inferred from this helper
		return next(dict) == nil
	end

	if isHideTempKeysEmpty() then -- inferred equivalent call
		visibility = ChatSelector:GetVisibility()
	end

	if flag then
		dict[key] = flag
	else
		dict[key] = nil
	end

	ChatSelector:SetVisible(visibility and isHideTempKeysEmpty()) -- inferred equivalent call
end

ChatSelector.ChatBarFocusChanged = ChatUtil.Signal()
ChatSelector.ChatWindowToggled = ChatUtil.Signal()
ChatSelector.ChatActiveChanged = ChatUtil.Signal()
ChatSelector.ChatActiveChanged:connect(function(visible)
	ChatSelector:SetVisible(visible)
end)

ChatSelector.VisibilityStateChanged = ChatUtil.Signal()
ChatSelector.MessagesChanged = ChatUtil.Signal()

ChatSelector.BubbleChatOnlySet = ChatUtil.Signal()
ChatSelector.ChatDisabled = ChatUtil.Signal()

local flag = false
local list = {}
local function MakeSystemMessageQueueingFunction(p)
	if flag then return end
	table.insert(list, p)
end

local function NonFunc() end
StarterGui:RegisterSetCore("ChatMakeSystemMessage", MakeSystemMessageQueueingFunction)
StarterGui:RegisterSetCore("ChatWindowPosition", NonFunc)
StarterGui:RegisterGetCore("ChatWindowPosition", NonFunc)
StarterGui:RegisterSetCore("ChatWindowSize", NonFunc)
StarterGui:RegisterGetCore("ChatWindowSize", NonFunc)
StarterGui:RegisterSetCore("ChatBarDisabled", NonFunc)
StarterGui:RegisterGetCore("ChatBarDisabled", NonFunc)

StarterGui:RegisterGetCore("ChatActive", function()
	return ChatSelector:GetVisibility()
end)
StarterGui:RegisterSetCore("ChatActive", function(p)
	ChatSelector.ChatActiveChanged:fire(p)
end)

local function ConnectSignals(NewChat, ChatSelector, key) -- 7 equivalent calls inferred from this helper
	if NewChat[key] then
		NewChat[key]:connect(function(...) ChatSelector[key]:fire(...) end)
	end
end

coroutine.wrap(function()
	NewChat = require(RobloxGui.Modules.NewChat)

	ConnectSignals(NewChat, ChatSelector, "ChatBarFocusChanged") -- inferred equivalent call
	ConnectSignals(NewChat, ChatSelector, "VisibilityStateChanged") -- inferred equivalent call
	ConnectSignals(NewChat, ChatSelector, "ChatWindowToggled") -- inferred equivalent call
	ConnectSignals(NewChat, ChatSelector, "ChatActiveChanged") -- inferred equivalent call
	ConnectSignals(NewChat, ChatSelector, "BubbleChatOnlySet") -- inferred equivalent call
	ConnectSignals(NewChat, ChatSelector, "ChatDisabled") -- inferred equivalent call

	while Players.LocalPlayer == nil do
		Players.ChildAdded:wait()
	end
	local _localPlayer = Players.LocalPlayer

	ConnectSignals(NewChat, ChatSelector, "MessagesChanged") -- inferred equivalent call

	StarterGui:RegisterGetCore("UseNewLuaChat", function() return true end)

	NewChat:SetVisible(props.Visible)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat))

	flag = true
	for _, item in pairs(list) do
		pcall(function() StarterGui:SetCore("ChatMakeSystemMessage", item) end)
	end
end)()

return ChatSelector