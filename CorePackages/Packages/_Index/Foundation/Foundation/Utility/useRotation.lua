local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useClock = ReactUtils.useClock

local function useRotation(value: number?)
	local clock = useClock()

	return clock:map(function(value2: number)
		return value2 * 360 * (value or 1)
	end)
end

return useRotation