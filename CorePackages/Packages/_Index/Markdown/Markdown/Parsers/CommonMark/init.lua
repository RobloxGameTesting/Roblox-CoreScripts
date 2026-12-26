local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local Adapter = require(Markdown.Adapter)
local CommonMark = require(parent.CommonMark)
local Flags = require(Markdown.Flags)
local FormattingTagsExtension = require(Markdown.Parsers.FormattingTags.FormattingTagsExtension)
local MarkdownCore = require(parent.MarkdownCore)
local TablesExtension = require(Markdown.Adapter.Tables.TablesExtension)
local Types = require(Markdown.Types)
local createParser = require(Markdown.Adapter.createParser)

local formattingTagsExtension = table.freeze(FormattingTagsExtension.create({ maxNesting = 100 }))

local extensions = {}
if Flags.FFlagMarkdownFormattingTags then
	table.insert(extensions, formattingTagsExtension)
end
if Flags.FFlagMarkdownCommonMarkTables and MarkdownCore.Flags.FFlagMarkdownTables then
	table.insert(extensions, TablesExtension.create())
end
local extensions2 = table.freeze(extensions)

local parser = createParser({ extensions = extensions2 })

local renderOptions = table.freeze({ extensions = extensions2 })

local CommonMark2 = {}

CommonMark2.parseOptions = parser.parseOptions
CommonMark2.renderOptions = renderOptions

CommonMark2.formattingTagsExtension = formattingTagsExtension

function CommonMark2.parse(p: string, p2)
	return parser.parseDocument(p, p2)
end

function CommonMark2.toRendererAst(a, b)
	return parser.toRendererAst(a, b)
end

function CommonMark2.safeParse(p: string, p2)
	return pcall(CommonMark2.parse, p, p2)
end

function CommonMark2.renderHtml(p)
	return CommonMark.renderHtml(p, renderOptions)
end

return CommonMark2