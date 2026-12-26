local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useDictationInputBar = require(parent.DictationCore.useDictationInputBar)
local Constants = require(parent.DictationCore.Constants)
local getDictationInputMode = require(script.Parent.getDictationInputMode)
local FFlagMessageComposerDictationNotices = require(parent.SharedFlags).FFlagMessageComposerDictationNotices

local useDictationNotices =
	if FFlagMessageComposerDictationNotices then require(script.Parent.useDictationNotices) else nil

local DictationState = Constants.DictationState

local function useChatInputBarDictation(data, p, onSubmit, flag: boolean, flag2: boolean)
	local flag3 = data ~= nil

	local hasText, setHasText = React.useBinding(not flag)
	React.useEffect(function()
		setHasText(not flag)
	end, { flag })

	local getText = React.useCallback(function()
		local current = p.current
		return if current then current.Text else nil
	end, { p })
	local setText = React.useCallback(function(text: string)
		local current = p.current
		if current then
			current.Text = text
		end
	end, { p })

	local onError = if data then data.onError else nil

	local dictationNotices
	if FFlagMessageComposerDictationNotices then
		dictationNotices = useDictationNotices(flag3 and onError == nil)
	end

	if FFlagMessageComposerDictationNotices and onError == nil then
		onError = dictationNotices.onError
	end

	local dictationInputBar = useDictationInputBar({
		getText = getText,
		setText = setText,
		onSubmit = onSubmit,
		hasText = hasText,
		inputMode = getDictationInputMode(if data then data.handsFreeEnabled else nil),
		onError = onError,
		onPermissionResolved =
			if FFlagMessageComposerDictationNotices then dictationNotices.onPermissionResolved else nil,
		containerName = if data then data.surfaceName else nil,
		logger = if data then data.logger else nil,
	})

	local getDictationState = dictationInputBar.dictation.getDictationState
	local cancel = dictationInputBar.dictation.cancel
	React.useEffect(function()
		if (not flag2 or not flag3) and getDictationState(false) ~= DictationState.Idle then
			cancel()
		end
	end, { flag2, flag3, getDictationState, cancel })

	local signalState = SignalsReact.useSignalState(getDictationState)

	local isRecording = flag3
		and (signalState == DictationState.Recording or signalState == DictationState.Transcribing)

	local v = flag3 and signalState ~= DictationState.Idle
	local onActiveChanged = if data then data.onActiveChanged else nil
	React.useEffect(function()
		if onActiveChanged == nil or not v then
			return nil
		end
		onActiveChanged(true)
		return function()
			onActiveChanged(false)
		end
	end, { v, onActiveChanged })

	if FFlagMessageComposerDictationNotices then
		local onSessionStarted = dictationNotices.onSessionStarted

		React.useEffect(function()
			if v then
				onSessionStarted()
			end
		end, { v, onSessionStarted })
	end

	return flag3, dictationInputBar, isRecording
end

return useChatInputBarDictation