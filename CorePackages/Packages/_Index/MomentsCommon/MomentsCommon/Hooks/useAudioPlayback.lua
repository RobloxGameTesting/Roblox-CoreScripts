local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Players = game:GetService("Players")

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local useToggleState = require(MomentsCommon.Hooks.useToggleState)

local Types = require(MomentsCommon.Types)

local LocalPlayer = Players.LocalPlayer

local function assetIdAsContent(asset: number?): string? -- 1 equivalent call inferred from this helper
	if not asset then
		return nil
	end

	return `rbxassetid://{asset}`
end

local v = {
	autoplay = false,
	looping = false,
	playbackRegion = NumberRange.new(0, math.huge),
}

local function useAudioPlayback(flag: boolean, asset: number?, options)
	local union = Cryo.Dictionary.union(v, options or {})

	local ref = useRef(nil)

	local toggleState = useToggleState(union.autoplay)
	local toggleState2 = useToggleState(false)

	local timeLength, setTimeLength = useState(0)
	local timePosition, setTimePosition = useState(0)

	local duration, setDuration = useState(0)
	local elapsed, setElapsed = useState(0)

	local seek = useCallback(function(x: number)
		local current = ref.current
		if current then
			local timePosition = math.clamp(x + union.playbackRegion.Min, 0, timeLength)
			current.TimePosition = timePosition
		end
	end, { timeLength, union.playbackRegion })

	local callback = useCallback(function()
		if not flag then
			return
		end

		local current = ref.current
		if current then
			setElapsed(current.TimePosition - union.playbackRegion.Min)
			setTimePosition(current.TimePosition)
		end
	end, { flag, asset, union.playbackRegion })

	asset = useMemo(function()
		return assetIdAsContent(asset) -- inferred equivalent call
	end, { asset })

	useEffect(function()
		if not asset then
			return
		end

		local folder = Instance.new("Folder")
		folder.Name = `AudioPlayback_{asset}`

		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Asset = asset
		audioPlayer.PlaybackRegion = union.playbackRegion
		audioPlayer.Looping = union.looping or false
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
		task.spawn(function()
			folder.Parent = LocalPlayer:WaitForChild("PlayerGui")
		end)

		return function()
			folder:Destroy()
		end
	end, { asset })

	useEffect(function()
		local current = ref.current
		if current then
			current.PlaybackRegion = union.playbackRegion
			current.TimePosition = 0
		end
	end, { union.playbackRegion })

	useEffect(function()
		local difference = union.playbackRegion.Max - union.playbackRegion.Min
		setDuration(math.min(difference, timeLength))
	end, { timeLength, union.playbackRegion })

	useEffect(function()
		local current = ref.current

		if current then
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
	end, { asset, toggleState.enabled })

	useEffect(function()
		local current = ref.current

		if current then
			if toggleState2.enabled or not toggleState.enabled then
				current.Volume = 0
			else
				current.Volume = 0.2
			end
		end
	end, { toggleState2.enabled, toggleState.enabled })

	local callback2 = useCallback(function()
		toggleState.disable()
	end, {})

	useEffect(function()
		local connections = {}

		if ref.current then
			table.insert(connections, game:GetService("RunService").RenderStepped:Connect(callback))
			table.insert(connections, ref.current.Ended:Connect(callback2))
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { callback, callback2 })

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