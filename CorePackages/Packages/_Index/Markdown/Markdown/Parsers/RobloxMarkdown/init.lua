local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local Adapter = require(Markdown.Adapter)
local CommonMark = require(parent.CommonMark)
local Flags = require(Markdown.Flags)
local FormattingTagsExtension = require(Markdown.Parsers.FormattingTags.FormattingTagsExtension)
local MentionExtension = require(script.Mention.MentionExtension)
local NoNestedQuote = require(script.NoNestedQuote)
local Types = require(Markdown.Types)
local UnderlineExtension = require(script.Underline.UnderlineExtension)
local createParser = require(Markdown.Adapter.createParser)

local enabledBlockTypes = table.freeze({
	"Heading",
	"FencedCodeBlock",
	"IndentedCodeBlock",
	"ThematicBreak",
	"ListBlock",
})

local enabledInlineTypes = table.freeze({
	"Code",
	"BackslashEscape",
	"Emphasis",
	"Link",
	"Image",
	"HardLineBreak",
})

local formattingTagsExtension = table.freeze(FormattingTagsExtension.create({
	parseTags = true,
	maxNesting = 32,
}))

local formattingTagsExtensions = {
	table.freeze(NoNestedQuote.extension()),
	table.freeze(CommonMark.Ext.Gfm.Strikethrough.StrikethroughExtension.builder():requireTwoTildes(false):build()),
	table.freeze(UnderlineExtension.create()),
	table.freeze(MentionExtension.create()),
}
if Flags.FFlagMarkdownFormattingTags then
	table.insert(formattingTagsExtensions, formattingTagsExtension)
end
local extensions = table.freeze(formattingTagsExtensions)

local parser = createParser({
	extensions = extensions,
	parserOptions = {
		enabledBlockTypes = enabledBlockTypes,
		enabledInlineTypes = enabledInlineTypes,
		linkReferenceDefinitions = false,
		maxOpenBlockParsers = 32,
		maxInlineNesting = 32,
	},
})

local renderOptions = table.freeze({ extensions = extensions })

local RobloxMarkdown = {}

RobloxMarkdown.parseOptions = parser.parseOptions
RobloxMarkdown.renderOptions = renderOptions

RobloxMarkdown.formattingTagsExtension = formattingTagsExtension

function RobloxMarkdown.parse(p: string, p2)
	return parser.parseDocument(p, p2)
end

function RobloxMarkdown.toRendererAst(a, b)
	return parser.toRendererAst(a, b)
end

function RobloxMarkdown.safeParse(p: string, p2)
	return pcall(RobloxMarkdown.parse, p, p2)
end

function RobloxMarkdown.renderHtml(p)
	return CommonMark.renderHtml(p, renderOptions)
end

return RobloxMarkdown