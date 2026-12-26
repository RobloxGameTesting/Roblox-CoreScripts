local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)

local createSignal = Signals.createSignal

local function createDeletedMomentsStore()
	local signal, fn = createSignal({})

	local function markDeleted(p: string)
		local list = signal(false)
		if not table.find(list, p) then
			fn((Cryo.List.join(list, { p })))
		end
	end

	return {
		getDeletedIds = signal,
		markDeleted = markDeleted,
	}
end

return createDeletedMomentsStore