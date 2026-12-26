local parent = script:FindFirstAncestor("Utils").Parent
local parent2 = parent.Parent
local NodeType = require(parent.Enums.NodeType)

local Dash = require(parent2.Dash)
local ReactIs = require(parent2.ReactIs)

return {
	[NodeType.Root] = {
		children = {
			[NodeType.Block] = true,
			[NodeType.TextBlock] = true,
		},
		validateRenderResult = function(p)
			return p ~= nil and ReactIs.isElement(p)
		end,
	},
	[NodeType.Block] = {
		children = {
			[NodeType.Block] = true,
			[NodeType.TextBlock] = true,
		},
		validateRenderResult = function(p)
			return p == nil or ReactIs.isElement(p) or Dash.all(p, ReactIs.isElement)
		end,
	},
	[NodeType.TextBlock] = {
		children = {
			[NodeType.InlineSpan] = true,
			[NodeType.InlineLeaf] = true,
		},
		validateRenderResult = function(p)
			return p == nil or ReactIs.isElement(p) or Dash.all(p, ReactIs.isElement)
		end,
	},
	[NodeType.InlineSpan] = {
		children = {
			[NodeType.InlineSpan] = true,
			[NodeType.InlineLeaf] = true,
		},
		validateRenderResult = function(p, callback)
			return p == nil or callback(p) or Dash.all(p, callback)
		end,
	},
	[NodeType.InlineLeaf] = {
		children = {},
		validateRenderResult = function(p, callback)
			return p == nil or callback(p)
		end,
	},
}