local CommonMark = script:FindFirstAncestor("CommonMark")
local CustomNode = require(CommonMark.node.CustomNode)

local function TableBody()
	return CustomNode.new("TableBody")
end

return TableBody