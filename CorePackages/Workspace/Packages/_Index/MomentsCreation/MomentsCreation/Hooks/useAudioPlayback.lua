local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local fadeVolume = require(MomentsCreation.Audio.fadeVolume)
local startAudioOnLoad = require(MomentsCreation.Audio.startAudioOnLoad)
local GetFFlagMomentsTTSAudioOverlay = require(MomentsCreation.Flags.GetFFlagMomentsTTSAudioOverlay)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local useToggleState = MomentsCommon.Hooks.useToggleState

local LocalPlayer = Players.LocalPlayer

local function assetIdAsContent(p: number?): string? -- 1 equivalent call inferred from this helper
	if p == nil then
		return nil
	end
	return `rbxassetid://{p}`
end

local function useAudioPlayback(flag: boolean, p: number?, options)
	local options2 = options or {}
	local autoplay = options2.autoplay ~= nil and options2.autoplay
	local looping = options2.looping ~= nil and options2.looping
	local playbackRegion = options2.playbackRegion or NumberRange.new(0, math.huge)
	local duckScalar = if options2.duckScalar ~= nil then options2.duckScalar else 1

	local ref = useRef(nil)

	local toggleState = useToggleState(autoplay)
	local toggleState2 = useToggleState(false)
	local ref2 = useRef(toggleState.enabled)

	ref2.current = toggleState.enabled

	local timeLength, setTimeLength = useState(0)
	local timePosition, setTimePosition = useState(0)
	local duration, setDuration = useState(0)
	local elapsed, setElapsed = useState(0)

	local asset = useMemo(function()
		return assetIdAsContent(p) -- inferred equivalent call
	end, { p })

	local seek = useCallback(function(x: number)
		local current = ref.current
		if current then
			current.TimePosition = math.clamp(x + playbackRegion.Min, 0, timeLength)
		end
	end, { timeLength, playbackRegion })

	local callback = useCallback(function()
		if not flag then
			return
		end
		local current = ref.current
		if current then
			setElapsed(current.TimePosition - playbackRegion.Min)
			setTimePosition(current.TimePosition)
		end
	end, { flag, playbackRegion })

	useEffect(function()
		if asset == nil then
			return
		end

		local folder = Instance.new("Folder")
		folder.Name = `AudioPlayback_{asset}`

		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Asset = asset
		audioPlayer.PlaybackRegion = playbackRegion
		audioPlayer.Looping = looping
		audioPlayer.Parent = folder
		audioPlayer.Volume = 0.2

		local function updateTimeLength() -- 1 equivalent call inferred from this helper
			setTimeLength(audioPlayer.TimeLength)
		end
		audioPlayer:GetPropertyChangedSignal("TimeLength"):Connect(updateTimeLength)
		updateTimeLength() -- inferred equivalent call

		local audioDeviceOutput = Instance.new("AudioDeviceOutput")
		audioDeviceOutput.Parent = folder

		local wire = Instance.new("Wire")
		wire.SourceInstance = audioPlayer
		wire.TargetInstance = audioDeviceOutput
		wire.Parent = folder

		ref.current = audioPlayer
		local connection = startAudioOnLoad(audioPlayer, function()
			return ref2.current
		end)

		local flag = false
		task.spawn(function()
			local playerGui = LocalPlayer:WaitForChild("PlayerGui")
			if flag then
				return
			end
			folder.Parent = playerGui
		end)

		return function()
			flag = true
			if connection ~= nil then
				connection:Disconnect()
			end
			folder:Destroy()
		end
	end, { asset })

	useEffect(function()
		local current = ref.current
		if current then
			current.PlaybackRegion = playbackRegion
			if current.IsReady then
				current.TimePosition = playbackRegion.Min
			end
		end
	end, { playbackRegion })

	useEffect(function()
		setDuration(math.min(playbackRegion.Max - playbackRegion.Min, timeLength))
	end, { timeLength, playbackRegion })

	useEffect(function()
		local current = ref.current
		if current then
			if not current.IsReady then
				current.PlaybackSpeed = 0
				return
			end
			if toggleState.enabled then
				current.PlaybackSpeed = 1
				if not current.IsPlaying then
					current:Play()
				end
			else
				current.PlaybackSpeed = 0
				if current.IsPlaying then
					current:Stop()
				end
			end
		end
	end, { toggleState.enabled, asset })

	useEffect(function()
		if GetFFlagMomentsTTSAudioOverlay then
			return
		end
		local current = ref.current
		if current ~= nil then
			current.Volume = if toggleState2.enabled or not toggleState.enabled then 0 else 0.2
		end
	end, { toggleState2.enabled, toggleState.enabled })

	useEffect(function()
		if not GetFFlagMomentsTTSAudioOverlay then
			return
		end
		local current = ref.current
		if current ~= nil then
			if toggleState2.enabled or not toggleState.enabled then
				fadeVolume(current, 0, true)
			else
				fadeVolume(current, 0.2 * duckScalar)
			end
		end
	end, { toggleState2.enabled, toggleState.enabled, duckScalar, asset })

	local callback2 = useCallback(function()
		toggleState.disable()
	end, {})

	useEffect(function()
		local connections = {}
		local current = ref.current
		if current then
			table.insert(connections, RunService.RenderStepped:Connect(callback))
			table.insert(connections, current.Ended:Connect(callback2))
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { callback, callback2, asset })

	return {
		timeline = {
			duration = duration,
			elapsed = elapsed,
			seek = seek,
			timeLength = timeLength,
			timePosition = timePosition,
		},
		playback = {
			isPlaying = toggleState.enabled,
			pause = toggleState.disable,
			play = toggleState.enable,
			toggle = toggleState.toggle,
		},
		volume = {
			isMuted = toggleState2.enabled,
			mute = toggleState2.enable,
			unmute = toggleState2.disable,
			toggle = toggleState2.toggle,
		},
		ref = ref,
	}
end

return useAudioPlayback