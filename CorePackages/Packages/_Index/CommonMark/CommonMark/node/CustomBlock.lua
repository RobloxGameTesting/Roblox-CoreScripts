local CommonMark = script:FindFirstAncestor("CommonMark")
local Node = require(CommonMark.node.Node)

local CustomBlock = {}

function CustomBlock.new(p: string)
	return Node.new(p, true)
end

return CustomBlock