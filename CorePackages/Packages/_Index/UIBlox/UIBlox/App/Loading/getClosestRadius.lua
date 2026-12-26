local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Foundation = require(parent4.Foundation)
local Radius = Foundation.Enums.Radius

local function getClosestRadius(data, udim: UDim?)
	if not udim or udim == UDim.new(0, 0) then
		return Radius.None
	elseif udim.Scale >= 0.5 then
		return Radius.Circle
	end

	local foundKey
	local minValue = math.huge

	local v = {
		[Radius.None] = 0,
		[Radius.XSmall] = 2,
		[Radius.Small] = data.Small,
		[Radius.Medium] = data.Medium,

		[Radius.Large] = data.XLarge,

		[Radius.Circle] = data.Circle,
	}

	for k, v2 in v do
		local difference = math.abs(udim.Offset - v2)
		if difference < minValue then
			minValue = difference
			foundKey = k
		end
	end

	return foundKey
end

return getClosestRadius