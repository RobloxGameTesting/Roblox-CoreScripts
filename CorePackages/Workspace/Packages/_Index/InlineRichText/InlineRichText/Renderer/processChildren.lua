local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local result = require(InlineRichText.Logger):new(script.Name)

local Cryo = require(parent.Cryo)
local Types = require(InlineRichText.Types)
local NodeType = require(InlineRichText.Enums.NodeType)
local NodeRenderers = script.Parent.NodeRenderers
local PlaintextRenderer = require(NodeRenderers.PlaintextRenderer)
local EngineTagRenderer = require(NodeRenderers.EngineTagRenderer)
local InlineCustomRenderer = require(NodeRenderers.InlineCustomRenderer)
local NodeConfig = require(InlineRichText.NodeConfig)

local renderers = {
	[NodeType.Plaintext] = PlaintextRenderer,
	[NodeType.EngineTag] = EngineTagRenderer,
	[NodeType.InlineCustom] = InlineCustomRenderer,
}

local function processChildren(data, p)
	local result2 = {}
	local result3 = NodeConfig.getByNode(data)
	if not result3 then
		result:warning(`Node {data.name}: No config found for node type {data.type}`)
		return result2
	end

	local mapped = Cryo.List.map(data.children, function(child)
		local result4 = NodeConfig.getByNode(child)
		if not result4 then
			result:warning(`Node {child.name}: No config found for node {child.name} type {child.type}`)
			return {}
		end
		if not result3.children[child.type] then
			result:warning(
				`Node {child.name}: Node type {child.type} is not a valid child of node {data.name} type {data.type}`
			)
			return {}
		end

		local renderer = renderers[child.type]
		if renderer then
			local v = renderer(child, p)
			if typeof(v) ~= "table" then
				v = { v }
			end

			if not Cryo.List.foldLeft(v, function(flag, p)
				return flag and result4.validateRenderResult(p)
			end, true) then
				result:warning(`Node {child.name}: Rendered result is not valid for type {child.type}`)
				return {}
			end
			return v
		end
		result:warning(`Node {child.name}: No renderer found for type {child.type}`)
		return {}
	end)

	for _, v in mapped do
		for _, v2 in v do
			table.insert(result2, v2)
		end
	end

	return result2
end

return processChildren