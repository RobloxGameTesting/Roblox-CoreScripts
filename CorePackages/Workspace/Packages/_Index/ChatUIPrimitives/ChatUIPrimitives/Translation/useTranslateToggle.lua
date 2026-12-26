local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Types = require(ChatUIPrimitives.Types)
local useStableSignal = require(ChatUIPrimitives.Hooks.useStableSignal)
local shouldOfferTranslation = require(ChatUIPrimitives.Translation.shouldOfferTranslation)

local function useTranslateToggle(p, p2: string?, flag: boolean)
	local stableSignal, fn = useStableSignal(true)

	React.useEffect(function()
		fn(true)
	end, { p2, fn })

	local shouldShowTranslation = SignalsReact.useSignalState(stableSignal)

	local isOffered = React.useMemo(function()
		return p ~= nil and shouldOfferTranslation(p, flag)
	end, { p, flag })

	local onToggle = React.useCallback(function()
		fn(not stableSignal())
	end, { stableSignal, fn })

	return {
		isOffered = isOffered,
		shouldShowTranslation = shouldShowTranslation,
		onToggle = onToggle,
	}
end

return useTranslateToggle