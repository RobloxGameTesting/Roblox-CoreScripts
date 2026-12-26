local CommonMark = script:FindFirstAncestor("CommonMark")
local Node = require(CommonMark.node.Node)

local CustomNode = {}

function CustomNode.new(p: string)
	return Node.new(p, false)
end

return CustomNode