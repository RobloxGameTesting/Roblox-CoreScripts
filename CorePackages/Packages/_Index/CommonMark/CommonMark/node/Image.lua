local CommonMark = script:FindFirstAncestor("CommonMark")
local Node = require(CommonMark.node.Node)

local function Image(destination: string?, title: string?)
	local image = Node.new("Image", false)
	image.destination = destination
	image.title = title
	return image
end

function Node.toStringAttributesByKind.Image(p)
	return "destination=" .. (if p.destination ~= nil then p.destination else "null") .. ", title="
		.. (if p.title ~= nil then p.title else "null")
end

return Image