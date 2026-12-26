local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)

local function isBuilderIcon(text: string?): boolean
	return text ~= nil and text ~= "" and text:find("[^%l%d%-]") == nil
end

return Dash.memoize(isBuilderIcon)