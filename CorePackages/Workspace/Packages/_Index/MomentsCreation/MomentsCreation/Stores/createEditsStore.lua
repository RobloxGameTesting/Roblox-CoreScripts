local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createEditsStore()
	local signal, fn = createSignal({})

	local function setCommitted(key: string, committed)
		local clone = table.clone(signal(false))
		clone[key] = committed
		fn(clone)
	end

	local function clear()
		fn({})
	end

	return {
		getMap = signal,
		setCommitted = setCommitted,
		clear = clear,
	}
end

return createEditsStore