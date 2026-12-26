local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local Types = require(script.Parent.Parent.Types)

local createSignal = Signals.createSignal

local function createExperienceDetailsSheetStore()
	local signal, fn = createSignal(false)
	local signal2, fn2 = createSignal(nil)

	local function open(p)
		fn2(p)
		fn(true)
	end

	local function close()
		fn(false)
	end

	return {
		getIsOpen = signal,
		getContext = signal2,
		open = open,
		close = close,
	}
end

return createExperienceDetailsSheetStore