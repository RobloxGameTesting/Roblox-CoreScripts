local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(Markdown.Adapter.AdapterTypes)
local CommonMark = require(parent.CommonMark)
local Rules = require(Markdown.Adapter.Rules)
local StreamingHeader = require(script.Parent.StreamingHeader)
local TableKind = require(script.Parent.TableKind)

local TablesExtension = { MAX_CELLS = 10000 }

function TablesExtension.create()
	local result = CommonMark.Ext.Gfm.Tables.TablesExtension.builder():maxCells(10000):build()
	return table.freeze({
		extendParser = result.extendParser,
		extendHtmlRenderer = result.extendHtmlRenderer,
		extendAdapter = function(object)
			object:block(TableKind.TableBlock, Rules.tableBlock(10000))
		end,
		prepareSource = function(p: string, p2, p3)
			return if p2.isStreaming == true then StreamingHeader.complete(p, p3) else p
		end,
	})
end

return TablesExtension