local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local RunService = game:GetService("RunService")

local Types = require(InlineRichText.Types)
local NodeType = require(InlineRichText.Enums.NodeType)
local result = require(InlineRichText.Logger):new(script.Name)
local Cryo = require(parent.Cryo)
local isDescendant = require(InlineRichText.Utils.isDescendant)
local ReactIs = require(parent.ReactIs)

local InlineLayout = require(parent.InlineLayout)
local isInlineElement = InlineLayout.Utils.isInlineElement

local isStudio = RunService:IsStudio()

local v = {
	getDefault = function()
		return {
			name = "ROOT",
			text = "",
			type = NodeType.Root,
			children = {},
			attributes = {},
		}
	end,
	children = { [NodeType.InlineCustom] = true },
	validateRenderResult = function(p)
		return ReactIs.isElement(p)
	end,
}
local v2 = {
	[NodeType.InlineCustom] = {
		defaultParent = NodeType.Root,
		getDefault = function()
			return {
				name = "TEXT_SPAN",
				text = "",
				type = NodeType.InlineCustom,
				children = {},
				attributes = {},
			}
		end,
		children = {
			[NodeType.EngineTag] = true,
			[NodeType.Plaintext] = true,
		},
		validateRenderResult = function(p)
			return isInlineElement(p)
		end,
	},
	[NodeType.EngineTag] = {
		defaultParent = NodeType.InlineCustom,

		children = {
			[NodeType.EngineTag] = true,
			[NodeType.Plaintext] = true,
		},
		validateRenderResult = function(_): boolean
			return true
		end,
	},
	[NodeType.Plaintext] = {
		defaultParent = NodeType.InlineCustom,
		getDefault = function()
			return {
				name = "TEXT",
				text = "",
				type = NodeType.Plaintext,
				children = {},
				attributes = {},
			}
		end,
		children = {},
		validateRenderResult = function(_): boolean
			return true
		end,
	},
}

local union = Cryo.Dictionary.union(v2, { [NodeType.Root] = v })

local function getByType(kind) -- 1 equivalent call inferred from this helper
	local entry = union[kind]
	if not entry then
		result:error(`getByType: No config found for node type {kind}`)
		return nil
	end
	return entry
end

local function getByNode(node)
	if not node then
		result:error("getByNode: No node provided")
		return nil
	end
	return getByType(node.type) -- inferred equivalent call
end

local function isDescendant2(a, b)
	return isDescendant(union, "InlineRichTextNodeConfigGraph", a.type, b.type)
end

if _G.__DEV__ or isStudio then
	for k, v3 in v2 do
		if not isDescendant(union, "InlineRichTextNodeConfigGraph", NodeType.Root, k) then
			error(`NodeConfigNonRoot: Node type {k} does not descend from the root node`)
		end
		if isDescendant(union, "InlineRichTextNodeConfigGraph", k, NodeType.Root) then
			error(`NodeConfigNonRoot: Node type {k} descends from the root node`)
		end
		if v3.getDefault and v3.getDefault().type ~= k then
			error(
				`NodeConfigNonRoot: Node type {k} getDefault function returns a node with type {v3.getDefault().type} instead of {k}`
			)
		end
		if not v3.defaultParent then
			error(`NodeConfigNonRoot: Node type {k} has no defaultParent`)
		end
		if not union[v3.defaultParent].getDefault then
			error(
				`NodeConfigNonRoot: Node type {v3.defaultParent} has no getDefault function, but {k} has it as its defaultParent`
			)
		end
	end
end

return {
	getByType = getByType,
	getByNode = getByNode,
	isDescendant = isDescendant2,
}