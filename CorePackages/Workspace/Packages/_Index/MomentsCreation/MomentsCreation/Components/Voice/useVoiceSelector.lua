local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo

local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local voiceCatalog = require(MomentsCreation.Components.Voice.voiceCatalog)
local createTTSAudioManager = require(MomentsCreation.Audio.createTTSAudioManager)
local DialogType = require(MomentsCreation.Enums.DialogType)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local EventNames = MomentsCommon.Analytics.EventNames

local FStringMomentsTTSPreviewText = require(MomentsCreation.Flags.FStringMomentsTTSPreviewText)

local function trimWhitespace(text: string): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("^%s*(.-)%s*$", "%1"))
end

local function useVoiceSelector(data)
	local controller = data.controller
	local playback = controller.preview.playback
	local ttsAudio = controller.ttsAudio
	assert(ttsAudio ~= nil, "useVoiceSelector requires controller.ttsAudio")
	local setSelectedVoiceId = controller.setSelectedVoiceId
	local selectedVoiceId = data.selectedVoiceId
	local text = data.text
	local canGenerate = data.canGenerate
	local onCreateVoiceover = data.onCreateVoiceover
	local lastGeneratedTextRef = data.lastGeneratedTextRef

	local createPreviewAudio = data.createPreviewAudio or function()
		return createTTSAudioManager(nil, controller.ttsAudioParent)
	end
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(false)

	local result = useMemo(function()
		local signal, set = Signals.createSignal(nil)
		return { get = signal, set = set }
	end, {})

	local function ensurePreviewAudio() -- 1 equivalent call inferred from this helper
		local current = ref.current
		if current ~= nil then
			return current
		end
		local previewAudio = createPreviewAudio()
		ref.current = previewAudio
		ref2.current = Signals.createEffect(function(p)
			local state = previewAudio.getState(p)
			if state == "ready" and ref3.current then
				ref3.current = false
				previewAudio.seek(0)
				previewAudio.play()
			end

			if state ~= "loading" then
				result.set(nil)
			end
		end)
		return previewAudio
	end

	useEffect(function()
		return function()
			if ref2.current ~= nil then
				ref2.current()
				ref2.current = nil
			end
			if ref.current ~= nil then
				ref.current.destroy()
				ref.current = nil
			end
		end
	end, {})

	local onAudition = useCallback(function(voice_id: number)
		fireAnalyticsEvent(
			EventNames.EditingFlowVoicePreviewPlayed,
			makeCreationEventFields.makeVoiceEventFields({ voice_id = tostring(voice_id) })
		)
		local v = trimWhitespace(text) -- inferred equivalent call
		if v == "" then
			v = FStringMomentsTTSPreviewText
		end
		ttsAudio.pause()
		local previewAudio = ensurePreviewAudio() -- inferred equivalent call
		if
			previewAudio.getState(false) ~= "loading"
			and previewAudio.getLoadedVoiceId(false) == voice_id
			and previewAudio.getLoadedText(false) == v
		then
			previewAudio.seek(0)
			previewAudio.play()
			return
		end
		ref3.current = true
		result.set(voice_id)
		previewAudio.generate(v, voice_id)
	end, { text })

	local callback = useCallback(function()
		ref3.current = false
		if ref.current ~= nil then
			ref.current.pause()
		end
		result.set(nil)
	end, { result })

	local ref4 = React.useRef(false)

	local onClose = useCallback(function()
		callback()
		controller.dismissModal()
		if ref4.current then
			ref4.current = false
			playback.play()
		end
	end, { controller, playback, callback })

	local onSelect = useCallback(
		function(p: number)
			local flag = p ~= selectedVoiceId
			if flag then
				setSelectedVoiceId(p)
				fireAnalyticsEvent(
					EventNames.EditingFlowVoiceSelected,
					makeCreationEventFields.makeVoiceEventFields({ voice_id = tostring(p) })
				)
			end

			if canGenerate and trimWhitespace(text) ~= "" then -- inferred equivalent call
				callback()
				controller.dismissModal()

				local current = ref4.current
				ref4.current = false
				onCreateVoiceover(p, current)
				return
			end

			if flag and lastGeneratedTextRef.current ~= "" then
				callback()
				controller.dismissModal()

				ref4.current = false
				onCreateVoiceover(p, false, lastGeneratedTextRef.current, true)
				return
			end

			onClose()
		end,
		{
			controller,
			canGenerate,
			selectedVoiceId,
			onClose,
			onCreateVoiceover,
			callback,
			text,
		}
	)

	local onOpenVoiceSelector = useCallback(function()
		fireAnalyticsEvent(EventNames.EditingFlowVoiceSelectorOpened, makeCreationEventFields.makeVoiceEventFields())

		if playback.getIsPlaying(false) then
			ref4.current = true
			playback.pause()
		else
			ref4.current = false
		end
		controller.showModal({
			modalType = DialogType.VoiceSelector,
			modalProps = {
				voices = voiceCatalog.getOrderedVoices(),
				selectedVoiceId = selectedVoiceId,
				onSelect = onSelect,
				onClose = onClose,
				onAudition = onAudition,
				getAuditioningVoiceId = result.get,
			},
		})
	end, { controller, playback, selectedVoiceId, onSelect, onAudition, onClose })

	return { onOpenVoiceSelector = onOpenVoiceSelector }
end

return useVoiceSelector