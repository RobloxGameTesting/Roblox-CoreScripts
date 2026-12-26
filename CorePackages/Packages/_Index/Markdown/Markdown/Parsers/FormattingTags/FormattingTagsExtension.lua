local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(Markdown.Adapter.AdapterTypes)
local CommonMark = require(parent.CommonMark)
local FormattingTag = require(script.Parent.FormattingTag)
local FormattingTagInlineParser = require(script.Parent.FormattingTagInlineParser)
local FormattingTagPostProcessor = require(script.Parent.FormattingTagPostProcessor)

local styles = table.freeze({
	b = "BOLD_2",
	i = "ITALIC",
	u = "UNDERLINE",
	s = "STRIKE",
})

local FormattingTagsExtension = {}

local function adaptFormattingTag(object, object2)
	if object:getFirstChild() == nil then
		return
	end
	local result = object2:append(object2.parent, "STYLED_TEXT", { style = styles[object.tagName] })
	object2:adaptInlinesOf(object, result)
end

local function literalOf(p)
	return p.literal
end

function FormattingTagsExtension.create(p)
	local parseTags = p ~= nil and p.parseTags == true
	local maxNesting = if p ~= nil then p.maxNesting else nil
	return {
		extendParser = function(object)
			if parseTags then
				object:customInlineContentParserFactory(FormattingTagInlineParser.Factory.new())
			end
			object:postProcessor((FormattingTagPostProcessor.new(maxNesting)))
		end,
		extendHtmlRenderer = function(object)
			local FormattingTagHtmlNodeRenderer = require(script.Parent.FormattingTagHtmlNodeRenderer)
			object:nodeRendererFactory({
				create = function(_, p)
					return (FormattingTagHtmlNodeRenderer.new(p))
				end,
			})
		end,
		extendAdapter = function(object)
			object:inline("FormattingTag", adaptFormattingTag)
			object:inline("FormattingTagText", { text = literalOf })
		end,
	}
end

return FormattingTagsExtension