local script = script
local AbstractBlockParser = require(script.parser.block.AbstractBlockParser)
local AbstractVisitor = require(script.node.AbstractVisitor)
local ApiOptions = require(script.internal.port.ApiOptions)
local AsciiMatcher = require(script.text.AsciiMatcher)
local AutolinkInlineParser = require(script.internal.inline.AutolinkInlineParser)
local BlockContinue = require(script.parser.block.BlockContinue)
local BlockParser = require(script.parser.block.BlockParser)
local BlockParserFactory = require(script.parser.block.BlockParserFactory)
local BlockQuoteParser = require(script.internal.BlockQuoteParser)
local BlockStart = require(script.parser.block.BlockStart)
local CharMatcher = require(script.text.CharMatcher)
local Characters = require(script.text.Characters)
local CustomBlock = require(script.node.CustomBlock)
local CustomNode = require(script.node.CustomNode)
local DelimiterProcessor = require(script.parser.delimiter.DelimiterProcessor)
local DelimiterRun = require(script.parser.delimiter.DelimiterRun)
local EmphasisDelimiterProcessor = require(script.internal.inline.EmphasisDelimiterProcessor)
local Extension = require(script.Extension)
local IncludeSourceSpans = require(script.parser.IncludeSourceSpans)
local InlineContentParser = require(script.parser.beta.InlineContentParser)
local InlineContentParserFactory = require(script.parser.beta.InlineContentParserFactory)
local InlineParser = require(script.parser.InlineParser)
local InlineParserContext = require(script.parser.InlineParserContext)
local InlineParserState = require(script.parser.beta.InlineParserState)
local LinkInfo = require(script.parser.beta.LinkInfo)
local LinkProcessor = require(script.parser.beta.LinkProcessor)
local LinkResult = require(script.parser.beta.LinkResult)
local LinkedHashMap = require(script.internal.port.LinkedHashMap)
local MatchedBlockParser = require(script.parser.block.MatchedBlockParser)
local Nodes = require(script.node.Nodes)
local ParsedInline = require(script.parser.beta.ParsedInline)
local ParserState = require(script.parser.block.ParserState)
local Position = require(script.parser.beta.Position)
local Scanner = require(script.parser.beta.Scanner)
local SourceLine = require(script.parser.SourceLine)
local SourceLines = require(script.parser.SourceLines)
local SourceSpan = require(script.node.SourceSpan)
local SourceSpans = require(script.node.SourceSpans)
local StrikethroughExtension = require(script.ext.gfm.strikethrough.StrikethroughExtension)
local TableBlock = require(script.ext.gfm.tables.TableBlock)
local TableBody = require(script.ext.gfm.tables.TableBody)
local TableCell = require(script.ext.gfm.tables.TableCell)
local TableHead = require(script.ext.gfm.tables.TableHead)
local TableRow = require(script.ext.gfm.tables.TableRow)
local TablesExtension = require(script.ext.gfm.tables.TablesExtension)
local Visitor = require(script.node.Visitor)

local CommonMark = {}

CommonMark.Node = table.freeze({
	AbstractVisitor = AbstractVisitor,
	CustomBlock = CustomBlock,
	CustomNode = CustomNode,
	Nodes = Nodes,
	SourceSpan = SourceSpan,
	SourceSpans = SourceSpans,
})

CommonMark.Parser = table.freeze({
	SourceLine = SourceLine,
	SourceLines = SourceLines,
	Beta = table.freeze({
		LinkResult = LinkResult,
		ParsedInline = ParsedInline,
		Scanner = Scanner,
	}),
	Block = table.freeze({
		AbstractBlockParser = AbstractBlockParser,
		BlockContinue = BlockContinue,
		BlockStart = BlockStart,
	}),
	Delimiter = table.freeze({ EmphasisLikeDelimiterProcessor = EmphasisDelimiterProcessor }),
})

local function freezeWithLazyMembers(p, items)
	local clone = table.clone(p)
	local function member(key: string) -- 2 equivalent calls inferred from this helper
		local v = clone[key]
		if v == nil and items[key] ~= nil then
			v = items[key]()
			clone[key] = v
		end
		return v
	end
	setmetatable(
		p,
		table.freeze({
			__index = function(self, key)
				return member(key) -- inferred equivalent call
			end,

			__iter = function()
				for k in items do
					member(k) -- inferred equivalent call
				end

				return next, clone
			end,
		})
	)

	table.freeze(p)
	return p
end

CommonMark.Renderer = table.freeze({
	Html = freezeWithLazyMembers({
		DefaultUrlSanitizer = nil,

		LinkedHashMap = LinkedHashMap,
	}, {
		DefaultUrlSanitizer = function()
			return require(script.renderer.html.DefaultUrlSanitizer)
		end,
	}),
})

CommonMark.Text = table.freeze({
	AsciiMatcher = AsciiMatcher,
	Characters = Characters,
})

CommonMark.Ext = table.freeze({
	Gfm = table.freeze({
		Strikethrough = table.freeze({ StrikethroughExtension = StrikethroughExtension }),
		Tables = table.freeze({
			TableCell = TableCell,
			TablesExtension = TablesExtension,
		}),
	}),
})

CommonMark.Internal = table.freeze({
	AutolinkInlineParser = AutolinkInlineParser,
	BlockQuoteParser = BlockQuoteParser,
})

function CommonMark.parse(p: string, p2)
	return ApiOptions.getParser(p2):parse(p)
end

function CommonMark.renderHtml(p, p2)
	return ApiOptions.getHtmlRenderer(p2):render(p)
end

return CommonMark