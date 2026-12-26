local GetTextSize = require(script.Parent.GetTextSize)

local function getWrappedTextWithIcon(p, p2, p3, p4, p5)
	local textSizeDifference = GetTextSize("  ", p2, p3, Vector2.new(0, 0))
		- GetTextSize(" ", p2, p3, Vector2.new(0, 0))
	local count = math.ceil((p4 + p5) / textSizeDifference.X)
	return string.rep(" ", count) .. p
end

return getWrappedTextWithIcon