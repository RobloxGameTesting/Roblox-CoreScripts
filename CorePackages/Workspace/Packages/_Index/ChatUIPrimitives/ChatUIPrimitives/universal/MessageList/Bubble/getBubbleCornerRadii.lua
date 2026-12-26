local groupMessages = require(script.Parent.Parent.groupMessages)
local Types = require(script.Parent.Types)

local function getBubbleCornerRadii(p, kind, p2: number)
	local v = if p.isFirst then p2 else 0
	local v2 = if p.isLast then p2 else 0

	if kind == "left" then
		return {
			topLeft = v,
			topRight = p2,
			bottomLeft = v2,
			bottomRight = p2,
		}
	end

	return {
		topLeft = p2,
		topRight = v,
		bottomLeft = p2,
		bottomRight = v2,
	}
end

return getBubbleCornerRadii