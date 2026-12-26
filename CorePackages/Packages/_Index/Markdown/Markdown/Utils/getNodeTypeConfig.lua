local parent = script:FindFirstAncestor("Utils").Parent

local Types = require(parent.Types)

local NodeTypeConfig = require(script.Parent.NodeTypeConfig)

local function getNodeTypeConfig(data)
	local entry = NodeTypeConfig[data.type]
	if not entry then
		warn(`No node type config found for node: {data.name} {data.text} of type: {data.type}`)
		return nil
	end
	return entry
end

return getNodeTypeConfig