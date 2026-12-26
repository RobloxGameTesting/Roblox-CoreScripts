local Foundation = script:FindFirstAncestor("Foundation")

local Tokens = require(Foundation.Providers.Style.Tokens)

local function getStatusIndicatorMaskWidth(p)
	return p.Stroke.Thicker
end

return getStatusIndicatorMaskWidth