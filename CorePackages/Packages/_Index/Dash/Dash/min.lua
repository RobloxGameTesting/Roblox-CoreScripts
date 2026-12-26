-- 4 of 4 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local reduce = require(Dash.reduce)

local function defaultComparator(a, b): boolean
	return a < b
end

local function min(input, handler, comparator)
	local comparatorFn = comparator or defaultComparator

	if handler then
		local accumulator = reduce(input, function(acc, value, key)
			local newValue = handler(value, key)
			if not acc then
				return { value = newValue, original = value }
			end
			return if comparatorFn(newValue, acc.value) then { value = newValue, original = value } else acc
		end, nil)
		return accumulator.original
	end

	return reduce(input, function(acc, value)
		if not acc then
			return value
		end
		return if comparatorFn(value, acc) then value else acc
	end, nil)
end

return min