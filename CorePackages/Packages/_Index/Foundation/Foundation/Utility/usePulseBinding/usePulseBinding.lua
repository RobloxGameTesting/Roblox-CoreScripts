local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useClock = ReactUtils.useClock

local numberRange = NumberRange.new(0, 1)

local function usePulseBinding(value: number?, range: NumberRange?)
	local clock = useClock()

	local v = value or 1
	local v2 = range or numberRange
	return React.useMemo(function()
		return clock:map(function(value: number)
			return math.map(math.sin(value * math.pi / v) ^ 2, 0, 1, v2.Min, v2.Max)
		end)
	end, { value, range })
end

return usePulseBinding