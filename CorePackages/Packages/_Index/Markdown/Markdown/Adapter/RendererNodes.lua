local Markdown = script:FindFirstAncestor("Markdown")
local DefaultParserOptions = require(Markdown.Parsers.DefaultParserOptions)
local NodeType = require(Markdown.Enums.NodeType)
local Types = require(Markdown.Types)

local nodeConfiguration = DefaultParserOptions.nodeConfiguration

local set = table.freeze({
	[NodeType.InlineSpan] = true,
	[NodeType.InlineLeaf] = true,
})

local set2 = table.freeze({
	[NodeType.Root] = true,
	[NodeType.Block] = true,
})

local RendererNodes = {}

function RendererNodes.create(name: string)
	local entry = nodeConfiguration[name]
	if entry == nil then
		error(`{name} isn't a renderer node`)
	end
	return {
		name = name,
		type = entry.type,
		children = {},
		offset = 0,
	}
end

function RendererNodes.offsetAt(p, rendererNodes, index: number): number
	return if set[rendererNodes.type] or p.type == NodeType.Root and index == 1 then 0 else 1
end

function RendererNodes.append(p, name: string, attributes)
	local rendererNodes = RendererNodes.create(name)
	rendererNodes.attributes = attributes
	local children = p.children
	local index = #children + 1
	children[index] = rendererNodes
	rendererNodes.index = index
	rendererNodes.offset = RendererNodes.offsetAt(p, rendererNodes, index)
	return rendererNodes
end

function RendererNodes.appendText(p, text: string)
	local rendererNodes = RendererNodes.append(p, "TEXT")
	rendererNodes.text = text
	return rendererNodes
end

function RendererNodes.isInline(p): boolean
	return set[p.type] == true
end

function RendererNodes.holdsBlocks(p): boolean
	return set2[p.type] == true
end

return RendererNodes