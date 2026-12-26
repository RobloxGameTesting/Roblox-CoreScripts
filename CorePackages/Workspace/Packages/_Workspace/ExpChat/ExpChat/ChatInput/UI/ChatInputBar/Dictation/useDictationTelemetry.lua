local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)

local DictationMode = require(script.Parent.DictationMode)
local DictationAnalytics = require(script.Parent.DictationAnalytics)
local requestMicPermission = require(script.Parent.requestMicPermission)

local FFlagExpChatDictationGrafanaMetrics = require(ExpChat.Flags.FFlagExpChatDictationGrafanaMetrics)
local FFlagDictationTranscriptionFinished = require(parent.SharedFlags).FFlagDictationTranscriptionFinished

local function useDictationTelemetry()
	local ref = React.useRef(nil)

	local logMicClick = React.useCallback(function(a, b)
		DictationAnalytics.fire(DictationAnalytics.Events.MicClick, {
			[DictationAnalytics.Properties.SttMode] = a,
			[DictationAnalytics.Properties.EntryPoint] = b,
		})
		if FFlagExpChatDictationGrafanaMetrics then
			DictationAnalytics.reportStartedCounter(a, b)
		end
	end, {})

	local logPermissionResolved = React.useCallback(function(a, b)
		DictationAnalytics.fire(DictationAnalytics.Events.PermissionPrompt, {
			[DictationAnalytics.Properties.SttMode] = a,
			[DictationAnalytics.Properties.Status] = b,
		})
		if FFlagExpChatDictationGrafanaMetrics then
			DictationAnalytics.reportPermissionCounter(a, b)
		end
	end, {})

	local logRecordingStart = React.useCallback(function(a, b)
		DictationAnalytics.fire(DictationAnalytics.Events.RecordingStart, {
			[DictationAnalytics.Properties.SttMode] = a,
			[DictationAnalytics.Properties.TriggerType] = b,
		})
	end, {})

	local logRecordingStop = React.useCallback(
		function(p, p2, p3: number, p4: number?)
			DictationAnalytics.fire(DictationAnalytics.Events.RecordingStop, {
				[DictationAnalytics.Properties.SttMode] = p,
				[DictationAnalytics.Properties.TriggerType] = p2,
				[DictationAnalytics.Properties.DurationSeconds] = p3,
				[DictationAnalytics.Properties.CharCount] = p4,
			})

			if FFlagExpChatDictationGrafanaMetrics and p2 ~= DictationAnalytics.TriggerTypes.AutoChunk then
				DictationAnalytics.reportEndedCounter(p, p2)
			end
		end,
		{}
	)

	local logSpeechStarted = React.useCallback(function()
		ref.current = os.clock()
		DictationAnalytics.fire(DictationAnalytics.Events.RecordingStart, {
			[DictationAnalytics.Properties.SttMode] = DictationMode.Continuous,
			[DictationAnalytics.Properties.TriggerType] = DictationAnalytics.TriggerTypes.AutoChunk,
		})
	end, {})

	local logTranscription = React.useCallback(function(p: string, p2, flag: boolean)
		local len = #p
		if p2 == DictationMode.Continuous then
			local current = ref.current
			DictationAnalytics.fire(DictationAnalytics.Events.RecordingStop, {
				[DictationAnalytics.Properties.SttMode] = DictationMode.Continuous,
				[DictationAnalytics.Properties.TriggerType] = DictationAnalytics.TriggerTypes.AutoChunk,
				[DictationAnalytics.Properties.CharCount] = len,
				[DictationAnalytics.Properties.DurationSeconds] = if current then os.clock() - current else nil,
			})

			ref.current = nil
		end
		DictationAnalytics.fire(DictationAnalytics.Events.TranscriptionDone, {
			[DictationAnalytics.Properties.SttMode] = p2,
			[DictationAnalytics.Properties.Success] = flag,
			[DictationAnalytics.Properties.CharCount] = len,
		})
		if FFlagExpChatDictationGrafanaMetrics then
			DictationAnalytics.reportTranscriptionCounter(p2, flag)
		end
	end, {})

	local logTranscriptionFailed = React.useCallback(function(p, p2: string?)
		DictationAnalytics.fire(DictationAnalytics.Events.TranscriptionDone, {
			[DictationAnalytics.Properties.SttMode] = p,
			[DictationAnalytics.Properties.Success] = false,
			[DictationAnalytics.Properties.ErrorReason] = if FFlagDictationTranscriptionFinished then p2 else nil,
		})

		if FFlagExpChatDictationGrafanaMetrics then
			DictationAnalytics.reportTranscriptionCounter(p, false)
		end
	end, {})

	local logMicToastShown = React.useCallback(function(p, flag: boolean)
		DictationAnalytics.fire(DictationAnalytics.Events.MicToastShown, {
			[DictationAnalytics.Properties.SttMode] = p,
			[DictationAnalytics.Properties.CanDeepLink] = flag,
		})
	end, {})

	local logMicToastActivated = React.useCallback(function(p, flag: boolean)
		DictationAnalytics.fire(DictationAnalytics.Events.MicToastActivated, {
			[DictationAnalytics.Properties.SttMode] = p,
			[DictationAnalytics.Properties.CanDeepLink] = flag,
		})
	end, {})

	local logMicToastDismissed = React.useCallback(
		function(a, b)
			DictationAnalytics.fire(DictationAnalytics.Events.MicToastDismiss, {
				[DictationAnalytics.Properties.SttMode] = a,
				[DictationAnalytics.Properties.DismissReason] = b,
			})
		end,
		{}
	)

	return {
		logMicClick = logMicClick,
		logPermissionResolved = logPermissionResolved,
		logRecordingStart = logRecordingStart,
		logRecordingStop = logRecordingStop,
		logSpeechStarted = logSpeechStarted,
		logTranscription = logTranscription,
		logTranscriptionFailed = logTranscriptionFailed,
		logMicToastShown = logMicToastShown,
		logMicToastActivated = logMicToastActivated,
		logMicToastDismissed = logMicToastDismissed,
	}
end

return useDictationTelemetry