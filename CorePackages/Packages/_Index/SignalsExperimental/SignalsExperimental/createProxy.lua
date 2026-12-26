local Package = script.Parent.Parent

local Signals = require(Package.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local SignalsScheduler = require(Package.SignalsScheduler)
local batch = SignalsScheduler.batch

local function createWrappedSignal(p) -- 3 equivalent calls inferred from this helper
	local signal, setter = createSignal(function()
		return p
	end)
	return { getter = signal, setter = setter }
end

local function createProxy(items)
	local result = {}

	for k, item in items do
		result[k] = createWrappedSignal(item) -- inferred equivalent call
	end

	local signal, fn = createSignal(nil, function()
		return false
	end)

	local computed = createComputed(function(p)
		signal(p)
		local count = 0
		for _, v in ipairs(result) do
			if v.getter(false) ~= nil then
				count += 1
			end
		end
		return count
	end)

	local function createTrackedProxy(_, p)
		local function trackedLength()
			return computed(p)
		end

		local function nextSignal(items, p2)
			while true do
				local key, value = next(items, p2)
				if key == nil then
					return nil
				end
				if value ~= nil then
					local getter = value.getter(p)
					if getter ~= nil then
						return key, getter
					end
				end
				p2 = key
			end
		end

		local function trackedIterator()
			signal(p)
			return nextSignal, result
		end

		local function trackedIndex(_, key)
			local v = result[key]
			if v == nil then
				if p == nil then
					return nil
				end
				v = createWrappedSignal(nil) -- inferred equivalent call
				result[key] = v
			end
			return v.getter(p)
		end

		local function noNewIndex(_, p, p2)
			error(`attempt to update read-only store at {p} with {p2}`, 2)
		end

		local v = table.freeze({
			__len = trackedLength,
			__iter = trackedIterator,
			__index = trackedIndex,
			__newindex = noNewIndex,
			__metatable = false,
		})

		return setmetatable({}, v)
	end

	local function untrackedLength()
		return computed(false)
	end

	local function nextSignal(items, p)
		while true do
			local key, value = next(items, p)
			if key == nil then
				return nil
			end
			if value ~= nil then
				local getter = value.getter(false)
				if getter ~= nil then
					return key, getter
				end
			end
			p = key
		end
	end

	local function untrackedIterator()
		return nextSignal, result
	end

	local function untrackedIndex(_, key)
		local entry = result[key]
		if entry ~= nil then
			return entry.getter(false)
		end
		return nil
	end

	local function newIndex(_, key, p)
		local entry = result[key]
		if entry == nil then
			if p ~= nil then
				local wrappedSignal = createWrappedSignal(p) -- inferred equivalent call
				result[key] = wrappedSignal
				fn()
			end
		else
			local getter = entry.getter(false)
			if getter ~= p then
				batch(function()
					entry.setter(function()
						return p
					end)
					if getter == nil or p == nil then
						fn()
					end
				end)
			end
		end
	end

	local v = table.freeze({
		__len = untrackedLength,
		__call = createTrackedProxy,
		__iter = untrackedIterator,
		__index = untrackedIndex,
		__newindex = newIndex,
		__metatable = false,
	})

	return setmetatable({}, v)
end

return createProxy