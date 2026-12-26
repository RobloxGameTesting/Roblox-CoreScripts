local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local Signals = require(parent.Signals)

local object = setmetatable({}, { __mode = "v" })

local function ensureFieldSignal(dict, key: string) -- 3 equivalent calls inferred from this helper
	local entry = dict[key]
	if entry then
		return entry
	end

	local signal, set = Signals.createSignal(nil)
	local v = {
		get = signal,
		set = set,
	}
	dict[key] = v
	return v
end

local function getSduiClientPageScope(key: string)
	local entry = object[key]
	if entry then
		return entry
	end

	local v = {}

	local functions = {
		get = function(p: string)
			return ensureFieldSignal(v, p).get(false) -- inferred equivalent call
		end,
		set = function(value: string, value2)
			ensureFieldSignal(v, value).set(value2) -- inferred equivalent call
		end,
		getSignal = function(p: string)
			return ensureFieldSignal(v, p).get -- inferred equivalent call
		end,
	}

	object[key] = functions
	return functions
end

return getSduiClientPageScope