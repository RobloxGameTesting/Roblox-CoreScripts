local ChatWindow = {}

local Players = game:GetService("Players")
local Chat = game:GetService("Chat")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Chat2 = game:GetService("Chat")
local ClientChatModules = Chat2:WaitForChild("ClientChatModules")
local parent = script.Parent
local ChatChannel = require(parent:WaitForChild("ChatChannel"))
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
local CurveUtil = require(parent:WaitForChild("CurveUtil"))

local class = {}
class.__index = class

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

function mergeProps(chatSettings, ChatSettings)
	if not chatSettings or not ChatSettings then return end
	for k, chatSetting in pairs(chatSettings) do
		if ChatSettings[k] ~= nil then
			ChatSettings[k] = chatSetting
		end
	end
end

function class:CreateGuiObjects(parent)
	local items
	pcall(function()
		items = Chat2:InvokeChatCallback(Enum.ChatCallbackType.OnCreatingChatWindow, nil)
	end)

	mergeProps(items, ChatSettings)

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Active = ChatSettings.WindowDraggable
	frame.Parent = parent
	frame.AutoLocalize = false

	local chatBarParentFrame = Instance.new("Frame")
	chatBarParentFrame.Selectable = false
	chatBarParentFrame.Name = "ChatBarParentFrame"
	chatBarParentFrame.BackgroundTransparency = 1
	chatBarParentFrame.Parent = frame

	local channelsBarParentFrame = Instance.new("Frame")
	channelsBarParentFrame.Selectable = false
	channelsBarParentFrame.Name = "ChannelsBarParentFrame"
	channelsBarParentFrame.BackgroundTransparency = 1
	channelsBarParentFrame.Position = UDim2.new(0, 0, 0, 0)
	channelsBarParentFrame.Parent = frame

	local chatChannelParentFrame = Instance.new("Frame")
	chatChannelParentFrame.Selectable = false
	chatChannelParentFrame.Name = "ChatChannelParentFrame"
	chatChannelParentFrame.BackgroundTransparency = 1
	chatChannelParentFrame.BackgroundColor3 = ChatSettings.BackGroundColor
	chatChannelParentFrame.BackgroundTransparency = 0.6
	chatChannelParentFrame.BorderSizePixel = 0
	chatChannelParentFrame.Parent = frame

	local imageButton = Instance.new("ImageButton")
	imageButton.Selectable = false
	imageButton.Image = ""
	imageButton.BackgroundTransparency = 0.6
	imageButton.BorderSizePixel = 0
	imageButton.Visible = false
	imageButton.BackgroundColor3 = ChatSettings.BackGroundColor
	imageButton.Active = true
	if bubbleChatOnly() then
		imageButton.Position = UDim2.new(1, -imageButton.AbsoluteSize.X, 0, 0)
	else
		imageButton.Position = UDim2.new(1, -imageButton.AbsoluteSize.X, 1, -imageButton.AbsoluteSize.Y)
	end
	imageButton.Parent = frame

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Selectable = false
	imageLabel.Size = UDim2.new(0.8, 0, 0.8, 0)
	imageLabel.Position = UDim2.new(0.2, 0, 0.2, 0)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://261880743"
	imageLabel.Parent = imageButton

	local function GetScreenGuiParent() -- 4 equivalent calls inferred from this helper
		local screenGui = frame
		while screenGui and not screenGui:IsA("ScreenGui") do
			screenGui = screenGui.Parent
		end

		return screenGui
	end

	local v = 3
	local screenGuiParent = GetScreenGuiParent() -- inferred equivalent call
	if screenGuiParent.AbsoluteSize.X <= 640 then
		v = 1
	elseif screenGuiParent.AbsoluteSize.X <= 1024 then
		v = 2
	end

	local debounce = false
	local function doCheckSizeBounds()
		if debounce then return end
		debounce = true

		if not frame:IsDescendantOf(PlayerGui) then return end
		local screenGuiParent = GetScreenGuiParent() -- inferred equivalent call
		local minimumWindowSize = ChatSettings.MinimumWindowSize
		local maximumWindowSize = ChatSettings.MaximumWindowSize

		local y = channelsBarParentFrame.AbsoluteSize.Y + chatBarParentFrame.AbsoluteSize.Y

		local sum = minimumWindowSize.X.Scale * screenGuiParent.AbsoluteSize.X + minimumWindowSize.X.Offset
		local max = math.max(minimumWindowSize.Y.Scale * screenGuiParent.AbsoluteSize.Y + minimumWindowSize.Y.Offset, y)

		local sum2 = maximumWindowSize.X.Scale * screenGuiParent.AbsoluteSize.X + maximumWindowSize.X.Offset
		local sum3 = maximumWindowSize.Y.Scale * screenGuiParent.AbsoluteSize.Y + maximumWindowSize.Y.Offset

		local x = frame.AbsoluteSize.X
		local y2 = frame.AbsoluteSize.Y

		if sum > x then
			local udim = UDim2.new(0, sum - x, 0, 0)
			frame.Size += udim
		elseif sum2 < x then
			local udim = UDim2.new(0, sum2 - x, 0, 0)
			frame.Size += udim
		end

		if max > y2 then
			local udim = UDim2.new(0, 0, 0, max - y2)
			frame.Size += udim
		elseif sum3 < y2 then
			local udim = UDim2.new(0, 0, 0, sum3 - y2)
			frame.Size += udim
		end

		local xScale = frame.AbsoluteSize.X / screenGuiParent.AbsoluteSize.X
		local yScale = frame.AbsoluteSize.Y / screenGuiParent.AbsoluteSize.Y

		frame.Size = UDim2.new(xScale, 0, yScale, 0)

		debounce = false
	end

	frame.Changed:connect(function(kind)
		if kind == "AbsoluteSize" then
			doCheckSizeBounds()
		end
	end)

	imageButton.DragBegin:connect(function(_)
		frame.Draggable = false
	end)

	local function UpdatePositionFromDrag(absolutePosition)
		if ChatSettings.WindowDraggable == false and ChatSettings.WindowResizable == false then
			return
		end
		local vector = absolutePosition - frame.AbsolutePosition + imageButton.AbsoluteSize
		frame.Size = UDim2.new(0, vector.X, 0, vector.Y)
		if bubbleChatOnly() then
			imageButton.Position = UDim2.new(1, -imageButton.AbsoluteSize.X, 0, 0)
		else
			imageButton.Position = UDim2.new(1, -imageButton.AbsoluteSize.X, 1, -imageButton.AbsoluteSize.Y)
		end
	end

	imageButton.DragStopped:connect(function(_, _)
		frame.Draggable = ChatSettings.WindowDraggable
	end)

	local changed = false
	imageButton.Changed:connect(function(kind)
		if kind == "AbsolutePosition" and not frame.Draggable then
			if changed then return end
			changed = true

			UpdatePositionFromDrag(imageButton.AbsolutePosition)

			changed = false
		end
	end)

	local function CalculateChannelsBarPixelSize(x): number -- 2 equivalent calls inferred from this helper
		local v2
		if v == 1 then
			v2 = x or ChatSettings.ChatChannelsTabTextSizePhone
		else
			v2 = x or ChatSettings.ChatChannelsTabTextSize
		end

		return math.max(32, v2 + 8) + 2
	end

	local function CalculateChatBarPixelSize(x) -- 3 equivalent calls inferred from this helper
		local v2
		if v == 1 then
			v2 = x or ChatSettings.ChatBarTextSizePhone
		else
			v2 = x or ChatSettings.ChatBarTextSize
		end

		return v2 + 14 + 10
	end

	if bubbleChatOnly() then
		chatBarParentFrame.Position = UDim2.new(0, 0, 0, 0)
		channelsBarParentFrame.Visible = false
		channelsBarParentFrame.Active = false
		chatChannelParentFrame.Visible = false
		chatChannelParentFrame.Active = false
		GetScreenGuiParent() -- inferred equivalent call
		local scale, offset

		if v == 1 then
			scale = ChatSettings.DefaultWindowSizePhone.X.Scale
			offset = ChatSettings.DefaultWindowSizePhone.X.Offset
		elseif v == 2 then
			scale = ChatSettings.DefaultWindowSizeTablet.X.Scale
			offset = ChatSettings.DefaultWindowSizeTablet.X.Offset
		else
			scale = ChatSettings.DefaultWindowSizeDesktop.X.Scale
			offset = ChatSettings.DefaultWindowSizeDesktop.X.Offset
		end

		local yOffset = CalculateChatBarPixelSize(nil) -- inferred equivalent call
		frame.Size = UDim2.new(scale, offset, 0, yOffset)
	else
		GetScreenGuiParent() -- inferred equivalent call

		if v == 1 then
			frame.Size = ChatSettings.DefaultWindowSizePhone
		elseif v == 2 then
			frame.Size = ChatSettings.DefaultWindowSizeTablet
		else
			frame.Size = ChatSettings.DefaultWindowSizeDesktop
		end
	end

	frame.Position = ChatSettings.DefaultWindowPosition

	if v == 1 then
		ChatSettings.ChatWindowTextSize = ChatSettings.ChatWindowTextSizePhone
		ChatSettings.ChatChannelsTabTextSize = ChatSettings.ChatChannelsTabTextSizePhone
		ChatSettings.ChatBarTextSize = ChatSettings.ChatBarTextSizePhone
	end

	local function UpdateDraggable(p) -- 2 equivalent calls inferred from this helper
		frame.Active = p
		frame.Draggable = p
	end

	local function UpdateResizable(p)
		imageButton.Visible = p
		imageButton.Draggable = p

		local offset = chatBarParentFrame.Size.Y.Offset

		if p then
			chatBarParentFrame.Size = UDim2.new(1, -offset - 2, 0, offset)
		else
			chatBarParentFrame.Size = UDim2.new(1, 0, 0, offset)
		end
		if not bubbleChatOnly() then
			chatBarParentFrame.Position = UDim2.new(0, 0, 1, -offset)
		end
	end

	local function UpdateChatChannelParentFrameSize()
		local channelsBarPixelSize = CalculateChannelsBarPixelSize(nil) -- inferred equivalent call
		local chatBarPixelSize = CalculateChatBarPixelSize(nil) -- inferred equivalent call
		if ChatSettings.ShowChannelsBar then
			chatChannelParentFrame.Size = UDim2.new(1, 0, 1, -(channelsBarPixelSize + chatBarPixelSize + 2 + 2))
			chatChannelParentFrame.Position = UDim2.new(0, 0, 0, channelsBarPixelSize + 2)
		else
			chatChannelParentFrame.Size = UDim2.new(1, 0, 1, -(chatBarPixelSize + 2 + 2))
			chatChannelParentFrame.Position = UDim2.new(0, 0, 0, 2)
		end
	end

	local function UpdateChatChannelsTabTextSize(p) -- 2 equivalent calls inferred from this helper
		local yOffset = CalculateChannelsBarPixelSize(p) -- inferred equivalent call
		channelsBarParentFrame.Size = UDim2.new(1, 0, 0, yOffset)

		UpdateChatChannelParentFrameSize()
	end

	local function UpdateChatBarTextSize(p)
		local chatBarPixelSize = CalculateChatBarPixelSize(p) -- inferred equivalent call

		chatBarParentFrame.Size = UDim2.new(1, 0, 0, chatBarPixelSize)
		if not bubbleChatOnly() then
			chatBarParentFrame.Position = UDim2.new(0, 0, 1, -chatBarPixelSize)
		end

		imageButton.Size = UDim2.new(0, chatBarPixelSize, 0, chatBarPixelSize)
		imageButton.Position = UDim2.new(1, -chatBarPixelSize, 1, -chatBarPixelSize)

		UpdateChatChannelParentFrameSize()
		UpdateResizable(ChatSettings.WindowResizable)
	end

	local function UpdateShowChannelsBar(visible) -- 2 equivalent calls inferred from this helper
		channelsBarParentFrame.Visible = visible
		UpdateChatChannelParentFrameSize()
	end

	UpdateChatChannelsTabTextSize(ChatSettings.ChatChannelsTabTextSize) -- inferred equivalent call
	UpdateChatBarTextSize(ChatSettings.ChatBarTextSize)
	UpdateDraggable(ChatSettings.WindowDraggable) -- inferred equivalent call
	UpdateResizable(ChatSettings.WindowResizable)
	UpdateShowChannelsBar(ChatSettings.ShowChannelsBar) -- inferred equivalent call

	ChatSettings.SettingsChanged:connect(function(kind, visible)
		if kind == "WindowDraggable" then
			UpdateDraggable(visible) -- inferred equivalent call
		elseif kind == "WindowResizable" then
			UpdateResizable(visible)
		elseif kind == "ChatChannelsTabTextSize" then
			UpdateChatChannelsTabTextSize(visible) -- inferred equivalent call
		elseif kind == "ChatBarTextSize" then
			UpdateChatBarTextSize(visible)
		elseif kind == "ShowChannelsBar" then
			UpdateShowChannelsBar(visible) -- inferred equivalent call
		end
	end)

	self.GuiObject = frame

	self.GuiObjects.BaseFrame = frame
	self.GuiObjects.ChatBarParentFrame = chatBarParentFrame
	self.GuiObjects.ChannelsBarParentFrame = channelsBarParentFrame
	self.GuiObjects.ChatChannelParentFrame = chatChannelParentFrame
	self.GuiObjects.ChatResizerFrame = imageButton
	self.GuiObjects.ResizeIcon = imageLabel
	self:AnimGuiObjects()
end

function class:GetChatBar()
	return self.ChatBar
end

function class:RegisterChatBar(chatBar)
	self.ChatBar = chatBar
	self.ChatBar:CreateGuiObjects(self.GuiObjects.ChatBarParentFrame)
end

function class:RegisterChannelsBar(channelsBar)
	self.ChannelsBar = channelsBar
	self.ChannelsBar:CreateGuiObjects(self.GuiObjects.ChannelsBarParentFrame)
end

function class:RegisterMessageLogDisplay(messageLogDisplay)
	self.MessageLogDisplay = messageLogDisplay
	self.MessageLogDisplay.GuiObject.Parent = self.GuiObjects.ChatChannelParentFrame
end

function class:AddChannel(text)
	if self:GetChannel(text) then
		error("Channel '" .. text .. "' already exists!")
		return
	end

	local chatChannel = ChatChannel.new(text, self.MessageLogDisplay)
	self.Channels[text:lower()] = chatChannel

	chatChannel:SetActive(false)

	local channelTab = self.ChannelsBar:AddChannelTab(text)
	channelTab.NameTag.MouseButton1Click:connect(function()
		self:SwitchCurrentChannel(text)
	end)

	chatChannel:RegisterChannelTab(channelTab)

	return chatChannel
end

function class:GetFirstChannel()
	for _, channel in pairs(self.Channels) do
		return channel
	end
	return nil
end

function class:RemoveChannel(targetChannel)
	if not self:GetChannel(targetChannel) then
		error("Channel '" .. targetChannel .. "' does not exist!")
	end

	local text = targetChannel:lower()

	local flag = false
	if self.Channels[text] == self:GetCurrentChannel() then
		flag = true

		self:SwitchCurrentChannel(nil)
	end

	self.Channels[text]:Destroy()
	self.Channels[text] = nil

	self.ChannelsBar:RemoveChannelTab(targetChannel)

	if flag then
		local hasChannel = self:GetChannel(ChatSettings.GeneralChannelName) ~= nil
		local flag2 = text == ChatSettings.GeneralChannelName:lower()

		local name

		if hasChannel and not flag2 then
			name = ChatSettings.GeneralChannelName
		else
			local firstChannel = self:GetFirstChannel()
			name = firstChannel and firstChannel.Name or nil
		end

		self:SwitchCurrentChannel(name)
	end

	if not ChatSettings.ShowChannelsBar and self.ChatBar.TargetChannel == targetChannel then
		self.ChatBar:SetChannelTarget(ChatSettings.GeneralChannelName)
	end
end

function class:GetChannel(text)
	return text and self.Channels[text:lower()] or nil
end

function class:GetTargetMessageChannel()
	if not ChatSettings.ShowChannelsBar then
		return self.ChatBar.TargetChannel
	end
	local currentChannel = self:GetCurrentChannel()
	return currentChannel and currentChannel.Name
end

function class:GetCurrentChannel()
	return self.CurrentChannel
end

function class:SwitchCurrentChannel(p)
	if not ChatSettings.ShowChannelsBar then
		local channel = self:GetChannel(p)
		if channel then
			self.ChatBar:SetChannelTarget(channel.Name)
		end

		p = ChatSettings.GeneralChannelName
	end

	local currentChannel = self:GetCurrentChannel()
	local channel = self:GetChannel(p)
	if channel == nil then
		error(string.format("Channel '%s' does not exist.", p))
	end

	if channel ~= currentChannel then
		if currentChannel then
			currentChannel:SetActive(false)
			local channelTab = self.ChannelsBar:GetChannelTab(currentChannel.Name)
			channelTab:SetActive(false)
		end

		if channel then
			channel:SetActive(true)
			local channelTab = self.ChannelsBar:GetChannelTab(channel.Name)
			channelTab:SetActive(true)
		end

		self.CurrentChannel = channel
	end
end

function class:UpdateFrameVisibility()
	self.GuiObject.Visible = self.Visible and self.CoreGuiEnabled
end

function class:GetVisible()
	return self.Visible
end

function class:SetVisible(visible)
	self.Visible = visible
	self:UpdateFrameVisibility()
end

function class:GetCoreGuiEnabled()
	return self.CoreGuiEnabled
end

function class:SetCoreGuiEnabled(coreGuiEnabled)
	self.CoreGuiEnabled = coreGuiEnabled
	self:UpdateFrameVisibility()
end

function class:EnableResizable()
	self.GuiObjects.ChatResizerFrame.Active = true
end

function class:DisableResizable()
	self.GuiObjects.ChatResizerFrame.Active = false
end

function class:FadeOutBackground(p)
	self.ChannelsBar:FadeOutBackground(p)
	self.MessageLogDisplay:FadeOutBackground(p)
	self.ChatBar:FadeOutBackground(p)

	self.AnimParams.Background_TargetTransparency = 1
	self.AnimParams.Background_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(p)
end

function class:FadeInBackground(p)
	self.ChannelsBar:FadeInBackground(p)
	self.MessageLogDisplay:FadeInBackground(p)
	self.ChatBar:FadeInBackground(p)

	self.AnimParams.Background_TargetTransparency = 0.6
	self.AnimParams.Background_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(p)
end

function class:FadeOutText(p)
	self.MessageLogDisplay:FadeOutText(p)
	self.ChannelsBar:FadeOutText(p)
end

function class:FadeInText(p)
	self.MessageLogDisplay:FadeInText(p)
	self.ChannelsBar:FadeInText(p)
end

function class:AnimGuiObjects()
	self.GuiObjects.ChatChannelParentFrame.BackgroundTransparency = self.AnimParams.Background_CurrentTransparency
	self.GuiObjects.ChatResizerFrame.BackgroundTransparency = self.AnimParams.Background_CurrentTransparency
	self.GuiObjects.ResizeIcon.ImageTransparency = self.AnimParams.Background_CurrentTransparency
end

function class:InitializeAnimParams()
	self.AnimParams.Background_TargetTransparency = 0.6
	self.AnimParams.Background_CurrentTransparency = 0.6
	self.AnimParams.Background_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(0)
end

function class:Update(p)
	self.ChatBar:Update(p)
	self.ChannelsBar:Update(p)
	self.MessageLogDisplay:Update(p)

	self.AnimParams.Background_CurrentTransparency = CurveUtil:Expt(
		self.AnimParams.Background_CurrentTransparency,
		self.AnimParams.Background_TargetTransparency,
		self.AnimParams.Background_NormalizedExptValue,
		p
	)

	self:AnimGuiObjects()
end

function ChatWindow.new()
	local self = setmetatable({}, class)

	self.GuiObject = nil
	self.GuiObjects = {}

	self.ChatBar = nil
	self.ChannelsBar = nil
	self.MessageLogDisplay = nil

	self.Channels = {}
	self.CurrentChannel = nil

	self.Visible = true
	self.CoreGuiEnabled = true

	self.AnimParams = {}

	self:InitializeAnimParams()

	return self
end

return ChatWindow