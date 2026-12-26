local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local React = require(Packages.React)
local VideoCaptureService = game:GetService("VideoCaptureService")
local FaceAnimatorService = game:GetService("FaceAnimatorService")
local FaceChatUtils = require(script.Parent.Parent.Utils.FaceChatUtils)

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local analytics = require(RobloxGui.Modules.SelfView.Analytics).new()

local TrackerMode = Enum.TrackerMode

local trackerMode = FaceChatUtils.getTrackerMode()
local lastIsVideo = trackerMode == TrackerMode.Video or trackerMode == TrackerMode.AudioVideo
local lastIsAudio = trackerMode == TrackerMode.Audio or trackerMode == TrackerMode.AudioVideo

return function()
	local state, setState = React.useState(TrackerMode.None)

	local callback = React.useCallback(function()
		local trackerMode = FaceChatUtils.getTrackerMode()

		local isVideo = trackerMode == TrackerMode.Video or trackerMode == TrackerMode.AudioVideo
		if isVideo ~= lastIsVideo then
			analytics:reportCamState(isVideo)
			lastIsVideo = isVideo
		end
		local isAudio = trackerMode == TrackerMode.Audio or trackerMode == TrackerMode.AudioVideo
		if isAudio ~= lastIsAudio then
			analytics:reportMicState(isAudio)
			lastIsAudio = isAudio
		end

		setState(trackerMode)
	end)

	React.useEffect(function()
		if VideoCaptureService then
			callback()
			local startedConnection = VideoCaptureService.Started:Connect(callback)
			local stoppedConnection = VideoCaptureService.Stopped:Connect(callback)
			local devicesChangedConnection = VideoCaptureService.DevicesChanged:Connect(callback)

			local videoAnimationEnabledChangedConnection = FaceAnimatorService:GetPropertyChangedSignal("VideoAnimationEnabled")
				:Connect(callback)

			local audioAnimationEnabledChangedConnection = FaceAnimatorService:GetPropertyChangedSignal("AudioAnimationEnabled")
				:Connect(callback)
			return function()
				startedConnection:Disconnect()
				stoppedConnection:Disconnect()
				devicesChangedConnection:Disconnect()
				videoAnimationEnabledChangedConnection:Disconnect()
				audioAnimationEnabledChangedConnection:Disconnect()
			end
		end
		return function() end
	end, {})

	return state
end