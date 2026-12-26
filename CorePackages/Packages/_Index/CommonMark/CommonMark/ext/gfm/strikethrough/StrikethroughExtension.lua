local CommonMark = script:FindFirstAncestor("CommonMark")
local Extension = require(CommonMark.Extension)
local StrikethroughDelimiterProcessor = require(CommonMark.ext.gfm.strikethrough.internal.StrikethroughDelimiterProcessor)

local StrikethroughExtension = {}

local Builder = {}
Builder.__index = Builder

local function new(p)
	local requireTwoTildes = p._requireTwoTildes
	return {
		extendParser = function(object)
			object:customDelimiterProcessor(StrikethroughDelimiterProcessor.new(requireTwoTildes))
		end,
		extendHtmlRenderer = function(object)
			local StrikethroughHtmlNodeRenderer = require(CommonMark.ext.gfm.strikethrough.internal.StrikethroughHtmlNodeRenderer)

			local functions = {
				create = function(_, p)
					return StrikethroughHtmlNodeRenderer.new(p)
				end,
			}
			object:nodeRendererFactory(functions)
		end,
	}
end

function StrikethroughExtension.create()
	return StrikethroughExtension.builder():build()
end

function StrikethroughExtension.builder()
	return Builder.new()
end

function Builder.new()
	return setmetatable({ _requireTwoTildes = false }, Builder)
end

function Builder:requireTwoTildes(requireTwoTildes: boolean)
	self._requireTwoTildes = requireTwoTildes
	return self
end

function Builder:build()
	return new(self)
end

StrikethroughExtension.Builder = Builder

return StrikethroughExtension