local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local FFlagExpChatDictationContinuousByDefault = require(ExpChat.Flags.FFlagExpChatDictationContinuousByDefault)
local DictationMode = require(ExpChat.ChatInput.UI.ChatInputBar.Dictation.DictationMode)
local DictationModeSettingStorage = require(script.Parent.DictationModeSettingStorage)

local function getDefaultMode() -- 1 equivalent call inferred from this helper
	return if FFlagExpChatDictationContinuousByDefault then DictationMode.Continuous else DictationMode.Standard
end

return function(p)
	local v = p or DictationModeSettingStorage
	local signal, fn = createSignal((v.read()))

	local computed = createComputed(function(p)
		return signal(p) or getDefaultMode() -- inferred equivalent call
	end)

	local function setMode(mode)
		if signal(false) == mode then
			return
		end
		fn(mode)
		v.write(mode)
	end

	return {
		getMode = computed,
		setMode = setMode,
	}
end