local CommonMark = script:FindFirstAncestor("CommonMark")
local CustomNode = require(CommonMark.node.CustomNode)

local alignment = table.freeze({
	LEFT = "LEFT",
	CENTER = "CENTER",
	RIGHT = "RIGHT",
})

local TableCell = { Alignment = alignment }

function TableCell.new()
	local tableCell = CustomNode.new("TableCell")
	tableCell.header = false
	tableCell.alignment = nil
	tableCell.width = 0
	return tableCell
end

return TableCell