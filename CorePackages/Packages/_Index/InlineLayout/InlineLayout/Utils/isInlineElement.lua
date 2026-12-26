local parent = script:FindFirstAncestor("Utils").Parent

local HardBreakElement = require(parent.Components.InlineLayout.InlineLayoutElements.HardBreakElement)
local InlineElementType = require(parent.Utils.InlineElementType)

local function isInlineElement(element): boolean
	if element == HardBreakElement then
		return true
	end
	if type(element) == "table" then
		local metatable = getmetatable(element)
		return metatable ~= nil and metatable.__type == InlineElementType
	end
	return false
end

return isInlineElement