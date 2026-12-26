local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local HardBreak = require(RecycledInlineLayout.Definitions.HardBreak)

local function isElement(element): boolean
	if element == HardBreak then
		return true
	end
	if typeof(element) ~= "table" then
		return false
	end

	if not table.isfrozen(element) then
		return false
	end
	return (element.type == "Leaf" or element.type == "Span") and typeof(element.definition) == "table"
end

return isElement