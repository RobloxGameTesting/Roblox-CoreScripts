local ChatBar = {}

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local localPlayer = Players.LocalPlayer

while not localPlayer do
	Players.PlayerAdded:wait()
	localPlayer = Players.LocalPlayer
end

local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local parent = script.Parent
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))
local CurveUtil = require(parent:WaitForChild("CurveUtil"))

local CommandModules = ClientChatModules:WaitForChild("CommandModules")
local Whisper = require(CommandModules:WaitForChild("Whisper"))

require(parent:WaitForChild("MessageSender"))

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

local class = {}
class.__index = class

function class:CreateGuiObjects(chatBarParentFrame)
	self.ChatBarParentFrame = chatBarParentFrame

	local frame = Instance.new("Frame")
	frame.Selectable = false
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 0.6
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = ChatSettings.ChatBarBackGroundColor
	frame.Parent = chatBarParentFrame

	local boxFrame = Instance.new("Frame")
	boxFrame.Selectable = false
	boxFrame.Name = "BoxFrame"
	boxFrame.BackgroundTransparency = 0.6
	boxFrame.BorderSizePixel = 0
	boxFrame.BackgroundColor3 = ChatSettings.ChatBarBoxColor
	boxFrame.Size = UDim2.new(1, -14, 1, -14)
	boxFrame.Position = UDim2.new(0, 7, 0, 7)
	boxFrame.Parent = frame

	local frame2 = Instance.new("Frame")
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.new(1, -10, 1, -10)
	frame2.Position = UDim2.new(0, 5, 0, 5)
	frame2.Parent = boxFrame

	local chatBar = Instance.new("TextBox")
	chatBar.Selectable = ChatSettings.GamepadNavigationEnabled
	chatBar.Name = "ChatBar"
	chatBar.BackgroundTransparency = 1
	chatBar.Size = UDim2.new(1, 0, 1, 0)
	chatBar.Position = UDim2.new(0, 0, 0, 0)
	chatBar.TextSize = ChatSettings.ChatBarTextSize
	chatBar.Font = ChatSettings.ChatBarFont
	chatBar.TextColor3 = ChatSettings.ChatBarTextColor
	chatBar.TextTransparency = 0.4
	chatBar.TextStrokeTransparency = 1
	chatBar.ClearTextOnFocus = false
	chatBar.TextXAlignment = Enum.TextXAlignment.Left
	chatBar.TextYAlignment = Enum.TextYAlignment.Top
	chatBar.TextWrapped = true
	chatBar.Text = ""
	chatBar.Parent = frame2

	local messageMode = Instance.new("TextButton")
	messageMode.Selectable = false
	messageMode.Name = "MessageMode"
	messageMode.BackgroundTransparency = 1
	messageMode.Position = UDim2.new(0, 0, 0, 0)
	messageMode.TextSize = ChatSettings.ChatBarTextSize
	messageMode.Font = ChatSettings.ChatBarFont
	messageMode.TextXAlignment = Enum.TextXAlignment.Left
	messageMode.TextWrapped = true
	messageMode.Text = ""
	messageMode.Size = UDim2.new(0, 0, 0, 0)
	messageMode.TextYAlignment = Enum.TextYAlignment.Center
	messageMode.TextColor3 = self:GetDefaultChannelNameColor()
	messageMode.Visible = true
	messageMode.Parent = frame2

	local textLabel = Instance.new("TextLabel")
	textLabel.Selectable = false
	textLabel.TextWrapped = true
	textLabel.BackgroundTransparency = 1
	textLabel.Size = chatBar.Size
	textLabel.Position = chatBar.Position
	textLabel.TextSize = chatBar.TextSize
	textLabel.Font = chatBar.Font
	textLabel.TextColor3 = chatBar.TextColor3
	textLabel.TextTransparency = chatBar.TextTransparency
	textLabel.TextStrokeTransparency = chatBar.TextStrokeTransparency
	textLabel.TextXAlignment = chatBar.TextXAlignment
	textLabel.TextYAlignment = chatBar.TextYAlignment
	textLabel.Text = "..."
	textLabel.Parent = frame2

	self.GuiObject = frame
	self.TextBox = chatBar
	self.TextLabel = textLabel

	self.GuiObjects.BaseFrame = frame
	self.GuiObjects.TextBoxFrame = boxFrame
	self.GuiObjects.TextBox = chatBar
	self.GuiObjects.TextLabel = textLabel
	self.GuiObjects.MessageModeTextButton = messageMode

	self:AnimGuiObjects()
	self:SetUpTextBoxEvents(chatBar, textLabel, messageMode)
	if self.UserHasChatOff then
		self:DoLockChatBar()
	end
	self.eGuiObjectsChanged:Fire()
end

function class:DoLockChatBar()
	if self.TextLabel then
		if localPlayer.UserId > 0 then
			self.TextLabel.Text = ChatLocalization:Get(
				"GameChat_ChatMessageValidator_SettingsError",
				"To chat in game, turn on chat in your Privacy Settings."
			)
		else
			self.TextLabel.Text = ChatLocalization:Get(
				"GameChat_SwallowGuestChat_Message",
				"Sign up to chat in game."
			)
		end
		self:CalculateSize()
	end
	if self.TextBox then
		self.TextBox.Active = false
		self.TextBox.Focused:connect(function()
			self.TextBox:ReleaseFocus()
		end)
	end
end

function class:SetUpTextBoxEvents(chatBar, textLabel, messageMode)
	for k, textBoxConnection in pairs(self.TextBoxConnections) do
		textBoxConnection:disconnect()
		self.TextBoxConnections[k] = nil
	end

	self.TextBoxConnections.UserInputBegan = UserInputService.InputBegan:connect(function(input, _)
		if input.KeyCode == Enum.KeyCode.Backspace and self:IsFocused() and chatBar.Text == "" then
			self:SetChannelTarget(ChatSettings.GeneralChannelName)
		end
	end)

	self.TextBoxConnections.TextBoxChanged = chatBar.Changed:connect(function(kind)
		if kind == "AbsoluteSize" then
			self:CalculateSize()
			return
		end

		if kind ~= "Text" then
			return
		end

		self:CalculateSize()

		if utf8.len(utf8.nfcnormalize(chatBar.Text)) > ChatSettings.MaximumMessageLength then
			chatBar.Text = self.PreviousText
		else
			self.PreviousText = chatBar.Text
		end

		if self.InCustomState then
			self.CustomState:TextUpdated()
		else
			local customState = self.CommandProcessor:ProcessInProgressChatMessage(chatBar.Text, self.ChatWindow, self)
			if customState then
				self.InCustomState = true
				self.CustomState = customState
			end
		end
	end)

	local function UpdateOnFocusStatusChanged(flag) -- 2 equivalent calls inferred from this helper
		if flag or chatBar.Text ~= "" then
			textLabel.Visible = false
		else
			textLabel.Visible = true
		end
	end

	self.TextBoxConnections.MessageModeClick = messageMode.MouseButton1Click:connect(function()
		if messageMode.Text ~= "" then
			self:SetChannelTarget(ChatSettings.GeneralChannelName)
		end
	end)

	self.TextBoxConnections.TextBoxFocused = chatBar.Focused:connect(function()
		if not self.UserHasChatOff then
			self:CalculateSize()
			UpdateOnFocusStatusChanged(true) -- inferred equivalent call
		end
	end)

	self.TextBoxConnections.TextBoxFocusLost = chatBar.FocusLost:connect(function(_, inputObject)
		self:CalculateSize()
		if inputObject and inputObject.KeyCode == Enum.KeyCode.Escape then
			chatBar.Text = ""
		end
		UpdateOnFocusStatusChanged(false) -- inferred equivalent call
	end)
end

function class:GetTextBox()
	return self.TextBox
end

function class:GetMessageModeTextButton()
	return self.GuiObjects.MessageModeTextButton
end

function class:GetMessageModeTextLabel()
	return self:GetMessageModeTextButton()
end

function class:IsFocused()
	if self.UserHasChatOff then
		return false
	end

	return self:GetTextBox():IsFocused()
end

function class:GetVisible()
	return self.GuiObject.Visible
end

function class:CaptureFocus()
	if not self.UserHasChatOff then
		self:GetTextBox():CaptureFocus()
	end
end

function class:ReleaseFocus(p)
	self:GetTextBox():ReleaseFocus(p)
end

function class:ResetText()
	self:GetTextBox().Text = ""
end

function class:SetText(text)
	self:GetTextBox().Text = text
end

function class:GetEnabled()
	return self.GuiObject.Visible
end

function class:SetEnabled(visible)
	if self.UserHasChatOff then
		self.GuiObject.Visible = true
	else
		self.GuiObject.Visible = visible
	end
end

function class:SetTextLabelText(text)
	if not self.UserHasChatOff then
		self.TextLabel.Text = text
	end
end

function class:SetTextBoxText(text)
	self.TextBox.Text = text
end

function class:GetTextBoxText()
	return self.TextBox.Text
end

function class:ResetSize()
	self.TargetYSize = 0
	self:TweenToTargetYSize()
end

local function measureSize(data) -- 2 equivalent calls inferred from this helper
	return TextService:GetTextSize(
		data.Text,
		data.TextSize,
		data.Font,
		Vector2.new(data.AbsoluteSize.X, 10000)
	)
end

function class:CalculateSize()
	if self.CalculatingSizeLock then
		return
	end
	self.CalculatingSizeLock = true
	local textSize, y

	if self:IsFocused() or self.TextBox.Text ~= "" then
		textSize = self.TextBox.TextSize
		y = measureSize(self.TextBox).Y -- inferred equivalent call
	else
		textSize = self.TextLabel.TextSize
		y = measureSize(self.TextLabel).Y -- inferred equivalent call
	end

	local targetYSize = y - textSize
	if self.TargetYSize ~= targetYSize then
		self.TargetYSize = targetYSize
		self:TweenToTargetYSize()
	end

	self.CalculatingSizeLock = false
end

function class:TweenToTargetYSize()
	local udim = UDim2.new(1, 0, 1, self.TargetYSize)
	local size = self.GuiObject.Size

	local y = self.GuiObject.AbsoluteSize.Y
	self.GuiObject.Size = udim
	local y2 = self.GuiObject.AbsoluteSize.Y
	self.GuiObject.Size = size

	local difference = math.abs(y2 - y)
	local clamped = math.min(1, difference * (1 / self.TweenPixelsPerSecond))

	local success = pcall(function()
		self.GuiObject:TweenSize(udim, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, clamped, true)
	end)
	if not success then
		self.GuiObject.Size = udim
	end
end

function class:SetTextSize(textSize)
	if not self:IsInCustomState() then
		if self.TextBox then
			self.TextBox.TextSize = textSize
		end
		if self.TextLabel then
			self.TextLabel.TextSize = textSize
		end
	end
end

function class:GetDefaultChannelNameColor()
	if ChatSettings.DefaultChannelNameColor then
		return ChatSettings.DefaultChannelNameColor
	end
	return Color3.fromRGB(35, 76, 142)
end

function class:SetChannelTarget(targetChannel)
	local messageModeTextButton = self.GuiObjects.MessageModeTextButton
	local textBox = self.TextBox
	local textLabel = self.TextLabel

	self.TargetChannel = targetChannel

	if not self:IsInCustomState() then
		if targetChannel ~= ChatSettings.GeneralChannelName then
			messageModeTextButton.Size = UDim2.new(0, 1000, 1, 0)
			local currentTargetChannel = targetChannel
			if ChatLocalization.tryLocalize then
				currentTargetChannel = ChatLocalization:tryLocalize(targetChannel)
			end
			messageModeTextButton.Text = string.format("[%s] ", currentTargetChannel)

			local channelNameColor = self:GetChannelNameColor(targetChannel)
			if channelNameColor then
				messageModeTextButton.TextColor3 = channelNameColor
			else
				messageModeTextButton.TextColor3 = self:GetDefaultChannelNameColor()
			end

			local x = messageModeTextButton.TextBounds.X
			messageModeTextButton.Size = UDim2.new(0, x, 1, 0)
			textBox.Size = UDim2.new(1, -x, 1, 0)
			textBox.Position = UDim2.new(0, x, 0, 0)
			textLabel.Size = UDim2.new(1, -x, 1, 0)
			textLabel.Position = UDim2.new(0, x, 0, 0)
		else
			messageModeTextButton.Text = ""
			messageModeTextButton.Size = UDim2.new(0, 0, 0, 0)
			textBox.Size = UDim2.new(1, 0, 1, 0)
			textBox.Position = UDim2.new(0, 0, 0, 0)
			textLabel.Size = UDim2.new(1, 0, 1, 0)
			textLabel.Position = UDim2.new(0, 0, 0, 0)
		end
	end
end

function class:IsInCustomState()
	return self.InCustomState
end

function class:ResetCustomState()
	if self.InCustomState then
		self.CustomState:Destroy()
		self.CustomState = nil
		self.InCustomState = false

		self.ChatBarParentFrame:ClearAllChildren()
		self:CreateGuiObjects(self.ChatBarParentFrame)
		self:SetTextLabelText(
			ChatLocalization:Get(
				"GameChat_ChatMain_ChatBarText",
				'To chat click here or press "/" key'
			)
		)
	end
end

function class:EnterWhisperState(player)
	self:ResetCustomState()
	if Whisper.CustomStateCreator then
		self.CustomState = Whisper.CustomStateCreator(
			player,
			self.ChatWindow,
			self,
			ChatSettings
		)
		self.InCustomState = true
	else
		local name
		if ChatSettings.PlayerDisplayNamesEnabled then
			name = player.DisplayName
		else
			name = player.Name
		end

		self:SetText("/w " .. name)
	end
	self:CaptureFocus()
end

function class:GetCustomMessage()
	if self.InCustomState then
		return self.CustomState:GetMessage()
	end
	return nil
end

function class:CustomStateProcessCompletedMessage(_)
	if self.InCustomState then
		return self.CustomState:ProcessCompletedMessage()
	end
	return false
end

function class:FadeOutBackground(p)
	self.AnimParams.Background_TargetTransparency = 1
	self.AnimParams.Background_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(p)
	self:FadeOutText(p)
end

function class:FadeInBackground(p)
	self.AnimParams.Background_TargetTransparency = 0.6
	self.AnimParams.Background_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(p)
	self:FadeInText(p)
end

function class:FadeOutText(p)
	self.AnimParams.Text_TargetTransparency = 1
	self.AnimParams.Text_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(p)
end

function class:FadeInText(p)
	self.AnimParams.Text_TargetTransparency = 0.4
	self.AnimParams.Text_NormalizedExptValue = CurveUtil:NormalizedDefaultExptValueInSeconds(p)
end

function class:AnimGuiObjects()
	self.GuiObject.BackgroundTransparency = self.AnimParams.Background_CurrentTransparency
	self.GuiObjects.TextBoxFrame.BackgroundTransparency = self.AnimParams.Background_CurrentTransparency

	self.GuiObjects.TextLabel.TextTransparency = self.AnimParams.Text_CurrentTransparency
	self.GuiObjects.TextBox.TextTransparency = self.AnimParams.Text_CurrentTransparency
	self.GuiObjects.MessageModeTextButton.TextTransparency = self.AnimParams.Text_CurrentTransparency
end

function class:InitializeAnimParams()
	self.AnimParams.Text_TargetTransparency = 0.4
	self.AnimParams.Text_CurrentTransparency = 0.4
	self.AnimParams.Text_NormalizedExptValue = 1

	self.AnimParams.Background_TargetTransparency = 0.6
	self.AnimParams.Background_CurrentTransparency = 0.6
	self.AnimParams.Background_NormalizedExptValue = 1
end

function class:Update(p)
	self.AnimParams.Text_CurrentTransparency = CurveUtil:Expt(
		self.AnimParams.Text_CurrentTransparency,
		self.AnimParams.Text_TargetTransparency,
		self.AnimParams.Text_NormalizedExptValue,
		p
	)
	self.AnimParams.Background_CurrentTransparency = CurveUtil:Expt(
		self.AnimParams.Background_CurrentTransparency,
		self.AnimParams.Background_TargetTransparency,
		self.AnimParams.Background_NormalizedExptValue,
		p
	)

	self:AnimGuiObjects()
end

function class:SetChannelNameColor(text, textColor)
	self.ChannelNameColors[text] = textColor
	if self.GuiObjects.MessageModeTextButton.Text == text then
		self.GuiObjects.MessageModeTextButton.TextColor3 = textColor
	end
end

function class:GetChannelNameColor(targetChannel)
	return self.ChannelNameColors[targetChannel]
end

function ChatBar.new(commandProcessor, chatWindow)
	local self = setmetatable({}, class)

	self.GuiObject = nil
	self.ChatBarParentFrame = nil
	self.TextBox = nil
	self.TextLabel = nil
	self.GuiObjects = {}
	self.eGuiObjectsChanged = Instance.new("BindableEvent")
	self.GuiObjectsChanged = self.eGuiObjectsChanged.Event
	self.TextBoxConnections = {}
	self.PreviousText = ""

	self.InCustomState = false
	self.CustomState = nil

	self.TargetChannel = nil
	self.CommandProcessor = commandProcessor
	self.ChatWindow = chatWindow

	self.TweenPixelsPerSecond = 500
	self.TargetYSize = 0

	self.AnimParams = {}
	self.CalculatingSizeLock = false

	self.ChannelNameColors = {}

	self.UserHasChatOff = false

	self:InitializeAnimParams()

	ChatSettings.SettingsChanged:connect(function(kind, textSize)
		if kind == "ChatBarTextSize" then
			self:SetTextSize(textSize)
		end
	end)

	coroutine.wrap(function()
		local success, result = pcall(function()
			return Chat:CanUserChatAsync(localPlayer.UserId)
		end)
		if (success and (RunService:IsStudio() or result)) == false then
			self.UserHasChatOff = true
			self:DoLockChatBar()
		end
	end)()

	return self
end

return ChatBar