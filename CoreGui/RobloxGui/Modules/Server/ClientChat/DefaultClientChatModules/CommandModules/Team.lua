local Players = game:GetService("Players")

local lowers = { "/team ", "/t ", "% " }

function IsTeamCommand(text): boolean
	for i = 1, #lowers do
		local lower = lowers[i]
		if string.sub(text, 1, lower:len()):lower() == lower then
			return true
		end
	end
	return false
end

local class = {}
class.__index = class

local Util = require(script.Parent:WaitForChild("Util"))

local class2 = {}

function class:EnterTeamChat()
	self.TeamChatEntered = true
	self.MessageModeButton.Size = UDim2.new(0, 1000, 1, 0)
	self.MessageModeButton.Text = "[Team]"
	self.MessageModeButton.TextColor3 = self:GetTeamChatColor()

	local x = self.MessageModeButton.TextBounds.X
	self.MessageModeButton.Size = UDim2.new(0, x, 1, 0)
	self.TextBox.Size = UDim2.new(1, -x, 1, 0)
	self.TextBox.Position = UDim2.new(0, x, 0, 0)
	self.OriginalTeamText = self.TextBox.Text
	self.TextBox.Text = " "
end

function class:TextUpdated()
	local text = self.TextBox.Text
	if not self.TeamChatEntered then
		if IsTeamCommand(text) then
			self:EnterTeamChat()
		end
	elseif text == "" then
		self.MessageModeButton.Text = ""
		self.MessageModeButton.Size = UDim2.new(0, 0, 0, 0)
		self.TextBox.Size = UDim2.new(1, 0, 1, 0)
		self.TextBox.Position = UDim2.new(0, 0, 0, 0)
		self.TextBox.Text = ""

		self.TeamChatEntered = false

		self.ChatBar:ResetCustomState()
		self.ChatBar:CaptureFocus()
	end
end

function class:GetMessage()
	if self.TeamChatEntered then
		return "/t " .. self.TextBox.Text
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

function class:GetTeamChatColor()
	local localPlayer = Players.LocalPlayer
	if localPlayer.Team then
		return localPlayer.Team.TeamColor.Color
	end
	if self.ChatSettings.DefaultChannelNameColor then
		return self.ChatSettings.DefaultChannelNameColor
	end
	return Color3.fromRGB(35, 76, 142)
end

function class2.new(chatWindow, chatBar, chatSettings)
	local self = setmetatable({}, class)
	self.Destroyed = false
	self.ChatWindow = chatWindow
	self.ChatBar = chatBar
	self.ChatSettings = chatSettings
	self.TextBox = chatBar:GetTextBox()
	self.MessageModeButton = chatBar:GetMessageModeTextButton()
	self.OriginalTeamText = ""
	self.TeamChatEntered = false

	self.MessageModeConnection = self.MessageModeButton.MouseButton1Click:connect(function()
		local text = self.TextBox.Text
		if string.sub(text, 1, 1) == " " then
			text = string.sub(text, 2)
		end
		self.ChatBar:ResetCustomState()
		self.ChatBar:SetTextBoxText(text)
		self.ChatBar:CaptureFocus()
	end)

	self:EnterTeamChat()

	return self
end

function ProcessMessage(text, chatWindow, chatBar, chatSettings)
	if chatBar.TargetChannel == "Team" then
		return
	end

	if IsTeamCommand(text) then
		return class2.new(chatWindow, chatBar, chatSettings)
	end
	return nil
end

return {
	[Util.KEY_COMMAND_PROCESSOR_TYPE] = Util.IN_PROGRESS_MESSAGE_PROCESSOR,
	[Util.KEY_PROCESSOR_FUNCTION] = ProcessMessage,
}