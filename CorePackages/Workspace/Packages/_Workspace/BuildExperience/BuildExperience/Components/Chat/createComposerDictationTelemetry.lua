local BuildExperience = script:FindFirstAncestor("BuildExperience")

local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local dictationDraftState = require(script.Parent.dictationDraftState)

local function createComposerDictationTelemetry(data)
	local clock = data.clock or os.clock
	local draft = data.draft or dictationDraftState.create()
	local entry_point = "composer"
	local result

	local v = 0
	local v2

	local function send(p, state) -- 7 equivalent calls inferred from this helper
		state.surface = data.surface
		state.entry_point = entry_point
		local granularity = if data.getGranularity ~= nil then data.getGranularity() else {}
		sendBuildExperienceEvent(p, granularity, state)
	end

	return {
		logMicTap = function(p: string)
			entry_point = p
			result = nil
			send("DICTATION_MIC_CLICK", {}) -- inferred equivalent call
		end,
		logPermission = function(status: string)
			send("DICTATION_PERMISSION", { status = status }) -- inferred equivalent call
		end,
		logRecordingStart = function()
			v = 0
			send("DICTATION_RECORDING_START", { mode = "standard" }) -- inferred equivalent call
		end,
		logRecordingStop = function(trigger: string, p: number)
			result = clock()
			v = math.floor(p * 1000)
			send("DICTATION_RECORDING_STOP", { -- inferred equivalent call
				mode = "standard",
				trigger = trigger,
				duration_ms = tostring(math.floor(p * 1000)),
			})
		end,
		logTranscription = function(outcome: string, char_count: number)
			local state = {
				mode = "standard",
				outcome = outcome,
				char_count = tostring(char_count),
			}

			if result ~= nil and outcome ~= "no_speech" then
				state.latency_ms = tostring(math.floor((clock() - result) * 1000))
			end
			result = nil
			local v = v2
			v2 = nil
			if outcome == "inserted" and v ~= nil then
				state.had_existing_text = tostring(v.existingChars > 0)
				state.existing_chars = tostring(v.existingChars)
				state.dictation_index = tostring(v.index)
			end
			send("DICTATION_TRANSCRIPTION", state) -- inferred equivalent call
		end,
		logError = function(reason: string)
			result = nil
			send("DICTATION_ERROR", { mode = "standard", reason = reason }) -- inferred equivalent call
		end,
		markDictatedText = function(dictatedText: string, p: number, existingChars: number)
			if existingChars == 0 then
				draft.dictatedText = nil
				draft.dictationCount = 0
				draft.dictatedMs = 0
			end

			if draft.dictatedText ~= nil then
				draft.dictatedCharCount = draft.dictatedCharCount + p
			else
				draft.dictatedCharCount = p
			end

			draft.dictatedText = dictatedText
			draft.dictationCount += 1
			draft.dictatedMs += v
			v = 0
			v2 = { existingChars = existingChars, index = draft.dictationCount }
		end,
		logSend = function(p: string)
			local dictatedText = draft.dictatedText
			if dictatedText == nil then
				return
			end
			local dictationCount = draft.dictationCount
			local dictatedMs = draft.dictatedMs
			draft.dictatedText = nil
			draft.dictationCount = 0
			draft.dictatedMs = 0
			send("DICTATION_SEND", { -- inferred equivalent call
				was_edited = tostring(p ~= dictatedText),
				dictated_chars = tostring(draft.dictatedCharCount),
				sent_chars = tostring(#p),
				dictation_count = tostring(dictationCount),
				dictated_ms = tostring(dictatedMs),
			})
		end,
	}
end

return createComposerDictationTelemetry