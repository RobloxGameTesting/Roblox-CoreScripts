local GetTextSize = require(script.Parent.GetTextSize)

local function getTextHeight(p: string, p2, p3: number, x: number, value: number?)
	local vector2 = Vector2.new(x, math.min(10000, value or 10000))
	local textSize = GetTextSize(p, p3, p2, vector2)
	return textSize.Y
end

return getTextHeight