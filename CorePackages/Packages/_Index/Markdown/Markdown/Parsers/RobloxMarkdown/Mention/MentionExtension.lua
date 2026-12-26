local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(Markdown.Adapter.AdapterTypes)
local CommonMark = require(parent.CommonMark)
local Mention = require(script.Parent.Mention)
local MentionInlineParser = require(script.Parent.MentionInlineParser)

local MentionExtension = {}

local function mentionText(p): string
	return `@{p.name or p.id}`
end

function MentionExtension.create()
	return {
		extendParser = function(object)
			object:customInlineContentParserFactory(MentionInlineParser.Factory.new())
		end,
		extendHtmlRenderer = function(object)
			local MentionHtmlNodeRenderer = require(script.Parent.MentionHtmlNodeRenderer)
			object:nodeRendererFactory({
				create = function(_, p)
					return (MentionHtmlNodeRenderer.new(p))
				end,
			})
		end,
		extendAdapter = function(object)
			object:inline("Mention", { text = mentionText })
		end,
	}
end

return MentionExtension