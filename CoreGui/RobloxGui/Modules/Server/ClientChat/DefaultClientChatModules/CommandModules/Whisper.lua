local Util = require(script.Parent:WaitForChild("Util"))
local ChatSettings = require(script.Parent.Parent:WaitForChild("ChatSettings"))

local Players = game:GetService("Players")

local ChatLocalization

pcall(function()
	ChatLocalization = require(game:GetService("Chat").ClientChatModules.ChatLocalization)
end)

local localPlayer = Players.LocalPlayer
while localPlayer == nil do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local class = {}
class.__index = class

local class2 = {}

function class:TrimWhisperCommand(text): string?
	if string.sub(text, 1, 3):lower() == "/w " then
		return string.sub(text, 4)
	elseif string.sub(text, 1, 9):lower() == "/whisper " then
		return string.sub(text, 10)
	end
	return nil
end

function class:TrimWhiteSpace(trimmedWhisperCommand)
	local text = string.gsub(trimmedWhisperCommand, "%s+", "")
	return text, trimmedWhisperCommand[#trimmedWhisperCommand] == " "
end

function class:ShouldAutoCompleteNames()
	if ChatSettings.WhisperCommandAutoCompletePlayerNames ~= nil then
		return ChatSettings.WhisperCommandAutoCompletePlayerNames
	end
	return true
end

function class:GetWhisperingPlayer(text)
	text = text:lower()
	local trimmedWhisperCommand = self:TrimWhisperCommand(text)
	if trimmedWhisperCommand then
		local trimmedWhiteSpace, v = self:TrimWhiteSpace(trimmedWhisperCommand)
		local names = {}
		local displayNamesByPlayer = {}
		local players = Players:GetPlayers()
		for i = 1, #players do
			if players[i] ~= localPlayer then
				local name = players[i].Name:lower()
				if string.sub(name, 1, string.len(trimmedWhiteSpace)) == trimmedWhiteSpace then
					names[players[i]] = players[i].Name:lower()
				end

				if ChatSettings.WhisperByDisplayName then
					local displayName = players[i].DisplayName:lower()
					if string.sub(displayName, 1, string.len(trimmedWhiteSpace)) == trimmedWhiteSpace then
						displayNamesByPlayer[players[i]] = displayName
					end
				end
			end
		end

		local count = 0
		local v2
		local v3
		for k, name in pairs(names) do
			count += 1
			v2 = k
			v3 = name
			if name == trimmedWhiteSpace and v then
				return k
			end
		end

		if ChatSettings.WhisperByDisplayName then
			for k, displayName in pairs(displayNamesByPlayer) do
				if v2 ~= k then
					count += 1
					v2 = k
					v3 = displayName
				end
			end
		end

		if count == 1 then
			if self:ShouldAutoCompleteNames() then
				return v2
			elseif v3 == trimmedWhiteSpace then
				return v2
			end
		end
	end
	return nil
end

function class:GetWhisperChanneNameColor()
	if self.ChatSettings.WhisperChannelNameColor then
		return self.ChatSettings.WhisperChannelNameColor
	end
	return Color3.fromRGB(102, 14, 102)
end

function class:EnterWhisperState(player)
	self.PlayerNameEntered = true
	self.PlayerName = player.Name
	self.PlayerDisplayName = player.DisplayName

	self.MessageModeButton.Size = UDim2.new(0, 1000, 1, 0)

	local text
	if ChatSettings.PlayerDisplayNamesEnabled and ChatSettings.WhisperByDisplayName then
		text = string.format("[To %s]", player.DisplayName)
	else
		text = string.format("[To %s]", player.Name)
	end

	if ChatLocalization.tryLocalize then
		text = ChatLocalization:tryLocalize(text)
	end
	self.MessageModeButton.Text = text

	self.MessageModeButton.TextColor3 = self:GetWhisperChanneNameColor()

	local x = math.ceil(self.MessageModeButton.TextBounds.X)
	self.MessageModeButton.Size = UDim2.new(0, x, 1, 0)
	self.TextBox.Size = UDim2.new(1, -x, 1, 0)
	self.TextBox.Position = UDim2.new(0, x, 0, 0)
	self.TextBox.Text = " "
end

function class:TextUpdated()
	local text = self.TextBox.Text
	if not self.PlayerNameEntered then
		local whisperingPlayer = self:GetWhisperingPlayer(text)
		if whisperingPlayer then
			self:EnterWhisperState(whisperingPlayer)
		end
	elseif text == "" then
		self.MessageModeButton.Text = ""
		self.MessageModeButton.Size = UDim2.new(0, 0, 0, 0)
		self.TextBox.Size = UDim2.new(1, 0, 1, 0)
		self.TextBox.Position = UDim2.new(0, 0, 0, 0)
		self.TextBox.Text = ""

		self.PlayerNameEntered = false

		self.ChatBar:ResetCustomState()
		self.ChatBar:CaptureFocus()
	end
end

function class:GetMessage()
	if self.PlayerNameEntered then
		return "/w " .. self.PlayerName .. " " .. self.TextBox.Text
	end
	return self.TextBox.Text
end

function class:ProcessCompletedMessage(): boolean
	return false
end

function class:Destroy()
	self.MessageModeConnection:disconnect()
	self.Destroyed = true
end

function class2.new(chatWindow, chatBar, chatSettings, p)
	local self = setmetatable({}, class)
	self.Destroyed = false
	self.ChatWindow = chatWindow
	self.ChatBar = chatBar
	self.ChatSettings = chatSettings
	self.TextBox = chatBar:GetTextBox()
	self.MessageModeButton = chatBar:GetMessageModeTextButton()
	self.OriginalWhisperText = ""
	self.PlayerNameEntered = false

	self.MessageModeConnection = self.MessageModeButton.MouseButton1Click:connect(function()
		local text = self.TextBox.Text
		if string.sub(text, 1, 1) == " " then
			text = string.sub(text, 2)
		end
		self.ChatBar:ResetCustomState()
		self.ChatBar:SetTextBoxText(text)
		self.ChatBar:CaptureFocus()
	end)

	if p then
		self:EnterWhisperState(p)
	else
		self:TextUpdated()
	end

	return self
end

function ProcessMessage(text, chatWindow, chatBar, chatSettings)
	if string.sub(text, 1, 3):lower() == "/w " or string.sub(text, 1, 9):lower() == "/whisper " then
		return class2.new(chatWindow, chatBar, chatSettings)
	end
	return nil
end

function CreateCustomState(p, chatWindow, chatBar, chatSettings)
	return class2.new(chatWindow, chatBar, chatSettings, p)
end

return {
	[Util.KEY_COMMAND_PROCESSOR_TYPE] = Util.IN_PROGRESS_MESSAGE_PROCESSOR,
	[Util.KEY_PROCESSOR_FUNCTION] = ProcessMessage,
	CustomStateCreator = CreateCustomState,
}