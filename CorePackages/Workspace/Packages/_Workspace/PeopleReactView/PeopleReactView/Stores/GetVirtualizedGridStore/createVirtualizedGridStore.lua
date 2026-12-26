local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Signals = require(parent.Signals)

local defineFastInt = game:DefineFastInt("PeoplePageVirtualizedGridBuffer", 200)

local function createVirtualizedGridStore()
	local signal, fn = Signals.createSignal(1)
	local signal2, fn2 = Signals.createSignal(0)

	local computed = Signals.createComputed(function(p)
		return signal2(p) - signal(p) + 1
	end)

	local function calculateVirtualizedGridLimits(p: number, p2: number, _: number, p3: number, p4: number, p5: number)
		local v = math.floor((p - defineFastInt) / (p3 + p5)) * p4 + 1

		local v2 = v + math.ceil((p2 + 2 * defineFastInt) / (p3 + p5)) * p4 - 1

		v = math.max(1, v)

		fn(v)
		fn2(v2)
	end

	return {
		getMinVirtualizedIndex = signal,
		getMaxVirtualizedIndex = signal2,
		getNumVirtualizedItems = computed,
		calculateVirtualizedGridLimits = calculateVirtualizedGridLimits,
	}
end

return createVirtualizedGridStore