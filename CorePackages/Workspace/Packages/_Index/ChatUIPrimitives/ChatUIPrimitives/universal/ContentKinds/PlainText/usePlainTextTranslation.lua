local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local TranslationSettingContext = require(script.Parent.Parent.Parent.MessageList.TranslationSettingContext)
local PlainTextTypes = require(script.Parent.PlainTextTypes)
local plainTextTranslation = require(script.Parent.plainTextTranslation)

local signal = Signals.createSignal(nil)

local function usePlainTextTranslation(callback, p)
	local isTranslationSettingEnabled = TranslationSettingContext.useIsTranslationSettingEnabled()
	local state, setState = React.useState(true)

	local signalState = SignalsReact.useSignalState(p or signal)

	React.useEffect(function()
		setState(true)
	end, { signalState })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return plainTextTranslation.shouldOfferTranslation(callback(p), isTranslationSettingEnabled)
		end)
	end, { callback, isTranslationSettingEnabled })
	local isOffered = SignalsReact.useSignalState(computed)

	local onToggle = React.useCallback(function()
		setState(function(flag: boolean)
			return not flag
		end)
	end, {})

	local shouldShowTranslation = isOffered and state
	local getText = React.useMemo(function()
		return function(p)
			return plainTextTranslation.resolveDisplayText(callback(p), shouldShowTranslation)
		end
	end, { callback, shouldShowTranslation })

	return {
		isOffered = isOffered,
		shouldShowTranslation = shouldShowTranslation,
		getText = getText,
		onToggle = onToggle,
	}
end

return usePlainTextTranslation