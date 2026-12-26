local parent = script.Parent
local LoadSlices = require(parent.LoadSlices)

local UserInputService = game:GetService("UserInputService")
local ExperienceStateRecordingService = game:GetService("ExperienceStateRecordingService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local ControlScrubber = {}

function computePercentX(absolutePosition, absoluteSize, x)
	local x2 = absolutePosition.X
	local x3 = x2 + absoluteSize.X
	return (x - x2) / (x3 - x2)
end

function ControlScrubber.jumpTo(gui)
	local playbackPercentage = computePercentX(
		gui.ScrubberLoadProgress.AbsolutePosition,
		gui.ScrubberLoadProgress.AbsoluteSize,
		mouse.X
	)

	if playbackPercentage < 0 or playbackPercentage > 1 then
		local percentX = computePercentX(
			gui.ScrubberButton.AbsolutePosition,
			gui.ScrubberButton.AbsoluteSize,
			mouse.X
		)
		LoadSlices.loadNoncontiguousSlice(gui, percentX)
		return
	end
	ExperienceStateRecordingService:SetPlaybackPercentage(playbackPercentage)
end

function ControlScrubber.setupControl(gui)
	gui.ScrubberButton.MouseMoved:Connect(function()
		local isMouseButtonPressed = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		if not isMouseButtonPressed then
			return
		end
		ControlScrubber.jumpTo(gui)
	end)

	gui.ScrubberButton.MouseButton1Down:Connect(function()
		ControlScrubber.jumpTo(gui)
	end)
end

return ControlScrubber