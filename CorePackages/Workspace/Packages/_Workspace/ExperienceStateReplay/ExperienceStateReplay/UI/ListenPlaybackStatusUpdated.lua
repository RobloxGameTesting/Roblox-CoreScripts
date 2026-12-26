local ExperienceStateRecordingService = game:GetService("ExperienceStateRecordingService")

local parent = script.Parent
local SecondsToTimeStr = require(parent.SecondsToTimeStr)

local ListenPlaybackStatusUpdated = {}

function ListenPlaybackStatusUpdated.setupListener(data)
	ExperienceStateRecordingService.PlaybackStatusUpdated:Connect(function(xScale, _)
		data.ScrubberPlayProgress.Size = UDim2.new(xScale, 0, 1, 0)
		if data.loadedLengthSeconds and data.replayToLoadedStartSeconds then
			data.CurrentTimeLabel.Text = SecondsToTimeStr.convertSecondsToTimeStr(
				xScale * data.loadedLengthSeconds + data.replayToLoadedStartSeconds
			)
		end
	end)
end

return ListenPlaybackStatusUpdated