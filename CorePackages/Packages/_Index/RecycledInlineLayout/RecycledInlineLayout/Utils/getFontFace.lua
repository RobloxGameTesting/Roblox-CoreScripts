local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local Foundation = require(parent.Foundation)

local function getFontFace(p)
	return (Foundation.Utility.normalizeFontFace(p and p.Font))
end

return getFontFace