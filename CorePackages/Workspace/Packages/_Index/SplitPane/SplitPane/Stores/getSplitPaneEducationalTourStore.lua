local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Signals = require(parent.Signals)

local FFlagSplitPaneEducationalTourSkipOnDeepLink = require(script.Parent.Parent.Flags.FFlagSplitPaneEducationalTourSkipOnDeepLink)

return Signals.createComputed(function()
	local signal, setStepIndex = Signals.createSignal(0)
	local signal2, setIsOpen = Signals.createSignal(false)

	local signal3, setPendingUserId = Signals.createSignal(nil)

	local dict = {}
	local currentTourVisibleCallback
	local signal4, fn = Signals.createSignal(false)
	local function setTourVisibleCallback(tourVisibleCallback) -- 2 equivalent calls inferred from this helper
		currentTourVisibleCallback = tourVisibleCallback
	end

	local computed = Signals.createComputed(function(p)
		return signal(p) > 0
	end)

	local signal5, setCollapsedExpandButtonRect = Signals.createSignal(nil)

	local signal6, setCollapsedExpandButtonInstance = Signals.createSignal(nil)
	local function reset() -- 1 equivalent call inferred from this helper
		setStepIndex(0)
	end

	return {
		getStepIndex = signal,
		setStepIndex = setStepIndex,
		getIsOpen = signal2,
		setIsOpen = setIsOpen,
		getPendingUserId = signal3,
		setPendingUserId = setPendingUserId,
		hasHandledCustomPromptForUser = function(key): boolean
			return dict[key] == true
		end,
		setHasHandledCustomPromptForUser = function(key, hasHandledCustomPromptForUser)
			dict[key] = hasHandledCustomPromptForUser
		end,
		setOnTourVisible = setTourVisibleCallback,
		notifyTourVisible = function()
			if FFlagSplitPaneEducationalTourSkipOnDeepLink then
				fn(true)
			end
			local previousTourVisibleCallback = currentTourVisibleCallback
			currentTourVisibleCallback = nil
			if previousTourVisibleCallback ~= nil then
				previousTourVisibleCallback()
			end
		end,
		clearOnTourVisible = function()
			setTourVisibleCallback(nil) -- inferred equivalent call
		end,
		getHasShownTour = signal4,
		discardPendingTour = function()
			if FFlagSplitPaneEducationalTourSkipOnDeepLink then
				fn(false)
			end
			setIsOpen(false)
			setPendingUserId(nil)
			setTourVisibleCallback(nil) -- inferred equivalent call
			reset() -- inferred equivalent call
		end,

		getIsTourActive = computed,
		getCollapsedExpandButtonRect = signal5,
		setCollapsedExpandButtonRect = setCollapsedExpandButtonRect,
		getCollapsedExpandButtonInstance = signal6,
		setCollapsedExpandButtonInstance = setCollapsedExpandButtonInstance,
		reset = reset,
	}
end)