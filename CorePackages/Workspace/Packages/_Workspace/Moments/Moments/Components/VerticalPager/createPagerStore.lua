local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local snapMath = require(script.Parent.snapMath)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createPagerStore()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal(1)

	local computed = createComputed(function(p)
		return #signal(p)
	end)

	local computed2 = createComputed(function(p)
		local result = signal(p)
		return result[signal2(p)]
	end)

	local function goToItem(p: number) -- 2 equivalent calls inferred from this helper
		fn2(snapMath.clampIndex(p, #signal(false)))
	end

	local function nextItem()
		goToItem(signal2(false) + 1) -- inferred equivalent call
	end

	local function previousItem()
		goToItem(signal2(false) - 1) -- inferred equivalent call
	end

	local function addItems(list)
		if #list == 0 then
			return
		end
		fn((Cryo.List.join(signal(false), list)))
	end

	local function addItemAt(value: number, p)
		local result = signal(false)
		local len = #result
		local index = math.clamp(value, 1, len + 1)

		local clone = table.clone(result)
		table.insert(clone, index, p)

		SignalsExperimental.batch(function()
			fn(clone)
			if len > 0 then
				local result = signal2(false)
				if result >= index then
					fn2(snapMath.clampIndex(result + 1, #clone))
				end
			end
		end)
	end

	local function removeItem(index: number)
		local result = signal(false)
		if index < 1 or index > #result then
			return
		end

		local clone = table.clone(result)
		table.remove(clone, index)

		SignalsExperimental.batch(function()
			fn(clone)
			fn2(snapMath.reindexAfterRemoval(signal2(false), index, #clone))
		end)
	end

	local function setItems(list)
		SignalsExperimental.batch(function()
			fn(table.clone(list))
			fn2(snapMath.clampIndex(signal2(false), #list))
		end)
	end

	local function reset()
		SignalsExperimental.batch(function()
			fn({})
			fn2(1)
		end)
	end

	local function dispose() end

	return {
		getItems = signal,
		getCount = computed,
		getCurrentIndex = signal2,
		getCurrentItem = computed2,
		addItems = addItems,
		addItemAt = addItemAt,
		removeItem = removeItem,
		setItems = setItems,
		reset = reset,
		nextItem = nextItem,
		previousItem = previousItem,
		goToItem = goToItem,
		dispose = dispose,
	}
end

return createPagerStore