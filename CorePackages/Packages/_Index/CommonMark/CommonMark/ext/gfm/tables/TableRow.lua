local CommonMark = script:FindFirstAncestor("CommonMark")
local CustomNode = require(CommonMark.node.CustomNode)

local function TableRow()
	return CustomNode.new("TableRow")
end

return TableRow