local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local NodeType = require(Markdown.Enums.NodeType)

local function getNodeType(key: string, p)
	local entry = p.nodeConfiguration[key]
	if entry then
		return entry.type
	end
	warn(`No node configuration found for {key}`)
	return NodeType.Block
end

return getNodeType