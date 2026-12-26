local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)

local function createSignalMap(items)
	local dict = {}
	local count = 0
	if items then
		for k, item in pairs(items) do
			dict[k] = item
			count += 1
		end
	end

	local signal, fn = Signals.createSignal(dict)
	local signal2, fn2 = Signals.createSignal(count)

	local function getData(key, p)
		return signal(p)[key]
	end

	local function setData(key, p, value)
		local result = signal(value)
		local entry = result[key]
		local joined = Cryo.Dictionary.join(result, { [key] = p })
		if not entry then
			fn2(signal2(value) + 1)
		end
		fn(joined)
	end

	local function removeData(key, p)
		local result = signal(p)
		local entry = result[key]
		if entry then
			local joined = Cryo.Dictionary.join(result, { [key] = Cryo.None })

			fn2(signal2(p) - 1)
			fn(joined)
		end
	end

	local computed = Signals.createComputed(function(p)
		return signal(p)
	end)

	local function iterateData(callback, p)
		return Signals.createEffect(function()
			local result = signal(p)
			for k, v in pairs(result) do
				callback(k, v)
			end
		end)
	end

	return {
		getData = getData,
		setData = setData,
		removeData = removeData,
		getCount = signal2,
		iterateData = iterateData,
		getAllData = computed,
	}
end

return createSignalMap