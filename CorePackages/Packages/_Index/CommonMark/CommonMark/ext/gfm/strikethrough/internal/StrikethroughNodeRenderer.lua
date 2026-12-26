local CommonMark = script:FindFirstAncestor("CommonMark")
local NodeRenderer = require(CommonMark.renderer.NodeRenderer)

local StrikethroughNodeRenderer = {}
StrikethroughNodeRenderer.__index = StrikethroughNodeRenderer

function StrikethroughNodeRenderer:getNodeTypes()
	return { "Strikethrough" }
end

return StrikethroughNodeRenderer