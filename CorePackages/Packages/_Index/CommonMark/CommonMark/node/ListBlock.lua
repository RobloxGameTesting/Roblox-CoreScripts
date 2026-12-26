local CommonMark = script:FindFirstAncestor("CommonMark")
local Node = require(CommonMark.node.Node)

local ListBlock = {}

function ListBlock.new(p: string)
	local node = Node.new(p, true)
	node.tight = false
	return node
end

return ListBlock