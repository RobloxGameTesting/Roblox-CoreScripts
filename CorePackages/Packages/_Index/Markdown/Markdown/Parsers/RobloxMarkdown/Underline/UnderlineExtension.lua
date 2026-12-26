local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(Markdown.Adapter.AdapterTypes)
local CommonMark = require(parent.CommonMark)
local UnderlineDelimiterProcessor = require(script.Parent.UnderlineDelimiterProcessor)

local UnderlineExtension = {}

function UnderlineExtension.create()
	return {
		extendParser = function(object)
			object:customDelimiterProcessor(UnderlineDelimiterProcessor.new())
		end,
		extendHtmlRenderer = function(object)
			local UnderlineHtmlNodeRenderer = require(script.Parent.UnderlineHtmlNodeRenderer)
			object:nodeRendererFactory({
				create = function(_, p)
					return (UnderlineHtmlNodeRenderer.new(p))
				end,
			})
		end,
		extendAdapter = function(object)
			object:inline("Underline", { style = "UNDERLINE" })
		end,
	}
end

return UnderlineExtension