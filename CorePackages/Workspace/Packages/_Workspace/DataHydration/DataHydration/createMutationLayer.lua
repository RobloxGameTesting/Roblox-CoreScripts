local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local function createMutationLayer()
	local signals = {}
	local dict = {}
	local dict2 = {}

	local set2 = {}

	local function getOrCreateMutationSignal(key: string) -- 2 equivalent calls inferred from this helper
		if not signals[key] then
			signals[key], dict[key] = Signals.createSignal(nil)
		end
		return signals[key], dict[key]
	end

	local function set(value: string, value2)
		local mutationSignal, fn = getOrCreateMutationSignal(value) -- inferred equivalent call
		local result = mutationSignal(false)
		if type(result) == "table" and type(value2) == "table" then
			fn((Cryo.Dictionary.union(result, value2)))
		else
			fn(value2)
		end
	end

	local function clear(key: string)
		if dict[key] then
			dict[key](nil)
		end
		set2[key] = nil
	end

	local function has(key: string): boolean -- 1 equivalent call inferred from this helper
		if not signals[key] then
			return false
		end
		return signals[key](false) ~= nil
	end

	local function get(key: string)
		if not signals[key] then
			return nil
		end
		return signals[key](false)
	end

	local function markCommitted(key: string)
		if has(key) then -- inferred equivalent call
			set2[key] = true
		end
	end

	local function isCommitted(key: string): boolean
		return set2[key] == true
	end

	local function drainCommitted(items, callback)
		for _, item in items do
			if not set2[item] then
				continue
			end
			local v = signals[item] and signals[item](false) or nil
			if v ~= nil then
				callback(item, v)
			end
			if dict[item] then
				dict[item](nil)
			end
			set2[item] = nil
		end
	end

	local function getMergedResult(key: string, p)
		if dict2[key] then
			return dict2[key]
		end
		local mutationSignal = getOrCreateMutationSignal(key) -- inferred equivalent call
		local computed = Signals.createComputed(function(p2)
			local result = mutationSignal(p2)
			local data = p.data(p2)
			if result == nil then
				return data
			end
			if type(result) ~= "table" then
				return result
			end

			local data2 = if type(data) == "table" then data else {}
			return (Cryo.Dictionary.join(data2, result))
		end)

		dict2[key] = {
			data = computed,
			status = p.status,
		}

		return dict2[key]
	end

	local function clearAll()
		for _, fn in dict do
			fn(nil)
		end
		set2 = {}
		dict2 = {}
	end

	return {
		set = set,
		clear = clear,
		has = has,
		get = get,
		markCommitted = markCommitted,
		isCommitted = isCommitted,
		drainCommitted = drainCommitted,
		getMergedResult = getMergedResult,
		clearAll = clearAll,
	}
end

return createMutationLayer