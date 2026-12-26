local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local FFlagExpChatDictationFadeOverride = require(ExpChat.Flags.FFlagExpChatDictationFadeOverride)

local function fn() end

return function()
	local signal, fn2 = createSignal(0)
	local signal2, fn3 = createSignal(0)
	local signal3, fn4 = createSignal(false)
	local signal4, fn5 = createSignal(false)
	local signal5, fn6 = createSignal(false)
	local signal6, fn7 = createSignal(false)

	local computed = Signals.createComputed(function(p)
		return signal3(p) or signal4(p) or signal5(p) or FFlagExpChatDictationFadeOverride and signal6(p)
	end)

	local function resetAllTransparency() -- 1 equivalent call inferred from this helper
		fn2(os.clock())
		fn3(os.clock())
	end

	local function withResetAllTransparency(callback) -- 8 equivalent calls inferred from this helper
		return function()
			callback()
			resetAllTransparency() -- inferred equivalent call
		end
	end

	return {
		getLastActivity = signal,
		getLastMessageActivity = signal2,
		getIsTextBoxFocused = signal3,
		getIsFocused = computed,
		resetAllTransparency = resetAllTransparency,
		resetTextTransparency = function()
			fn3(os.clock())
		end,
		setTextboxFocus = withResetAllTransparency(function() -- inferred equivalent call
			fn4(true)
		end),
		clearTextboxFocus = withResetAllTransparency(function() -- inferred equivalent call
			fn4(false)
		end),
		setWindowFocusInput = withResetAllTransparency(function() -- inferred equivalent call
			fn5(true)
		end),
		clearWindowFocusInput = withResetAllTransparency(function() -- inferred equivalent call
			fn5(false)
		end),
		setContextMenuOpen = withResetAllTransparency(function() -- inferred equivalent call
			fn6(true)
		end),
		clearContextMenuOpen = withResetAllTransparency(function() -- inferred equivalent call
			fn6(false)
		end),
		setDictationActive = if FFlagExpChatDictationFadeOverride
			then withResetAllTransparency(function() -- inferred equivalent call
				fn7(true)
			end)
			else fn,

		clearDictationActive = if FFlagExpChatDictationFadeOverride
			then withResetAllTransparency(function() -- inferred equivalent call
				fn7(false)
			end)
			else fn,
	}
end