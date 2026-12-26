local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local GetFFlagMomentsTTSStartTimePositioning = require(MomentsCreation.Flags.GetFFlagMomentsTTSStartTimePositioning)

local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function VoicePreviewLayer(p)
	local controller = p.controller

	local ttsAudio = controller.ttsAudio
	assert(ttsAudio ~= nil, "VoicePreviewLayer requires controller.ttsAudio")

	local state, setState = useState(controller.getActiveTool(false))
	local state2, setState2 = useState(controller.getEffectiveTTS(false))

	local state3, setState3 = useState(ttsAudio.getIsLoaded(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setState(controller.getActiveTool(p))
			setState2(controller.getEffectiveTTS(p))
			setState3(ttsAudio.getIsLoaded(p))
		end)
	end, { controller, ttsAudio })

	local ref = useRef(false)
	local ref2 = useRef(0)

	local isVoice = state ~= nil and state.kind == "voice"
	local flag = not isVoice and state2 ~= nil

	local text = if state2 ~= nil then `{state2.text}:{state2.voiceId}` else ""

	local startTime = state2 ~= nil and state2.startTime or 0

	useEffect(function()
		if not flag or state2 == nil then
			return
		end
		ttsAudio.generate(state2.text, state2.voiceId)
	end, { flag, text })

	useEffect(function()
		if isVoice and ref.current then
			ttsAudio.pause()
			ref.current = false
		end
	end, { isVoice })

	local state4, setState4 = useState(controller.preview.playback.getIsPlaying(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setState4(controller.preview.playback.getIsPlaying(p))
		end)
	end, { controller })

	useEffect(function()
		if not flag or state2 == nil then
			return
		end

		local isLoaded = ttsAudio.getIsLoaded(false)
		if not isLoaded then
			return
		end

		local timeLength = ttsAudio.getTimeLength(false)
		if timeLength <= 0 then
			return
		end

		local startTime = state2.startTime or 0
		local sum = startTime + timeLength

		local position = controller.preview.playback.getPosition(false)
		if state4 and position >= startTime and position < sum then
			local difference = position - startTime
			local timePosition = ttsAudio.getTimePosition(false)
			if math.abs(timePosition - difference) > 0.1 then
				ttsAudio.seek(difference)
			end
			ttsAudio.play()
			ref.current = true
		elseif (not state4 or GetFFlagMomentsTTSStartTimePositioning) and ref.current then
			ttsAudio.pause()
			ref.current = false
		end

		return function()
			if ref.current then
				ttsAudio.pause()
				ref.current = false
			end
		end
	end, { flag, text, startTime, state4, state3 })

	useEffect(function()
		if not flag or state2 == nil then
			return
		end

		local startTime = state2.startTime or 0

		return Signals.createEffect(function(p)
			local position = controller.preview.playback.getPosition(p)
			local current = ref2.current
			ref2.current = position

			local isLoaded = ttsAudio.getIsLoaded(false)
			if not isLoaded or not controller.preview.playback.getIsPlaying(false) then
				return
			end

			local timeLength = ttsAudio.getTimeLength(false)
			if timeLength <= 0 then
				return
			end
			local sum = startTime + timeLength
			local flag = position >= startTime and position < sum

			if current - position > 0.5 then
				if flag then
					ttsAudio.seek(position - startTime)
					ttsAudio.play()
					ref.current = true
				elseif GetFFlagMomentsTTSStartTimePositioning then
					ttsAudio.pause()
					ref.current = false
				end
			elseif GetFFlagMomentsTTSStartTimePositioning and current < startTime and flag then
				ttsAudio.seek(position - startTime)
				ttsAudio.play()
				ref.current = true
			end
		end)
	end, { flag, text, startTime })

	return nil
end

return VoicePreviewLayer