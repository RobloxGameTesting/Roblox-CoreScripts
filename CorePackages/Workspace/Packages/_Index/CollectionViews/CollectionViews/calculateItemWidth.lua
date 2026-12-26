local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local ArgCheck = require(parent.ArgCheck)

local function calculateItemWidth(p: number, p2: number, p3: number, p4: number, p5: number, value: number?): number
	if p <= 0 then
		return 0
	end
	ArgCheck.assert(p >= 1)

	local product = p2 * (p - 1)
	local sum = p3 * 2 + (value or 0)
	local difference = p4 - sum - product
	local ratio = difference / (p + p5)
	return math.max(1, ratio)
end

return calculateItemWidth