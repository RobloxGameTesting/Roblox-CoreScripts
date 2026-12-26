local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local useToggleState = require(MomentsCommon.Hooks.useToggleState)

local Signal = require(MomentsCommon.Utils.Signal)

local Types = require(MomentsCommon.Types)

local v = {
	autoplay = false,
	looping = false,
	playbackRegion = NumberRange.new(0, math.huge),
}

local function useVideoPlayback(flag: boolean, videoContent, options)
	local union = Cryo.Dictionary.union(v, options or {})

	local ref = useRef(nil)

	local toggleState = useToggleState(false)
	local toggleState2 = useToggleState(union.autoplay)
	local toggleState3 = useToggleState(false)

	local timeLength, setTimeLength = useState(0)
	local timePosition, setTimePosition = useState(0)

	local duration, setDuration = useState(0)
	local elapsed, setElapsed = useState(0)

	local ref2 = useRef(Signal.new())
	local ref3 = useRef(Signal.new())

	local seek = useCallback(function(x: number)
		local current = ref.current
		if current then
			local timePosition = math.clamp(x + union.playbackRegion.Min, 0, timeLength)
			current.TimePosition = timePosition
		end
	end, { timeLength, union.playbackRegion })

	local callback = useCallback(function()
		local current = ref.current
		if current then
			ref3.current:fire()
			local difference = union.playbackRegion.Max - union.playbackRegion.Min
			current.Volume = if toggleState3.enabled then 0 else 0.2
			setDuration(math.min(difference, current.TimeLength))
			setTimeLength(current.TimeLength)
		end
	end, { union.playbackRegion, toggleState3.enabled })

	local callback2 = useCallback(function()
		if not flag then
			return
		end

		local current = ref.current
		if current then
			setElapsed(current.TimePosition - union.playbackRegion.Min)
			setTimePosition(current.TimePosition)
		end
	end, { flag, union.playbackRegion })

	local callback3 = useCallback(function()
		if not ref.current then
			return
		end

		local current = ref.current
		current.TimePosition = union.playbackRegion.Min

		ref2.current:fire()
	end, { union.playbackRegion })

	useEffect(function()
		local current = ref.current
		if not current then
			return
		end

		if videoContent then
			current.VideoContent = videoContent
		end
	end, { toggleState.enabled, videoContent })

	useEffect(function()
		local current = ref.current
		if not current then
			return
		end

		local loadedConnection = current.Loaded:Connect(callback)
		local renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(callback2)
		local didLoopConnection = current.DidLoop:Connect(callback3)

		return function()
			loadedConnection:Disconnect()
			renderSteppedConnection:Disconnect()
			didLoopConnection:Disconnect()
		end
	end, { toggleState.enabled, callback2, callback, callback3 })

	useEffect(function()
		local current = ref.current
		if current then
			current.Looped = union.looping
		end
	end, { toggleState.enabled, union.looping })

	useEffect(function()
		local current = ref.current
		if current then
			current.Playing = toggleState2.enabled
		end
	end, { toggleState.enabled, toggleState2.enabled })

	useEffect(function()
		local current = ref.current
		if current then
			current.Volume = if toggleState3.enabled then 0 else 0.2
		end
	end, { toggleState.enabled, toggleState3.enabled })

	useEffect(function()
		local current = ref.current
		if not current then
			return
		end

		if timePosition >= union.playbackRegion.Max + 0.001 then
			if not toggleState2.enabled then
				timePosition = union.playbackRegion.Max
			elseif union.looping then
				current.TimePosition = union.playbackRegion.Min
				ref2.current:fire()
			else
				toggleState2.disable()
			end
		end

		if timePosition < union.playbackRegion.Min - 0.001 then
			current.TimePosition = union.playbackRegion.Min
		end
	end, {
		timePosition,
		union.playbackRegion,
		union.looping,
		toggleState2.disable,
	})

	useEffect(function()
		local current = ref.current
		if current then
			local difference = union.playbackRegion.Max - union.playbackRegion.Min
			setDuration(math.min(difference, current.TimeLength))
		end
	end, { union.playbackRegion })

	local updateRef = useCallback(function(current)
		toggleState.toggle()
		ref.current = current
	end, { toggleState.toggle })

	return {
		timeline = {
			duration = duration,
			elapsed = elapsed,
			seek = seek,
			timeLength = timeLength,
			timePosition = timePosition,
		},
		playback = {
			isPlaying = toggleState2.enabled,
			pause = toggleState2.disable,
			play = toggleState2.enable,
			toggle = toggleState2.toggle,
		},
		volume = {
			isMuted = toggleState3.enabled,
			mute = toggleState3.enable,
			unmute = toggleState3.disable,
			toggle = toggleState3.toggle,
		},
		onVideoDidLoopSignalRef = ref2,
		onVideoLoadedSignalRef = ref3,
		ref = ref,
		updateRef = updateRef,
	}
end

return useVideoPlayback