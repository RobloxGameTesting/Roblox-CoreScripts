local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local function createButtonHoldStore()
	local signal, setButtonHoldState = Signals.createSignal({})

	local function updateButtonHoldState(key, p) -- 2 equivalent calls inferred from this helper
		setButtonHoldState(function(dict)
			if dict[key] ~= p then
				local clone = table.clone(dict)
				clone[key] = p
				return clone
			end
			return dict
		end)
	end

	local function useDispatchButtonHoldStarted()
		local callback = React.useCallback(
			function(a, b)
				updateButtonHoldState(a, b) -- inferred equivalent call
			end,
			{ updateButtonHoldState }
		)
		return callback
	end

	local function useDispatchButtonHoldEnded()
		local callback = React.useCallback(function(p)
			updateButtonHoldState(p) -- inferred equivalent call
		end, { updateButtonHoldState })
		return callback
	end

	local function useHeldProgressByEvent()
		return SignalsReact.useSignalState(signal)
	end

	return {
		getButtonHoldState = signal,
		setButtonHoldState = setButtonHoldState,
		useDispatchButtonHoldStarted = useDispatchButtonHoldStarted,
		useDispatchButtonHoldEnded = useDispatchButtonHoldEnded,
		useHeldProgressByEvent = useHeldProgressByEvent,
	}
end

return createButtonHoldStore