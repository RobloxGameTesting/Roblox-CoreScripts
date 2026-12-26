local CommonMark = script:FindFirstAncestor("CommonMark")
local CustomNode = require(CommonMark.node.CustomNode)

local function TableHead()
	return CustomNode.new("TableHead")
end

return TableHead