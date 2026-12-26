local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)
local dictationDraftState = require(script.Parent.dictationDraftState)

local function useComposerDictationState(surface, current, p)
	local isBusy, setIsBusy = React.useState(false)
	local notice, setNotice = React.useState(nil)
	local onBusyChanged = React.useCallback(function(flag: boolean)
		setIsBusy(flag)
	end, {})
	local onNoticeChanged = React.useCallback(function(p: string?)
		setNotice(p)
	end, {})

	local ref = React.useRef(current)
	ref.current = current
	local composerDictationTelemetry = React.useMemo(function()
		return createComposerDictationTelemetry({
			surface = surface,
			draft = if p ~= nil then dictationDraftState.get(p) else nil,
			getGranularity = function()
				local current = ref.current
				return if current ~= nil then current() else {}
			end,
		})
	end, { surface, p })

	return {
		isBusy = isBusy,
		notice = notice,
		onBusyChanged = onBusyChanged,
		onNoticeChanged = onNoticeChanged,
		telemetry = composerDictationTelemetry,
	}
end

return useComposerDictationState