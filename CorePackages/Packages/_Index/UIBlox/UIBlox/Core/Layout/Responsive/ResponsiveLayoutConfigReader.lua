local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent
local t = require(parent3.t)
local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array

local function hasValue(items, value): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item == value then
			return true
		end
	end
	return false
end

local function matches(p, items) -- 2 equivalent calls inferred from this helper
	if p and items then
		if typeof(items) == "table" then
			return hasValue(items, p) -- inferred equivalent call
		end
		return items == p
	end

	return true
end

local function readValue(config, breakpoint, kind, key, depth: number) -- 1 equivalent call inferred from this helper
	local v = config[key]
	local v2 = if v ~= nil then depth else -1
	Array.forEach(config, function(config)
		if matches(breakpoint, config.breakpoint) and matches(kind, config.kind) then -- inferred equivalent call
			local value, v3 = readValue(config, breakpoint, kind, key, depth + 1)
			if v2 < v3 then
				v = value
				v2 = v3
			end
		end
	end)
	return v, v2
end

local v = {
	name = "_default",
	min = math.huge,
	max = 0,
}

local function findBreakpoint(p, p2)
	local result = Array.find(p, function(options)
		return type(options) == "table"
			and type(options.breakpoint) == "string"
			and p2 <= (options.max or math.huge)
			and p2 >= (options.min or 0)
	end)
	if result then
		return {
			name = result.breakpoint,
			min = result.min or 0,
			max = result.max or math.huge,
		}
	end
	return v
end

local functions = {
	[t.strictInterface({
		Scale = t.number,
		Offset = t.number,
	})] = function(value): UDim
		return UDim.new(value.Scale, value.Offset)
	end,
}

return {
	getValue = function(data, p)
		local value = readValue(data.config, data.breakpoint, data.kind, p, 0) -- inferred equivalent call
		for k, fn in functions do
			if k(value) then
				return fn(value)
			end
		end
		return value
	end,
	findBreakpoint = findBreakpoint,
}