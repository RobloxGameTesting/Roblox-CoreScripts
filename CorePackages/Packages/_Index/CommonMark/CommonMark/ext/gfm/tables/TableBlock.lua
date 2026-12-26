local CommonMark = script:FindFirstAncestor("CommonMark")
local CustomBlock = require(CommonMark.node.CustomBlock)

local function TableBlock()
	return CustomBlock.new("TableBlock")
end

return TableBlock