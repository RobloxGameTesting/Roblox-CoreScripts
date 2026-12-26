local CommonMark = script:FindFirstAncestor("CommonMark")
local Node = require(CommonMark.node.Node)

local function Link(destination: string?, title: string?)
	local link = Node.new("Link", false)
	link.destination = destination
	link.title = title
	return link
end

function Node.toStringAttributesByKind.Link(p)
	return "destination=" .. (if p.destination ~= nil then p.destination else "null") .. ", title="
		.. (if p.title ~= nil then p.title else "null")
end

return Link