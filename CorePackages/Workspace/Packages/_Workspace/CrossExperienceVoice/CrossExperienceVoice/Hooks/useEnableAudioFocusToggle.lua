local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")

local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)
local SharedFlags = dependencies.SharedFlags

local fFlagEnableCrossExperienceVoiceCaptureMute = SharedFlags.GetFFlagEnableCrossExperienceVoiceCaptureMute()
local fFlagEnableVoiceChatMute = SharedFlags.GetFFlagEnableVoiceChatMuteForVideoCaptures()

local CaptureService = if fFlagEnableVoiceChatMute then game:GetService("CaptureService") else nil

local React = dependencies.React
local Cryo = dependencies.Cryo

local function useIsCapturingVideo()
	local state, setState = React.useState(CaptureService and CaptureService:IsCapturingVideo())

	React.useEffect(function()
		if not CaptureService then
			return
		end

		local videoCaptureInProgressConnection = CaptureService.VideoCaptureInProgress:Connect(function(flag: boolean)
			setState(flag)
		end)

		return function()
			if CaptureService then
				videoCaptureInProgressConnection:Disconnect()
			end
		end
	end, {})

	return state
end

local function useEnableAudioFocusToggle()
	local state, setState = React.useState({})
	local isCapturingVideo = false
	if fFlagEnableCrossExperienceVoiceCaptureMute and fFlagEnableVoiceChatMute then
		isCapturingVideo = useIsCapturingVideo()
	end

	local callback = React.useCallback(function(key)
		if not state[key] then
			local joined = Cryo.Dictionary.join(state, { [key] = true })
			setState(joined)
		end
	end, { state })

	local callback2 = React.useCallback(function(key)
		if state[key] then
			local joined = Cryo.Dictionary.join(state, { [key] = nil })
			setState(joined)
		end
	end, { state })

	React.useEffect(function()
		if not audioFocusManagement then
			return
		end
		local success, result = pcall(function()
			return game:GetService("AudioFocusService")
		end)
		if not success or not result then
			return
		end

		local set = {}
		local registeredContexts = result:GetRegisteredContexts()
		for k, _ in pairs(registeredContexts) do
			set[k] = true
		end
		setState(set)

		local onContextRegisteredConnection = result.OnContextRegistered:Connect(callback)
		local onContextUnregisteredConnection = result.OnContextUnregistered:Connect(callback2)

		return function()
			if onContextRegisteredConnection then
				onContextRegisteredConnection:Disconnect()
			end
			if onContextUnregisteredConnection then
				onContextUnregisteredConnection:Disconnect()
			end
		end
	end, {})

	return state[1] and state[2] and not isCapturingVideo
end

return useEnableAudioFocusToggle