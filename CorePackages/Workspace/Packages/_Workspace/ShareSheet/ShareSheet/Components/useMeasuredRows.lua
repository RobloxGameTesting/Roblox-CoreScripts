local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local AppComposition = require(parent.AppComposition)
local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local getShareSheetRowLayout = require(script.Parent.getShareSheetRowLayout)

local useTokens = Foundation.Hooks.useTokens

local function useMeasuredRows()
	local tokens = useTokens()
	local signalState = SignalsReact.useSignalState(Display.GetDisplayStore().getDisplaySize)
	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(0)
		return { get = signal, set = set }
	end, {})
	local signalState2 = SignalsReact.useSignalState(result.get)
	local compositionLayout = AppComposition.useCompositionLayout(result.get)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		result.set(guiObject.AbsoluteSize.X)
	end, { result })

	return React.useMemo(function()
		return {
			isLayoutReady = signalState2 > 0,
			layout = getShareSheetRowLayout(signalState2, compositionLayout, signalState, tokens.Size.Size_1700),
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}
	end, { compositionLayout, signalState, signalState2, onAbsoluteSizeChanged, tokens })
end

return useMeasuredRows