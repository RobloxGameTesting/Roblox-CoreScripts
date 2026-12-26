local parent = script.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)

local HttpStoreTypes = require(parent.HttpStoreTypes)

local function createMockHttpStore()
	local dict = {}

	local function getOrCreateResponse(key: string, config)
		if not dict[key] then
			local signal, set = Signals.createSignal({
				status = "NotStarted",
				config = config,
			})
			dict[key] = { get = signal, set = set }
		end
		return dict[key]
	end

	local function fetch(p: string?, config)
		local response = getOrCreateResponse(p or config.Url, config)
		return response.get, function() end
	end

	local function cancelAll() end

	local function setResponse(key: string, response)
		if dict[key] then
			dict[key].set(response)
		else
			local signal, set = Signals.createSignal(response)
			dict[key] = { get = signal, set = set }
		end
	end

	local function reset()
		dict = {}
	end

	return {
		fetch = fetch,
		cancelAll = cancelAll,
		setResponse = setResponse,
		reset = reset,
	}
end

return createMockHttpStore