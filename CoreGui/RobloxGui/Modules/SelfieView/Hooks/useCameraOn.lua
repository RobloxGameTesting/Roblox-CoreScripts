local useTrackerMode = require(script.Parent.useTrackerMode)

local function useCameraOn(): boolean
	local trackerMode = useTrackerMode()
	return trackerMode == Enum.TrackerMode.Video or trackerMode == Enum.TrackerMode.AudioVideo
end

return useCameraOn