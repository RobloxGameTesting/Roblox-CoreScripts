local CommonMark = script:FindFirstAncestor("CommonMark")
local Extension = require(CommonMark.Extension)
local TableBlockParser = require(CommonMark.ext.gfm.tables.internal.TableBlockParser)

local TablesExtension = { DEFAULT_MAX_CELLS = 1_000_000 }

local Builder = {}
Builder.__index = Builder

local function new(p)
	local maxCells = p._maxCells
	return {
		extendParser = function(object)
			object:customBlockParserFactory(TableBlockParser.Factory.new(maxCells))
		end,
		extendHtmlRenderer = function(object)
			local TableHtmlNodeRenderer = require(CommonMark.ext.gfm.tables.internal.TableHtmlNodeRenderer)

			local functions = {
				create = function(_, p)
					return TableHtmlNodeRenderer.new(p)
				end,
			}
			object:nodeRendererFactory(functions)
		end,
	}
end

function TablesExtension.create()
	return TablesExtension.builder():build()
end

function TablesExtension.builder()
	return Builder.new()
end

function Builder.new()
	return setmetatable({ _maxCells = 1_000_000 }, Builder)
end

function Builder:maxCells(maxCells: number?)
	self._maxCells = maxCells
	return self
end

function Builder:build()
	return new(self)
end

TablesExtension.Builder = Builder

return TablesExtension