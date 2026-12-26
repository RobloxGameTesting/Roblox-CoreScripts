local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local FFlagMomentsLinkCopiedOnce = require(Moments.Flags.FFlagMomentsLinkCopiedOnce)

local createSignal = Signals.createSignal

local function fn(_): boolean
	return false
end

local function createToastStore()
	local id = 0
	local signal, fn2 = createSignal({})

	local v
	local getHasPendingReplacement = fn
	if FFlagMomentsLinkCopiedOnce then
		local signal2, setHasPending = createSignal(false)
		v = { pending = {}, setHasPending = setHasPending }
		getHasPendingReplacement = signal2
	end

	local function addEntry(entry)
		local result = signal(false)
		if #result >= 4 then
			local list = {}
			for i = #result - 4 + 2, #result do
				table.insert(list, result[i])
			end
			table.insert(list, entry)
			fn2(list)
		else
			local clone = table.clone(result)
			table.insert(clone, entry)
			fn2(clone)
		end
	end

	local function triggerReplacingToast(p, entry, replaceKey: string)
		local entry2 = p.pending[replaceKey]
		if entry2 ~= nil then
			entry2.entry = entry
			return entry.id
		end

		local result = signal(false)
		local list = {}
		for _, v in result do
			if v.data.replaceKey ~= replaceKey then
				table.insert(list, v)
			end
		end
		if #list == #result then
			addEntry(entry)
			return entry.id
		end

		local fIntMomentsLinkCopiedReplaceGapMs = require(parent.SharedFlags).FIntMomentsLinkCopiedReplaceGapMs
		local duration = math.max(0, fIntMomentsLinkCopiedReplaceGapMs) / 1000
		local state = { entry = entry, thread = nil }
		state.thread = task.delay(duration, function()
			p.pending[replaceKey] = nil
			addEntry(state.entry)
			p.setHasPending(next(p.pending) ~= nil)
		end)
		p.pending[replaceKey] = state

		p.setHasPending(true)
		fn2(list)
		return entry.id
	end

	local function cancelPendingReplacement(p, id: number)
		for k, v in p.pending do
			if v.entry.id == id then
				if v.thread ~= nil then
					task.cancel(v.thread)
				end
				p.pending[k] = nil
				p.setHasPending(next(p.pending) ~= nil)
			end
		end
	end

	local function triggerToast(data)
		id += 1
		local entry = { id = id, data = data }
		if FFlagMomentsLinkCopiedOnce and v ~= nil and data.replaceKey ~= nil then
			return triggerReplacingToast(v, entry, data.replaceKey)
		end
		local result = signal(false)

		if #result >= 4 then
			local list = {}
			for i = #result - 4 + 2, #result do
				table.insert(list, result[i])
			end
			table.insert(list, entry)
			fn2(list)
		else
			local clone = table.clone(result)
			table.insert(clone, entry)
			fn2(clone)
		end

		return entry.id
	end

	local function dismissToast(id: number)
		if FFlagMomentsLinkCopiedOnce and v ~= nil then
			cancelPendingReplacement(v, id)
		end
		local result = signal(false)
		local list = {}
		for _, v2 in result do
			if v2.id ~= id then
				table.insert(list, v2)
			end
		end
		fn2(list)
	end

	local computed = Signals.createComputed(function(p)
		local result = signal(p)
		if #result == 0 then
			return nil
		end
		return result[#result].data
	end)

	return {
		getToasts = signal,
		getHasPendingReplacement = getHasPendingReplacement,
		getToast = computed,
		triggerToast = triggerToast,
		dismissToast = dismissToast,
	}
end

return createToastStore