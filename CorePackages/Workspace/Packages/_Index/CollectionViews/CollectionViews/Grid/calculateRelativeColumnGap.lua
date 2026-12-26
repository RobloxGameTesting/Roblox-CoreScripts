local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local ArgCheck = require(parent.ArgCheck)

local function calculateRelativeColumnGap(p: number, p2: number, p3: number, p4: number): number
	if p < 2 then
		return 0
	end
	ArgCheck.assert(p >= 2)

	local sum = p * p3 + (p - 1) * p2 + p4 * 2
	if sum > 0 then
		return p2 / sum
	end
	return 0
end

return calculateRelativeColumnGap