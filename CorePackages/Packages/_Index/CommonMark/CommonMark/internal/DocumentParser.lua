local CommonMark = script:FindFirstAncestor("CommonMark")
local BlockParser = require(CommonMark.parser.block.BlockParser)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockQuoteParser = require(CommonMark.internal.BlockQuoteParser)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local Characters = require(CommonMark.text.Characters)
local Definitions = require(CommonMark.internal.Definitions)
local DelimiterProcessor = require(CommonMark.parser.delimiter.DelimiterProcessor)
local DocumentBlockParser = require(CommonMark.internal.DocumentBlockParser)
local FencedCodeBlockParser = require(CommonMark.internal.FencedCodeBlockParser)
local HeadingParser = require(CommonMark.internal.HeadingParser)
local HtmlBlockParser = require(CommonMark.internal.HtmlBlockParser)
local IncludeSourceSpans = require(CommonMark.parser.IncludeSourceSpans)
local IndentedCodeBlockParser = require(CommonMark.internal.IndentedCodeBlockParser)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParserContextImpl = require(CommonMark.internal.InlineParserContextImpl)
local InlineParserFactory = require(CommonMark.parser.InlineParserFactory)
local Integer = require(CommonMark.internal.port.Integer)
local LineReader = require(CommonMark.internal.util.LineReader)
local LinkProcessor = require(CommonMark.parser.beta.LinkProcessor)
local ListBlockParser = require(CommonMark.internal.ListBlockParser)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Nodes = require(CommonMark.node.Nodes)
local ParagraphParser = require(CommonMark.internal.ParagraphParser)
local ParserState = require(CommonMark.parser.block.ParserState)
local Parsing = require(CommonMark.internal.util.Parsing)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceLines = require(CommonMark.parser.SourceLines)
local SourceSpan = require(CommonMark.node.SourceSpan)
local ThematicBreakParser = require(CommonMark.internal.ThematicBreakParser)

local byte = string.byte
local find = string.find
local gsub = string.gsub
local rep = string.rep
local sub = string.sub

local defaultBlockParserTypes = {
	"BlockQuote",
	"Heading",
	"FencedCodeBlock",
	"HtmlBlock",
	"ThematicBreak",
	"ListBlock",
	"IndentedCodeBlock",
}

local factories = table.freeze({
	BlockQuote = BlockQuoteParser.Factory.new(),
	Heading = HeadingParser.Factory.new(),
	FencedCodeBlock = FencedCodeBlockParser.Factory.new(),
	HtmlBlock = HtmlBlockParser.Factory.new(),
	ThematicBreak = ThematicBreakParser.Factory.new(),
	ListBlock = ListBlockParser.Factory.new(),
	IndentedCodeBlock = IndentedCodeBlockParser.Factory.new(),
})

local class = {}
class.__index = class

function class.new(matchedBlockParser)
	return setmetatable({ _matchedBlockParser = matchedBlockParser }, class)
end

function class:getMatchedBlockParser()
	return self._matchedBlockParser
end

local function isParagraphParser(blockParser): boolean -- 2 equivalent calls inferred from this helper
	return getmetatable(blockParser) == ParagraphParser
end

function class:getParagraphLines()
	if isParagraphParser(self._matchedBlockParser) then -- inferred equivalent call
		local matchedBlockParser = self._matchedBlockParser
		return matchedBlockParser:getParagraphLines()
	end
	return SourceLines.empty()
end

local class2 = {}
class2.__index = class2

function class2.new(blockParser, sourceIndex: number)
	return setmetatable({ _blockParser = blockParser, _sourceIndex = sourceIndex }, class2)
end

local DocumentParser = {}
DocumentParser.__index = DocumentParser

function DocumentParser.new(
	blockParserFactories,
	inlineParserFactory,
	inlineContentParserFactories,
	delimiterProcessors,
	linkProcessors,
	linkMarkers,
	includeSourceSpans,
	maxOpenBlockParsers: number,
	maxInlineNesting: number,
	enabledInlineTypes,
	flag: boolean?
)
	local self = setmetatable({
		_line = nil,
		_lineIndex = -1,
		_index = 0,
		_column = 0,
		_columnIsInTab = false,
		_nextNonSpace = 0,
		_nextNonSpaceColumn = 0,
		_indent = 0,
		_blank = false,
		_blockParserFactories = blockParserFactories,
		_inlineParserFactory = inlineParserFactory,
		_inlineContentParserFactories = inlineContentParserFactories,
		_delimiterProcessors = delimiterProcessors,
		_linkProcessors = linkProcessors,
		_linkMarkers = linkMarkers,
		_includeSourceSpans = includeSourceSpans,
		_maxOpenBlockParsers = maxOpenBlockParsers,
		_maxInlineNesting = maxInlineNesting,
		_enabledInlineTypes = enabledInlineTypes,
		_linkReferenceDefinitions = flag ~= false,
		_documentBlockParser = DocumentBlockParser.new(),
		_definitions = Definitions.new(),
		_openBlockParsers = {},
		_allBlockParsers = {},
	}, DocumentParser)

	self:activateBlockParser(class2.new(self._documentBlockParser, 0))
	return self
end

function DocumentParser.getDefaultBlockParserTypes()
	return defaultBlockParserTypes
end

function DocumentParser.calculateBlockParserFactories(p, list)
	local clone = table.clone(p)
	for _, item in ipairs(list) do
		table.insert(clone, factories[item])
	end
	return clone
end

function DocumentParser.checkEnabledBlockTypes(list)
	for _, item in ipairs(list) do
		if factories[item] == nil then
			local text = table.concat(defaultBlockParserTypes, ", ")
			error(`Can't enable block type {item}, possible options are: [{text}]`)
		end
	end
end

function DocumentParser:parse(text: string)
	local v = 0
	local lineBreak = Characters.findLineBreak(text, v)
	while lineBreak ~= -1 do
		local text2 = sub(text, v + 1, lineBreak)
		self:parseLine(text2, v)

		if lineBreak + 1 < #text and byte(text, lineBreak + 1) == 13 and byte(text, lineBreak + 1 + 1) == 10 then
			v = lineBreak + 2
		else
			v = lineBreak + 1
		end

		lineBreak = Characters.findLineBreak(text, v)
	end
	if text ~= "" and (v == 0 or v < #text) then
		local text2 = sub(text, v + 1)
		self:parseLine(text2, v)
	end

	return self:finalizeAndProcess()
end

function DocumentParser:parseReader(p: string)
	local lineReader = LineReader.new(p)
	local sum = 0
	local line = lineReader:readLine()
	while line ~= nil do
		self:parseLine(line, sum)
		sum += #line
		local lineTerminator = lineReader:getLineTerminator()
		if lineTerminator ~= nil then
			sum += #lineTerminator
		end
		line = lineReader:readLine()
	end

	return self:finalizeAndProcess()
end

function DocumentParser:getLine()
	return self._line
end

function DocumentParser:getIndex()
	return self._index
end

function DocumentParser:getNextNonSpaceIndex()
	return self._nextNonSpace
end

function DocumentParser:getColumn()
	return self._column
end

function DocumentParser:getIndent()
	return self._indent
end

function DocumentParser:isBlank()
	return self._blank
end

function DocumentParser:getActiveBlockParser()
	local openBlockParsers = self._openBlockParsers
	return openBlockParsers[#openBlockParsers - 1 + 1]._blockParser
end

function DocumentParser:parseLine(text: string, p: number)
	self:setLine(text, p)

	local openBlockParsers = self._openBlockParsers

	local count = 1
	for i = 1, #openBlockParsers - 1 do
		local openBlockParser = openBlockParsers[i + 1]
		local blockParser = openBlockParser._blockParser
		self:findNextNonSpace()

		local result = blockParser:tryContinue(self)
		if result == nil then
			break
		end

		openBlockParser._sourceIndex = self:getIndex()
		if result:isFinalize() then
			self:addSourceSpans()
			self:closeBlockParsers(#openBlockParsers - i)
			return
		end
		if result:getNewIndex() ~= -1 then
			self:setNewIndex(result:getNewIndex())
		elseif result:getNewColumn() ~= -1 then
			self:setNewColumn(result:getNewColumn())
		end
		count += 1
	end

	local v = #openBlockParsers - count
	local blockParser = openBlockParsers[count - 1 + 1]._blockParser
	local flag = false

	local index = self._index

	local isParagraph = blockParser:getBlock().kind == "Paragraph" or blockParser:isContainer()
	while isParagraph do
		index = self._index
		self:findNextNonSpace()

		if
			self:isBlank()
			or self._indent < Parsing.CODE_BLOCK_INDENT
				and Characters.isLetter(self._line:getContent(), self._nextNonSpace)
		then
			self:setNewIndex(self._nextNonSpace)
			break
		end

		local blockStart = self:findBlockStart(blockParser)
		if blockStart == nil then
			self:setNewIndex(self._nextNonSpace)
			break
		end

		flag = true
		local index2 = self:getIndex()

		if v > 0 then
			self:closeBlockParsers(v)
			v = 0
		end

		if blockStart:getNewIndex() ~= -1 then
			self:setNewIndex(blockStart:getNewIndex())
		elseif blockStart:getNewColumn() ~= -1 then
			self:setNewColumn(blockStart:getNewColumn())
		end

		local sourceSpans
		if blockStart:getReplaceParagraphLines() >= 1 or blockStart:isReplaceActiveBlockParser() then
			local activeBlockParser = self:getActiveBlockParser()
			if isParagraphParser(activeBlockParser) then -- inferred equivalent call
				local v2
				if blockStart:isReplaceActiveBlockParser() then
					v2 = Integer.MAX_VALUE
				else
					v2 = blockStart:getReplaceParagraphLines()
				end
				sourceSpans = self:replaceParagraphLines(v2, activeBlockParser)
			elseif blockStart:isReplaceActiveBlockParser() then
				sourceSpans = self:prepareActiveBlockParserForReplacement(activeBlockParser)
			end
		end

		for _, blockParser2 in ipairs(blockStart:getBlockParsers()) do
			self:addChild(class2.new(blockParser2, index2))
			if sourceSpans ~= nil then
				blockParser2:getBlock():setSourceSpans(sourceSpans)
			end
			blockParser = blockParser2
			isParagraph = blockParser2:isContainer()
		end
	end

	if not flag and not self:isBlank() and self:getActiveBlockParser():canHaveLazyContinuationLines() then
		openBlockParsers[#openBlockParsers - 1 + 1]._sourceIndex = index

		self:addLine()
	else
		if v > 0 then
			self:closeBlockParsers(v)
		end

		if not blockParser:isContainer() then
			self:addLine()
		elseif self:isBlank() then
			self:addSourceSpans()
		else
			local paragraphParser = ParagraphParser.new(self._linkReferenceDefinitions)
			self:addChild(class2.new(paragraphParser, index))
			self:addLine()
		end
	end
end

local function prepareLine(text: string) -- 1 equivalent call inferred from this helper
	if find(text, "\0", 1, true) == nil then
		return text
	end
	return (gsub(text, "%z", "�"))
end

function DocumentParser:setLine(text: string, p: number)
	self._lineIndex += 1
	self._index = 0
	self._column = 0
	self._columnIsInTab = false
	local result = prepareLine(text) -- inferred equivalent call
	local result2
	if self._includeSourceSpans ~= IncludeSourceSpans.NONE then
		result2 = SourceSpan.of(self._lineIndex, 0, p, #result)
	end
	self._line = SourceLine.of(result, result2)
end

function DocumentParser:findNextNonSpace()
	local index = self._index
	local column = self._column

	self._blank = true
	local content = self._line:getContent()
	local len = #content
	while index < len do
		local byte2 = byte(content, index + 1)
		if byte2 == 32 then
			index += 1
			column += 1
		elseif byte2 == 9 then
			index += 1
			column += 4 - column % 4
		else
			self._blank = false
			break
		end
	end
	self._nextNonSpace = index
	self._nextNonSpaceColumn = column
	self._indent = self._nextNonSpaceColumn - self._column
end

function DocumentParser:setNewIndex(newIndex: number)
	if self._nextNonSpace <= newIndex then
		self._index = self._nextNonSpace
		self._column = self._nextNonSpaceColumn
	end
	local len = #self._line:getContent()
	while self._index < newIndex and self._index ~= len do
		self:advance()
	end

	self._columnIsInTab = false
end

function DocumentParser:setNewColumn(column: number)
	if self._nextNonSpaceColumn <= column then
		self._index = self._nextNonSpace
		self._column = self._nextNonSpaceColumn
	end
	local len = #self._line:getContent()
	while self._column < column and self._index ~= len do
		self:advance()
	end
	if column < self._column then
		self._index -= 1
		self._column = column
		self._columnIsInTab = true
	else
		self._columnIsInTab = false
	end
end

function DocumentParser:advance()
	local byte2 = byte(self._line:getContent(), self._index + 1)
	self._index += 1
	if byte2 == 9 then
		self._column += Parsing.columnsToNextTabStop(self._column)
	else
		self._column += 1
	end
end

function DocumentParser:addLine()
	local line = self._line
	local index = self._index
	local v

	if self._columnIsInTab then
		local v2 = index + 1
		local text = sub(line:getContent(), v2 + 1, #line:getContent())
		local count = Parsing.columnsToNextTabStop(self._column)
		v = rep(" ", count) .. text
	elseif index == 0 then
		v = line:getContent()
	else
		v = sub(line:getContent(), index + 1, #line:getContent())
	end
	local result
	if self._includeSourceSpans == IncludeSourceSpans.BLOCKS_AND_INLINES then
		local sourceSpan = line:getSourceSpan()
		if sourceSpan:getLength() > index then
			result = sourceSpan:subSpan(index)
		end
	end

	self:getActiveBlockParser():addLine(SourceLine.of(v, result))
	self:addSourceSpans()
end

function DocumentParser:addSourceSpans()
	if self._includeSourceSpans ~= IncludeSourceSpans.NONE then
		local openBlockParsers = self._openBlockParsers
		local line = self._line

		for i = 1, #openBlockParsers - 1 do
			local openBlockParser = openBlockParsers[i + 1]

			local minIndex = math.min(openBlockParser._sourceIndex, self._index)
			local difference = #line:getContent() - minIndex
			if difference ~= 0 then
				openBlockParser._blockParser:addSourceSpan(line:getSourceSpan():subSpan(minIndex))
			end
		end
	end
end

function DocumentParser:findBlockStart(blockParser)
	if #self._openBlockParsers > self._maxOpenBlockParsers then
		return nil
	end

	local object = class.new(blockParser)
	for _, blockParserFactory in ipairs(self._blockParserFactories) do
		local result = blockParserFactory:tryStart(self, object)
		if result ~= nil then
			return result
		end
	end
	return nil
end

function DocumentParser:processInlines()
	local inlineParserContextImpl = InlineParserContextImpl.new(
		self._inlineContentParserFactories,
		self._delimiterProcessors,
		self._linkProcessors,
		self._linkMarkers,
		self._maxInlineNesting,
		self._definitions,
		self._enabledInlineTypes
	)
	local result = self._inlineParserFactory:create(inlineParserContextImpl)

	for _, allBlockParser in ipairs(self._allBlockParsers) do
		allBlockParser:parseInlines(result)
	end
end

function DocumentParser:addChild(openBlockParser)
	while not self:getActiveBlockParser():canContain(openBlockParser._blockParser:getBlock()) do
		self:closeBlockParsers(1)
	end

	self:getActiveBlockParser():getBlock():appendChild(openBlockParser._blockParser:getBlock())
	self:activateBlockParser(openBlockParser)
end

function DocumentParser:activateBlockParser(openBlockParser)
	table.insert(self._openBlockParsers, openBlockParser)
end

function DocumentParser:deactivateBlockParser()
	return (table.remove(self._openBlockParsers))
end

function DocumentParser:replaceParagraphLines(p: number, activeBlockParser)
	local result = activeBlockParser:removeLines(p)

	self:closeBlockParsers(1)
	return result
end

function DocumentParser:prepareActiveBlockParserForReplacement(activeBlockParser)
	self:deactivateBlockParser()

	activeBlockParser:closeBlock()
	activeBlockParser:getBlock():unlink()
	return activeBlockParser:getBlock():getSourceSpans()
end

function DocumentParser:finalizeAndProcess()
	self:closeBlockParsers(#self._openBlockParsers)
	self:processInlines()
	return self._documentBlockParser:getBlock()
end

function DocumentParser:closeBlockParsers(p: number)
	for _ = 0, p - 1 do
		local blockParser = self:deactivateBlockParser()._blockParser
		self:finalize(blockParser)

		table.insert(self._allBlockParsers, blockParser)
	end
end

function DocumentParser:finalize(blockParser)
	self:addDefinitionsFrom(blockParser)
	blockParser:closeBlock()
end

function DocumentParser:addDefinitionsFrom(blockParser)
	for _, definition in ipairs(blockParser:getDefinitions()) do
		self._definitions:addDefinitions(definition)
	end
end

return DocumentParser