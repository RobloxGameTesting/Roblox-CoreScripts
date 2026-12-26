local DictationState = require(script.Parent.Parent.Dictation.DictationState)
local DictationErrorReason = require(script.Parent.Parent.Dictation.DictationErrorReason)
local DictationMode = require(script.Parent.Parent.Dictation.DictationMode)
local DictationInputMode = require(script.Parent.Parent.Dictation.DictationInputMode)
local DictationTriggerTypes = require(script.Parent.Parent.Dictation.DictationTriggerTypes)

return {
	DictationState = DictationState,
	DictationErrorReason = DictationErrorReason,
	DictationMode = DictationMode,
	DictationInputMode = DictationInputMode,
	TriggerTypes = DictationTriggerTypes,
}