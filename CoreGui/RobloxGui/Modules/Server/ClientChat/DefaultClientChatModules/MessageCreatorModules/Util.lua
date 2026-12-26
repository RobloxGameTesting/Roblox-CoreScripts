local v = false
local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFixOverlappingRtlChatMessages2")
end)
if success then
	v = result
end

local TextService = game:GetService("TextService")

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local parent = script.Parent.Parent
local ChatSettings = require(parent:WaitForChild("ChatSettings"))
local ChatConstants = require(parent:WaitForChild("ChatConstants"))

local class = {}
local class2 = {}
class2.__index = class2

function class2:GetStringTextBounds(text, font, fontSize, frameSize)
	frameSize = frameSize or Vector2.new(10000, 10000)
	return TextService:GetTextSize(text, fontSize, font, frameSize)
end

function class2:GetMessageHeight(data, guiObject, x)
	x = x or guiObject.AbsoluteSize.X
	local text = if v then data.ContentText else data.Text
	local stringTextBounds = self:GetStringTextBounds(text, data.Font, data.TextSize, Vector2.new(x, 1000))
	if stringTextBounds.Y ~= math.floor(stringTextBounds.Y) then
		return stringTextBounds.Y + 1
	end

	return stringTextBounds.Y
end

function class2:GetNumberOfSpaces(text, font, fontSize): number
	local stringTextBounds = self:GetStringTextBounds(text, font, fontSize)
	local stringTextBounds2 = self:GetStringTextBounds(" ", font, fontSize)
	return math.ceil(stringTextBounds.X / stringTextBounds2.X)
end

function class2:CreateLeadingSpaces(count): string
	if v then
		return '<font dir="ltr">' .. string.rep(" ", count) .. "</font>"
	end
	return string.rep(" ", count)
end

function class2:SanitizeForRichText(text)
	if v then
		return string.gsub(text, "%p", {
			["<"] = "&lt;",
			[">"] = "&gt;",
			["&"] = "&amp;",
		})
	end
	return text
end

function class2:CreateBaseMessage(text, font, textSize, textColor)
	local frame = self:GetFromObjectPool("Frame")
	frame.Selectable = false
	frame.Size = UDim2.new(1, 0, 0, 18)
	frame.Visible = true
	frame.BackgroundTransparency = 1

	local textLabel = self:GetFromObjectPool("TextLabel")
	textLabel.Selectable = false
	textLabel.Size = UDim2.new(1, -14, 1, 0)
	textLabel.Position = UDim2.new(0, 8, 0, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = font
	textLabel.TextSize = textSize
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Top
	textLabel.TextTransparency = 0
	textLabel.TextStrokeTransparency = 0.75
	textLabel.TextColor3 = textColor
	textLabel.TextWrapped = true
	textLabel.ClipsDescendants = true
	textLabel.Text = text
	textLabel.Visible = true
	textLabel.RichText = if v then true else false
	textLabel.Parent = frame

	return frame, textLabel
end

function class2:AddNameButtonToBaseMessage(parent, textColor, text, childName)
	local stringTextBounds = self:GetStringTextBounds(text, parent.Font, parent.TextSize)
	local textButton = self:GetFromObjectPool("TextButton")
	textButton.Selectable = false
	textButton.Size = UDim2.new(0, stringTextBounds.X, 0, stringTextBounds.Y)
	textButton.Position = UDim2.new(0, 0, 0, 0)
	textButton.BackgroundTransparency = 1
	textButton.Font = parent.Font
	textButton.TextSize = parent.TextSize
	textButton.TextXAlignment = parent.TextXAlignment
	textButton.TextYAlignment = parent.TextYAlignment
	textButton.TextTransparency = parent.TextTransparency
	textButton.TextStrokeTransparency = parent.TextStrokeTransparency
	textButton.TextColor3 = textColor
	textButton.Text = text
	textButton.Visible = true
	textButton.Parent = parent

	local mouseButton1ClickConnection = textButton.MouseButton1Click:connect(function()
		self:NameButtonClicked(textButton, childName)
	end)

	local changedConnection
	changedConnection = textButton.Changed:connect(function(kind)
		if kind == "Parent" then
			mouseButton1ClickConnection:Disconnect()
			changedConnection:Disconnect()
		end
	end)

	return textButton
end

function class2:AddTranslationButtonToBaseMessage(parent)
	local x = math.floor(parent.TextSize * 0.9)
	local vector2 = Vector2.new(x, x)
	local imageButton = self:GetFromObjectPool("ImageButton")
	imageButton.Selectable = false
	imageButton.Size = UDim2.new(0, vector2.X, 0, vector2.Y)
	imageButton.Position = UDim2.new(0, 0, 0, 0)
	imageButton.BackgroundTransparency = 1
	imageButton.Visible = false
	imageButton.Parent = parent
	imageButton.Image = "rbxasset://textures/translateIcon.png"
	imageButton.HoverImage = "rbxasset://textures/translateIconDark.png"
	imageButton.PressedImage = "rbxasset://textures/translateIconDark.png"

	return imageButton
end

function class2:AddChannelButtonToBaseMessage(parent, textColor, text, p)
	local stringTextBounds = self:GetStringTextBounds(text, parent.Font, parent.TextSize)
	local textButton = self:GetFromObjectPool("TextButton")
	textButton.Selectable = false
	textButton.Size = UDim2.new(0, stringTextBounds.X, 0, stringTextBounds.Y)
	textButton.Position = UDim2.new(0, 0, 0, 0)
	textButton.BackgroundTransparency = 1
	textButton.Font = parent.Font
	textButton.TextSize = parent.TextSize
	textButton.TextXAlignment = parent.TextXAlignment
	textButton.TextYAlignment = parent.TextYAlignment
	textButton.TextTransparency = parent.TextTransparency
	textButton.TextStrokeTransparency = parent.TextStrokeTransparency
	textButton.TextColor3 = textColor
	textButton.Text = text
	textButton.Visible = true
	textButton.Parent = parent

	local mouseButton1ClickConnection = textButton.MouseButton1Click:connect(function()
		self:ChannelButtonClicked(textButton, p)
	end)

	local changedConnection
	changedConnection = textButton.Changed:connect(function(kind)
		if kind == "Parent" then
			mouseButton1ClickConnection:Disconnect()
			changedConnection:Disconnect()
		end
	end)

	return textButton
end

function class2:AddTagLabelToBaseMessage(parent, textColor, text)
	local stringTextBounds = self:GetStringTextBounds(text, parent.Font, parent.TextSize)
	local textLabel = self:GetFromObjectPool("TextLabel")
	textLabel.Selectable = false
	textLabel.Size = UDim2.new(0, stringTextBounds.X, 0, stringTextBounds.Y)
	textLabel.Position = UDim2.new(0, 0, 0, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = parent.Font
	textLabel.TextSize = parent.TextSize
	textLabel.TextXAlignment = parent.TextXAlignment
	textLabel.TextYAlignment = parent.TextYAlignment
	textLabel.TextTransparency = parent.TextTransparency
	textLabel.TextStrokeTransparency = parent.TextStrokeTransparency
	textLabel.TextColor3 = textColor
	textLabel.Text = text
	textLabel.Visible = true
	textLabel.Parent = parent

	return textLabel
end

function GetWhisperChannelPrefix()
	if ChatConstants.WhisperChannelPrefix then
		return ChatConstants.WhisperChannelPrefix
	end
	return "To "
end

function class2:NameButtonClicked(_, childName)
	if not self.ChatWindow then
		return
	end

	if ChatSettings.ClickOnPlayerNameToWhisper then
		local player = Players:FindFirstChild(childName)
		if player and player ~= localPlayer then
			local text = GetWhisperChannelPrefix() .. childName
			if self.ChatWindow:GetChannel(text) then
				self.ChatBar:ResetCustomState()
				local targetMessageChannel = self.ChatWindow:GetTargetMessageChannel()
				if targetMessageChannel ~= text then
					self.ChatWindow:SwitchCurrentChannel(text)
				end

				local text2 = "/w " .. childName
				self.ChatBar:SetText(text2)

				self.ChatBar:CaptureFocus()
			elseif not self.ChatBar:IsInCustomState() then
				local text2 = "/w " .. childName
				self.ChatBar:SetText(text2)

				self.ChatBar:CaptureFocus()
			end
		end
	end
end

function class2:ChannelButtonClicked(_, p)
	if not self.ChatWindow then
		return
	end

	if ChatSettings.ClickOnChannelNameToSetMainChannel and self.ChatWindow:GetChannel(p) then
		self.ChatBar:ResetCustomState()
		local targetMessageChannel = self.ChatWindow:GetTargetMessageChannel()
		if targetMessageChannel ~= p then
			self.ChatWindow:SwitchCurrentChannel(p)
		end
		self.ChatBar:ResetText()
		self.ChatBar:CaptureFocus()
	end
end

function class2:RegisterChatWindow(chatWindow)
	self.ChatWindow = chatWindow
	self.ChatBar = chatWindow:GetChatBar()
end

function class2:GetFromObjectPool(className)
	if self.ObjectPool == nil then
		return Instance.new(className)
	end
	return self.ObjectPool:GetInstance(className)
end

function class2:RegisterObjectPool(objectPool)
	self.ObjectPool = objectPool
end

function class2:CreateFadeFunctions(items)
	local valuesByKey = {}
	for currents, item in pairs(items) do
		valuesByKey[currents] = {}
		for k, v in pairs(item) do
			valuesByKey[currents][k] = {
				Target = v.FadedIn,
				Current = currents[k],
				NormalizedExptValue = 1,
			}
		end
	end

	local function FadeInFunction(p, object)
		for k, value in pairs(valuesByKey) do
			for k2, v in pairs(value) do
				v.Target = items[k][k2].FadedIn
				v.NormalizedExptValue = object:NormalizedDefaultExptValueInSeconds(p)
			end
		end
	end

	local function FadeOutFunction(p, object)
		for k, value in pairs(valuesByKey) do
			for k2, v in pairs(value) do
				v.Target = items[k][k2].FadedOut
				v.NormalizedExptValue = object:NormalizedDefaultExptValueInSeconds(p)
			end
		end
	end

	local function AnimGuiObjects()
		for k, value in pairs(valuesByKey) do
			for k2, v in pairs(value) do
				k[k2] = v.Current
			end
		end
	end

	local function UpdateAnimFunction(p, object)
		for _, value in pairs(valuesByKey) do
			for _, v in pairs(value) do
				v.Current = object:Expt(
					v.Current,
					v.Target,
					v.NormalizedExptValue,
					p
				)
			end
		end

		AnimGuiObjects()
	end

	return FadeInFunction, FadeOutFunction, UpdateAnimFunction
end

function class2:NewBindableEvent(name)
	local bindableEvent = Instance.new("BindableEvent")
	bindableEvent.Name = name
	return bindableEvent
end

function class2:RegisterGuiRoot() end

function class.new()
	local self = setmetatable({}, class2)

	self.ObjectPool = nil
	self.ChatWindow = nil

	self.DEFAULT_MESSAGE_CREATOR = "UnknownMessage"
	self.MESSAGE_CREATOR_MODULES_VERSION = 1

	self.KEY_MESSAGE_TYPE = "MessageType"
	self.KEY_CREATOR_FUNCTION = "MessageCreatorFunc"

	self.KEY_BASE_FRAME = "BaseFrame"
	self.KEY_BASE_MESSAGE = "BaseMessage"
	self.KEY_UPDATE_TEXT_FUNC = "UpdateTextFunction"
	self.KEY_GET_HEIGHT = "GetHeightFunction"
	self.KEY_FADE_IN = "FadeInFunction"
	self.KEY_FADE_OUT = "FadeOutFunction"
	self.KEY_UPDATE_ANIMATION = "UpdateAnimFunction"

	return self
end

return class.new()