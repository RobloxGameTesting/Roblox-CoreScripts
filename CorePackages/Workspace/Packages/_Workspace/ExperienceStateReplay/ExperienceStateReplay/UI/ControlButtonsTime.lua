local ExperienceStateRecordingService = game:GetService("ExperienceStateRecordingService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent
local ButtonAssets = require(parent.ButtonAssets)
local CreateButtonsTime = require(parent.CreateButtonsTime)

local ControlButtonsTime = {}

function ControlButtonsTime.setupControl(self)
	self.connections = {}

	function self.SetPlaying()
		self.state.Playing = true
		self.PlayButton.Image = ButtonAssets.PauseButton

		ExperienceStateRecordingService:SetPlaybackMode(Enum.ExperienceStateRecordingPlaybackMode.Playing)
	end

	function self.SetPaused()
		self.state.Playing = false
		self.PlayButton.Image = ButtonAssets.PlayButton

		ExperienceStateRecordingService:SetPlaybackMode(Enum.ExperienceStateRecordingPlaybackMode.Stopped)
	end

	function self.ControlButtons(button)
		self.StopButton.ImageColor3 = CreateButtonsTime.regularColor
		self.StopButton:SetAttribute("useHoverColor", true)
		self.ReverseButton.ImageColor3 = CreateButtonsTime.regularColor
		self.ReverseButton:SetAttribute("useHoverColor", true)
		self.state.Reversing = false
		if button ~= self.PlayButton then
			self.PlayButton.ImageColor3 = CreateButtonsTime.regularColor
		end

		if button == self.PlayButton then
			if self.state.Playing then
				self.SetPaused()
			else
				self.SetPlaying()
			end
		elseif button == self.StopButton then
			self.StopButton:SetAttribute("useHoverColor", false)
			self.StopButton.ImageColor3 = CreateButtonsTime.clickColor
			self.LoadingOverlay.Visible = true
			self.LoadingLabel.Text = "Returning To Replay Browser"
			self.state.Loading = true
			ReplicatedStorage:WaitForChild("TeleportRequest"):FireServer()
		elseif button == self.ReverseButton then
			self.state.Reversing = true
			self.SetPaused()
			self.ReverseButton:SetAttribute("useHoverColor", false)
			self.ReverseButton.ImageColor3 = CreateButtonsTime.clickColor

			ExperienceStateRecordingService:SetPlaybackMode(Enum.ExperienceStateRecordingPlaybackMode.Rewinding)
		end
	end

	self.connections.PlayListener = self.PlayButton.MouseButton1Click:Connect(
		function()
			self.ControlButtons(self.PlayButton)
		end
	)
	self.connections.StopListener = self.StopButton.MouseButton1Click:Connect(
		function()
			self.ControlButtons(self.StopButton)
		end
	)
	self.connections.ReverseListener = self.ReverseButton.MouseButton1Click:Connect(
		function()
			self.ControlButtons(self.ReverseButton)
		end
	)

	UserInputService.InputBegan:Connect(function(input, _)
		if input.KeyCode == Enum.KeyCode.Space then
			self.ControlButtons(self.PlayButton)
		elseif input.KeyCode == Enum.KeyCode.R then
			self.ControlButtons(self.ReverseButton)
		elseif input.KeyCode == Enum.KeyCode.X then
			self.ControlButtons(self.StopButton)
		end
	end)
end

return ControlButtonsTime