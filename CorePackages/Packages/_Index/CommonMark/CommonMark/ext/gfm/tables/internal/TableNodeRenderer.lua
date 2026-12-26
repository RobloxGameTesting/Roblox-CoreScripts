local CommonMark = script:FindFirstAncestor("CommonMark")
local Node = require(CommonMark.node.Node)
local NodeRenderer = require(CommonMark.renderer.NodeRenderer)

local TableNodeRenderer = {}
TableNodeRenderer.__index = TableNodeRenderer

function TableNodeRenderer.getNodeTypes(_)
	return { "TableBlock", "TableHead", "TableBody", "TableRow", "TableCell" }
end

function TableNodeRenderer.render(object, p)
	local kind = p.kind
	if kind == "TableBlock" then
		object:renderBlock(p)
	elseif kind == "TableHead" then
		object:renderHead(p)
	elseif kind == "TableBody" then
		object:renderBody(p)
	elseif kind == "TableRow" then
		object:renderRow(p)
	elseif kind == "TableCell" then
		object:renderCell(p)
	end
end

return TableNodeRenderer