local parent = script.Parent.Parent
local Signals = require(parent.Signals)
local createComputed = Signals.createComputed

local function createReducer(callback, callback2)
	local flag = false
	local v

	local function ensureInitialized() -- 1 equivalent call inferred from this helper
		if not flag then
			flag = true
			v = if typeof(callback2) == "function" then callback2() else callback2
		end
	end

	return createComputed(function(p)
		ensureInitialized() -- inferred equivalent call
		v = callback(p, v)
		return v
	end)
end

return createReducer