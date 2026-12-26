local HoldToPlay = script:FindFirstAncestor("HoldToPlay")
local parent = HoldToPlay.Parent
local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useButtonHold = FocusNavigationUtils.useButtonHold
local Constants = require(HoldToPlay.Constants)
local ButtonHoldStateEnum = FocusNavigationUtils.ButtonHoldStateEnum

local function useHoldToPlayStateAndCallbacks(a: number?, b: number?)
	local buttonHold = useButtonHold(
		a or Constants.SIGNAL_HOLD_INTENT_SECONDS,
		b or Constants.SIGNAL_HOLD_COMPLETE_SECONDS
	)

	local selectedNavigationUniverseId, setSelectedNavigationUniverseId = React.useState(nil)
	local selectedIndex, setSelectedIndex = React.useState(nil)
	local selectedEntry, setSelectedEntry = React.useState(nil)

	local onHoldableFocused = React.useCallback(function(p, p2, p3)
		setSelectedEntry(p)
		setSelectedIndex(p2)
		setSelectedNavigationUniverseId(p3)
	end, {})

	local onHoldableUnfocused = React.useCallback(function()
		setSelectedNavigationUniverseId(nil)
		setSelectedIndex(nil)
		setSelectedEntry(nil)
	end, {})

	local flag = buttonHold.holdState == ButtonHoldStateEnum.HOLDING
		or buttonHold.holdState == ButtonHoldStateEnum.COMPLETED
	local shouldDisableHoldable = React.useCallback(function(p: number)
		return flag and selectedIndex and p == selectedIndex
	end, { flag, selectedIndex })

	return {
		selectedEntry = selectedEntry,
		selectedIndex = selectedIndex,
		selectedNavigationUniverseId = selectedNavigationUniverseId,
		onHoldableFocused = onHoldableFocused,
		onHoldableUnfocused = onHoldableUnfocused,
		shouldRenderHoldToPlayLauncher = selectedEntry ~= nil,

		shouldDisableHoldable = shouldDisableHoldable,
		holdState = buttonHold.holdState,
		holdProgress = buttonHold.holdProgress,
		cancelHold = buttonHold.cancelHold,
		holdToPlayEventHandler = buttonHold.eventHandler,
	}
end

return useHoldToPlayStateAndCallbacks